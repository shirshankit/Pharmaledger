import base64
from contextlib import asynccontextmanager, contextmanager
from datetime import date
import hashlib
import hmac
import json
import os
import secrets
import ssl
import time
from typing import List, Literal, Optional

import pymysql
from pymysql.cursors import DictCursor
from fastapi import FastAPI, HTTPException, Query, Request, Response
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel, Field

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "127.0.0.1"),
    "port": int(os.getenv("DB_PORT", "3306")),
    "user": os.getenv("DB_USER", "pharma_app"),
    "password": os.getenv("DB_PASSWORD", "PharmaLocal@2026"),
    "database": os.getenv("DB_NAME", "pharmaledger"),
    "charset": "utf8mb4",
    "cursorclass": DictCursor,
    "autocommit": False,
}

if os.getenv("DB_SSL", "false").lower() == "true":
    ssl_ca = os.getenv("DB_SSL_CA", "").strip()
    ssl_verify = os.getenv("DB_SSL_VERIFY", "false").lower() == "true"
    if ssl_ca:
        DB_CONFIG["ssl_ca"] = ssl_ca
        DB_CONFIG["ssl_verify_cert"] = True
    elif ssl_verify:
        DB_CONFIG["ssl"] = ssl.create_default_context()
    else:
        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
        ctx.check_hostname = False
        ctx.verify_mode = ssl.CERT_NONE
        DB_CONFIG["ssl"] = ctx

DEFAULT_STORE_NAME = "Shri Mali Medical Hall"

AUTH_USERNAME = os.getenv("APP_AUTH_USER", "shirshankit")
AUTH_PASSWORD = os.getenv("APP_AUTH_PASSWORD", "ShriMali@2026")
SESSION_SECRET = os.getenv("APP_SESSION_SECRET") or secrets.token_hex(32)
SESSION_COOKIE_NAME = "pharmaledger_session"
SESSION_TTL_SECONDS = int(os.getenv("APP_SESSION_TTL_SECONDS", str(7 * 24 * 3600)))
COOKIE_SECURE = os.getenv("APP_COOKIE_SECURE", "false").lower() == "true"

PUBLIC_API_PATHS = {
    "/api/health",
    "/api/auth/status",
    "/api/auth/login",
    "/api/auth/logout",
}


def _hash_password(password: str) -> str:
    salt = secrets.token_bytes(16)
    dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt, 200_000)
    return f"pbkdf2_sha256$200000${salt.hex()}${dk.hex()}"


def _verify_password(password: str, stored_hash: str) -> bool:
    try:
        algo, iter_str, salt_hex, hash_hex = stored_hash.split("$", 3)
        if algo != "pbkdf2_sha256":
            return False
        dk = hashlib.pbkdf2_hmac(
            "sha256",
            password.encode("utf-8"),
            bytes.fromhex(salt_hex),
            int(iter_str),
        )
        return hmac.compare_digest(dk.hex(), hash_hex)
    except Exception:
        return False


def _create_session_token(username: str) -> str:
    user_b64 = base64.urlsafe_b64encode(username.encode("utf-8")).decode("ascii")
    expires_at = int(time.time()) + SESSION_TTL_SECONDS
    payload = f"{user_b64}.{expires_at}"
    sig = hmac.new(SESSION_SECRET.encode("utf-8"), payload.encode("ascii"), hashlib.sha256).hexdigest()
    return f"{payload}.{sig}"


def _verify_session_token(token: Optional[str]) -> Optional[str]:
    if not token:
        return None
    parts = token.split(".")
    if len(parts) != 3:
        return None
    user_b64, expires_str, sig = parts
    payload = f"{user_b64}.{expires_str}"
    expected_sig = hmac.new(SESSION_SECRET.encode("utf-8"), payload.encode("ascii"), hashlib.sha256).hexdigest()
    if not hmac.compare_digest(sig, expected_sig):
        return None
    try:
        if int(expires_str) <= int(time.time()):
            return None
        return base64.urlsafe_b64decode(user_b64.encode("ascii")).decode("utf-8")
    except Exception:
        return None


def _resolve_authenticated_user(request: Request) -> Optional[dict]:
    username = _verify_session_token(request.cookies.get(SESSION_COOKIE_NAME))
    if not username:
        return None
    try:
        with get_db() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "SELECT user_id, username, role FROM app_users WHERE username = %s LIMIT 1;",
                    (username,),
                )
                return cur.fetchone()
    except pymysql.MySQLError:
        return None


@contextmanager
def get_db():
    conn = pymysql.connect(**DB_CONFIG)
    try:
        yield conn
    finally:
        conn.close()


@asynccontextmanager
async def lifespan(app: FastAPI):
    try:
        with get_db() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    UPDATE store_profile
                    SET firm_name = %s
                    WHERE firm_name LIKE %s;
                    """,
                    (DEFAULT_STORE_NAME, "%PharmaLedger%"),
                )
                cur.execute(
                    """
                    CREATE TABLE IF NOT EXISTS app_users (
                        user_id INT NOT NULL AUTO_INCREMENT,
                        username VARCHAR(50) COLLATE utf8mb4_unicode_ci NOT NULL,
                        password_hash VARCHAR(255) COLLATE utf8mb4_unicode_ci NOT NULL,
                        role ENUM('admin', 'staff') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'staff',
                        created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
                        PRIMARY KEY (user_id),
                        UNIQUE KEY uq_app_username (username)
                    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
                    """
                )
                cur.execute("SELECT COUNT(*) AS cnt FROM app_users;")
                if int(cur.fetchone()["cnt"]) == 0:
                    cur.execute(
                        """
                        INSERT INTO app_users (username, password_hash, role)
                        VALUES (%s, %s, 'admin');
                        """,
                        (AUTH_USERNAME, _hash_password(AUTH_PASSWORD)),
                    )
            conn.commit()
    except pymysql.MySQLError:
        pass
    yield


app = FastAPI(
    title="Shri Mali Medical Hall — POS & GST Inventory API",
    version="1.5.0",
    description="3NF Medical, Veterinary, Cosmetic, Generic & Surgical Pharmacy DBMS Backend",
    lifespan=lifespan,
)

@app.middleware("http")
async def require_api_auth(request: Request, call_next):
    path = request.url.path
    if request.method != "OPTIONS" and path.startswith("/api/") and path not in PUBLIC_API_PATHS:
        user = _resolve_authenticated_user(request)
        if not user:
            return JSONResponse(status_code=401, content={"detail": "Authentication required."})
        request.state.auth_user = user
    return await call_next(request)


app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# --- Pydantic Request Schemas ---
class LoginRequest(BaseModel):
    username: str = Field(..., min_length=1, max_length=50)
    password: str = Field(..., min_length=1, max_length=200)


class UserCreateRequest(BaseModel):
    username: str = Field(..., min_length=3, max_length=50, pattern=r"^[A-Za-z0-9_.-]+$")
    password: str = Field(..., min_length=6, max_length=200)
    role: Literal["admin", "staff"] = "staff"
class StoreUpdateRequest(BaseModel):
    firm_name: str = Field(..., min_length=2, max_length=120)


class CartItem(BaseModel):
    batch_id: int = Field(..., gt=0)
    qty: int = Field(..., gt=0)
    discount_pct: float = Field(default=0.0, ge=0.0, le=100.0)


class InvoiceCreateRequest(BaseModel):
    customer_id: int = Field(..., gt=0)
    payment_mode: Literal["Cash", "UPI", "Card", "Credit"] = "Cash"
    items: List[CartItem] = Field(..., min_length=1)


class CustomerCreateRequest(BaseModel):
    customer_type: Literal["B2C", "B2B"] = "B2C"
    customer_name: str = Field(..., min_length=2, max_length=50)
    phone: str = Field(..., min_length=10, max_length=10, pattern=r"^\d{10}$")
    patient_or_animal_name: Optional[str] = Field(default=None, max_length=50)
    doctor_name: Optional[str] = Field(default=None, max_length=50)
    customer_gstin: Optional[str] = Field(default=None, max_length=15)
    state_code: str = Field(default="09", min_length=2, max_length=2)


class SupplierCreateRequest(BaseModel):
    supplier_name: str = Field(..., min_length=2, max_length=50)
    gstin: Optional[str] = Field(default=None, min_length=15, max_length=15)
    phone: str = Field(..., min_length=10, max_length=10, pattern=r"^\d{10}$")
    city: str = Field(..., min_length=2, max_length=50)


class MedicineCreateRequest(BaseModel):
    brand_name: str = Field(..., min_length=2, max_length=150)
    generic_name: str = Field(..., min_length=2, max_length=200)
    manufacturer: str = Field(..., min_length=2, max_length=120)
    category: Literal["Human", "Veterinary", "Cosmetic", "Generic", "Surgical"] = "Human"
    schedule_type: Literal["OTC", "H", "H1", "X"] = "OTC"
    hsn_code: str = Field(default="30049099", min_length=4, max_length=12)
    gst_rate: Literal[5, 18] = 5
    reorder_level: int = Field(default=20, ge=0)


class BatchInwardRequest(BaseModel):
    medicine_id: int = Field(..., gt=0)
    supplier_id: int = Field(..., gt=0)
    batch_number: str = Field(..., min_length=2, max_length=50)
    mfg_date: date
    expiry_date: date
    purchase_rate: float = Field(..., gt=0)
    mrp: float = Field(..., gt=0)
    selling_rate: float = Field(..., gt=0)
    stock_qty: int = Field(..., gt=0)


# --- Authentication & User Management ---
def _require_admin(request: Request) -> dict:
    user = getattr(request.state, "auth_user", None)
    if not user or user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="Only admin users can manage users.")
    return user


@app.get("/api/auth/status")
def auth_status(request: Request):
    user = _resolve_authenticated_user(request)
    if not user:
        return {"authenticated": False, "username": None, "role": None}
    return {"authenticated": True, "username": user["username"], "role": user["role"]}


@app.post("/api/auth/login")
def auth_login(payload: LoginRequest, response: Response):
    clean_username = payload.username.strip()
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "SELECT user_id, username, password_hash, role FROM app_users WHERE username = %s LIMIT 1;",
                (clean_username,),
            )
            user = cur.fetchone()

    if not user or not _verify_password(payload.password, user["password_hash"]):
        raise HTTPException(status_code=401, detail="Invalid username or password.")

    token = _create_session_token(user["username"])
    response.set_cookie(
        key=SESSION_COOKIE_NAME,
        value=token,
        httponly=True,
        samesite="lax",
        secure=COOKIE_SECURE,
        max_age=SESSION_TTL_SECONDS,
        path="/",
    )
    return {"authenticated": True, "username": user["username"], "role": user["role"]}


@app.post("/api/auth/logout")
def auth_logout(response: Response):
    response.delete_cookie(key=SESSION_COOKIE_NAME, path="/")
    return {"authenticated": False}


@app.get("/api/users")
def list_users(request: Request):
    _require_admin(request)
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT user_id, username, role, created_at FROM app_users ORDER BY user_id ASC;")
            rows = cur.fetchall()
    return {"users": rows}


@app.post("/api/users", status_code=201)
def create_user(payload: UserCreateRequest, request: Request):
    _require_admin(request)
    clean_username = payload.username.strip()
    pw_hash = _hash_password(payload.password)
    with get_db() as conn:
        try:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO app_users (username, password_hash, role)
                    VALUES (%s, %s, %s);
                    """,
                    (clean_username, pw_hash, payload.role),
                )
                new_id = cur.lastrowid
            conn.commit()
            return {"user_id": new_id, "message": f"User '{clean_username}' ({payload.role}) created."}
        except pymysql.MySQLError as exc:
            conn.rollback()
            err_code = exc.args[0] if exc.args else 500
            err_msg = exc.args[1] if len(exc.args) > 1 else str(exc)
            if err_code == 1062:
                raise HTTPException(status_code=400, detail=f"Username '{clean_username}' already exists.")
            raise HTTPException(status_code=500, detail=f"Database error ({err_code}): {err_msg}")


@app.delete("/api/users/{user_id}")
def delete_user(user_id: int, request: Request):
    current_user = _require_admin(request)
    with get_db() as conn:
        try:
            with conn.cursor() as cur:
                cur.execute("SELECT user_id, username, role FROM app_users WHERE user_id = %s;", (user_id,))
                target = cur.fetchone()
                if not target:
                    raise HTTPException(status_code=404, detail="User not found.")
                if int(target["user_id"]) == int(current_user["user_id"]):
                    raise HTTPException(status_code=400, detail="You cannot delete the currently logged-in user.")
                if target["role"] == "admin":
                    cur.execute("SELECT COUNT(*) AS cnt FROM app_users WHERE role = 'admin';")
                    if int(cur.fetchone()["cnt"]) <= 1:
                        raise HTTPException(status_code=400, detail="Cannot delete the last remaining admin user.")

                cur.execute("DELETE FROM app_users WHERE user_id = %s;", (user_id,))
            conn.commit()
            return {"user_id": user_id, "message": f"User '{target['username']}' deleted."}
        except HTTPException:
            conn.rollback()
            raise
        except pymysql.MySQLError as exc:
            conn.rollback()
            err_code = exc.args[0] if exc.args else 500
            err_msg = exc.args[1] if len(exc.args) > 1 else str(exc)
            raise HTTPException(status_code=500, detail=f"Database error ({err_code}): {err_msg}")


# --- Health, Store Profile, Suppliers & Master Catalog ---
@app.api_route("/api/health", methods=["GET", "HEAD"])
def health_check():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT store_id, firm_name, gstin, drug_license_no, state_code FROM store_profile LIMIT 1;")
            store = cur.fetchone()
            cur.execute("SELECT COUNT(*) AS total_medicines FROM medicines;")
            med_count = int(cur.fetchone()["total_medicines"])
    return {
        "status": "ok",
        "database": DB_CONFIG["database"],
        "store": store,
        "total_medicines": med_count,
    }


@app.put("/api/store")
def update_store_name(payload: StoreUpdateRequest):
    clean_name = payload.firm_name.strip()
    if len(clean_name) < 2:
        raise HTTPException(status_code=400, detail="Firm name must be at least 2 characters.")
    with get_db() as conn:
        try:
            with conn.cursor() as cur:
                cur.execute("UPDATE store_profile SET firm_name = %s;", (clean_name,))
            conn.commit()
        except pymysql.MySQLError as exc:
            conn.rollback()
            err_code = exc.args[0] if exc.args else 500
            err_msg = exc.args[1] if len(exc.args) > 1 else str(exc)
            raise HTTPException(status_code=500, detail=f"Database error ({err_code}): {err_msg}")
    return {"message": f"Store name updated to '{clean_name}'."}


@app.get("/api/suppliers")
def list_suppliers():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT supplier_id, supplier_name, gstin, phone, city FROM suppliers ORDER BY supplier_name ASC;")
            rows = cur.fetchall()
    return {"suppliers": rows}


@app.post("/api/suppliers", status_code=201)
def create_supplier(payload: SupplierCreateRequest):
    clean_gstin = payload.gstin.strip().upper() if payload.gstin else None
    with get_db() as conn:
        try:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO suppliers (supplier_name, gstin, phone, city)
                    VALUES (%s, %s, %s, %s);
                    """,
                    (
                        payload.supplier_name.strip(),
                        clean_gstin,
                        payload.phone.strip(),
                        payload.city.strip(),
                    ),
                )
                new_id = cur.lastrowid
            conn.commit()
            return {"supplier_id": new_id, "message": f"Supplier '{payload.supplier_name.strip()}' added."}
        except pymysql.MySQLError as exc:
            conn.rollback()
            err_code = exc.args[0] if exc.args else 500
            err_msg = exc.args[1] if len(exc.args) > 1 else str(exc)
            if err_code == 1062:
                raise HTTPException(status_code=400, detail="A supplier with this name or GSTIN already exists.")
            raise HTTPException(status_code=500, detail=f"Database error ({err_code}): {err_msg}")


@app.get("/api/medicines")
def list_medicines():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT medicine_id, brand_name, generic_name, manufacturer,
                       category, schedule_type, hsn_code, gst_rate, reorder_level
                FROM medicines
                ORDER BY brand_name ASC;
                """
            )
            rows = cur.fetchall()
    return {"medicines": rows}


@app.post("/api/medicines", status_code=201)
def create_medicine(payload: MedicineCreateRequest):
    with get_db() as conn:
        try:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO medicines (
                        brand_name, generic_name, manufacturer, category,
                        schedule_type, hsn_code, gst_rate, reorder_level
                    )
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s);
                    """,
                    (
                        payload.brand_name.strip(),
                        payload.generic_name.strip(),
                        payload.manufacturer.strip(),
                        payload.category,
                        payload.schedule_type,
                        payload.hsn_code.strip(),
                        float(payload.gst_rate),
                        payload.reorder_level,
                    ),
                )
                new_id = cur.lastrowid
            conn.commit()
            return {"medicine_id": new_id, "message": f"Added '{payload.brand_name.strip()}' to master catalog."}
        except pymysql.MySQLError as exc:
            conn.rollback()
            err_code = exc.args[0] if exc.args else 500
            err_msg = exc.args[1] if len(exc.args) > 1 else str(exc)
            if err_code == 1062:
                raise HTTPException(status_code=400, detail="This medicine brand already exists in the catalog.")
            raise HTTPException(status_code=500, detail=f"Database error ({err_code}): {err_msg}")


@app.post("/api/batches/inward", status_code=201)
def add_stock_inward(payload: BatchInwardRequest):
    if payload.expiry_date <= date.today():
        raise HTTPException(status_code=400, detail="Cannot inward an already expired batch.")
    if payload.mfg_date >= payload.expiry_date:
        raise HTTPException(status_code=400, detail="Manufacturing date must be earlier than expiry date.")
    if payload.selling_rate > payload.mrp:
        raise HTTPException(status_code=400, detail="Selling rate cannot exceed MRP.")

    clean_batch = payload.batch_number.strip().upper()
    with get_db() as conn:
        try:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO medicine_batches (
                        medicine_id, supplier_id, batch_number, mfg_date,
                        expiry_date, purchase_rate, mrp, selling_rate, stock_qty
                    )
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s);
                    """,
                    (
                        payload.medicine_id,
                        payload.supplier_id,
                        clean_batch,
                        payload.mfg_date,
                        payload.expiry_date,
                        payload.purchase_rate,
                        payload.mrp,
                        payload.selling_rate,
                        payload.stock_qty,
                    ),
                )
                new_batch_id = cur.lastrowid
            conn.commit()
            return {
                "batch_id": new_batch_id,
                "message": f"Batch {clean_batch} ({payload.stock_qty} units) added to inventory.",
            }
        except pymysql.MySQLError as exc:
            conn.rollback()
            err_code = exc.args[0] if exc.args else 500
            err_msg = exc.args[1] if len(exc.args) > 1 else str(exc)
            if err_code == 1062:
                raise HTTPException(status_code=400, detail="Batch number already exists for this medicine.")
            if err_code in (1452, 3819):
                raise HTTPException(status_code=400, detail=f"Validation failed: {err_msg}")
            raise HTTPException(status_code=500, detail=f"Database error ({err_code}): {err_msg}")


@app.delete("/api/batches/{batch_id}/expired")
def remove_expired_batch(batch_id: int):
    """Write off remaining stock of an expired batch so it is removed from active expiry alerts."""
    with get_db() as conn:
        try:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT b.batch_id, b.batch_number, b.expiry_date, b.stock_qty, m.brand_name
                    FROM medicine_batches b
                    JOIN medicines m ON m.medicine_id = b.medicine_id
                    WHERE b.batch_id = %s
                    FOR UPDATE;
                    """,
                    (batch_id,),
                )
                batch = cur.fetchone()
                if not batch:
                    raise HTTPException(status_code=404, detail="Batch not found.")
                if batch["expiry_date"] > date.today():
                    raise HTTPException(status_code=400, detail="Only expired batches can be removed.")
                if int(batch["stock_qty"]) <= 0:
                    raise HTTPException(status_code=400, detail="Expired batch stock is already zero.")

                removed_qty = int(batch["stock_qty"])
                cur.execute(
                    "UPDATE medicine_batches SET stock_qty = 0 WHERE batch_id = %s;",
                    (batch_id,),
                )
            conn.commit()
            return {
                "batch_id": batch_id,
                "removed_qty": removed_qty,
                "message": (
                    f"Removed {removed_qty} expired units of {batch['brand_name']} "
                    f"({batch['batch_number']}) from stock."
                ),
            }
        except HTTPException:
            conn.rollback()
            raise
        except pymysql.MySQLError as exc:
            conn.rollback()
            err_code = exc.args[0] if exc.args else 500
            err_msg = exc.args[1] if len(exc.args) > 1 else str(exc)
            raise HTTPException(status_code=500, detail=f"Database error ({err_code}): {err_msg}")


# --- FEFO Stock, Alerts & GSTR-1 Views ---
@app.get("/api/stock/fefo")
def get_fefo_stock(
    q: Optional[str] = Query(default=None, description="Search by brand, generic, or batch"),
    category: Optional[str] = Query(default=None, description="Filter by category"),
    limit: int = Query(default=150, ge=10, le=1500),
    offset: int = Query(default=0, ge=0, description="Pagination offset"),
):
    where_sql = " WHERE 1=1"
    params = []

    if q:
        where_sql += " AND (brand_name LIKE %s OR generic_name LIKE %s OR batch_number LIKE %s)"
        like_term = f"%{q.strip()}%"
        params.extend([like_term, like_term, like_term])

    if category and category != "All":
        where_sql += " AND category = %s"
        params.append(category)

    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute(f"SELECT COUNT(*) AS total FROM vw_fefo_available_stock{where_sql};", params)
            total_matching = int(cur.fetchone()["total"])

            cur.execute(
                f"SELECT * FROM vw_fefo_available_stock{where_sql} LIMIT %s OFFSET %s;",
                params + [limit, offset],
            )
            rows = cur.fetchall()
    return {
        "count": len(rows),
        "total_matching": total_matching,
        "offset": offset,
        "limit": limit,
        "items": rows,
    }


@app.get("/api/stock/inventory")
def get_stock_inventory(
    q: Optional[str] = Query(default=None, description="Search by brand, generic, manufacturer, batch, or supplier"),
    category: Optional[str] = Query(default=None, description="Filter by category"),
    status: Literal["all", "active", "near_expiry", "expired", "out_of_stock"] = Query(default="all"),
    limit: int = Query(default=150, ge=10, le=1500),
    offset: int = Query(default=0, ge=0, description="Pagination offset"),
):
    where_sql = " WHERE 1=1"
    params = []

    if q:
        where_sql += (
            " AND (m.brand_name LIKE %s OR m.generic_name LIKE %s "
            "OR m.manufacturer LIKE %s OR b.batch_number LIKE %s OR s.supplier_name LIKE %s)"
        )
        like_term = f"%{q.strip()}%"
        params.extend([like_term, like_term, like_term, like_term, like_term])

    if category and category != "All":
        where_sql += " AND m.category = %s"
        params.append(category)

    if status == "active":
        where_sql += " AND b.stock_qty > 0 AND b.expiry_date > CURDATE()"
    elif status == "near_expiry":
        where_sql += " AND b.stock_qty > 0 AND b.expiry_date > CURDATE() AND b.expiry_date <= DATE_ADD(CURDATE(), INTERVAL 60 DAY)"
    elif status == "expired":
        where_sql += " AND b.stock_qty > 0 AND b.expiry_date <= CURDATE()"
    elif status == "out_of_stock":
        where_sql += " AND b.stock_qty = 0"

    base_from = """
        FROM medicine_batches b
        JOIN medicines m ON m.medicine_id = b.medicine_id
        JOIN suppliers s ON s.supplier_id = b.supplier_id
    """

    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute(
                f"""
                SELECT
                    COUNT(*) AS total_matching,
                    COALESCE(SUM(b.stock_qty), 0) AS total_units,
                    ROUND(COALESCE(SUM(b.stock_qty * b.purchase_rate), 0), 2) AS total_cost_value,
                    ROUND(COALESCE(SUM(b.stock_qty * b.mrp), 0), 2) AS total_mrp_value,
                    ROUND(COALESCE(SUM(b.stock_qty * b.selling_rate), 0), 2) AS total_selling_value
                {base_from}{where_sql};
                """,
                params,
            )
            agg = cur.fetchone() or {}
            total_matching = int(agg.get("total_matching") or 0)
            summary = {
                "total_matching": total_matching,
                "total_units": int(agg.get("total_units") or 0),
                "total_cost_value": float(agg.get("total_cost_value") or 0),
                "total_mrp_value": float(agg.get("total_mrp_value") or 0),
                "total_selling_value": float(agg.get("total_selling_value") or 0),
            }

            cur.execute(
                f"""
                SELECT
                    b.batch_id,
                    b.medicine_id,
                    m.brand_name,
                    m.generic_name,
                    m.manufacturer,
                    m.category,
                    m.schedule_type,
                    m.hsn_code,
                    m.gst_rate,
                    s.supplier_name,
                    b.batch_number,
                    b.mfg_date,
                    b.expiry_date,
                    DATEDIFF(b.expiry_date, CURDATE()) AS days_to_expiry,
                    b.stock_qty,
                    b.purchase_rate,
                    b.mrp,
                    b.selling_rate
                {base_from}{where_sql}
                ORDER BY m.brand_name ASC, b.expiry_date ASC
                LIMIT %s OFFSET %s;
                """,
                params + [limit, offset],
            )
            rows = cur.fetchall()

    return {
        "count": len(rows),
        "total_matching": total_matching,
        "offset": offset,
        "limit": limit,
        "summary": summary,
        "items": rows,
    }


@app.get("/api/alerts/expiry")
def get_near_expiry_alerts():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT *, alert_status AS expiry_status FROM vw_near_expiry_batches LIMIT 200;")
            rows = cur.fetchall()
    return {"count": len(rows), "alerts": rows}


@app.get("/api/alerts/low-stock")
def get_low_stock_alerts():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT v.*,
                       v.active_stock_qty AS available_stock,
                       v.units_to_order AS shortfall_qty,
                       (
                           SELECT s.supplier_name
                           FROM medicine_batches b
                           JOIN suppliers s ON s.supplier_id = b.supplier_id
                           WHERE b.medicine_id = v.medicine_id
                           ORDER BY b.batch_id DESC
                           LIMIT 1
                       ) AS supplier_name
                FROM vw_low_stock_alerts v
                LIMIT 200;
                """
            )
            rows = cur.fetchall()
    return {"count": len(rows), "alerts": rows}


@app.get("/api/reports/gstr1")
def get_gstr1_summary():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT *,
                       total_units_sold AS total_qty_sold,
                       ROUND(total_cgst + total_sgst + total_igst, 2) AS total_tax_collected
                FROM vw_gstr1_hsn_summary;
                """
            )
            rows = cur.fetchall()
    return {"count": len(rows), "summary": rows}


# --- Sales Analytics ---
@app.get("/api/analytics/sales")
def get_sales_analytics():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT
                    COALESCE(SUM(CASE WHEN DATE(invoice_date) = CURDATE() THEN grand_total ELSE 0 END), 0) AS today_sales,
                    COALESCE(SUM(CASE WHEN DATE(invoice_date) = CURDATE() THEN 1 ELSE 0 END), 0) AS today_bills,
                    COALESCE(SUM(CASE WHEN DATE_FORMAT(invoice_date, '%%Y-%%m') = DATE_FORMAT(CURDATE(), '%%Y-%%m') THEN grand_total ELSE 0 END), 0) AS month_sales,
                    COALESCE(SUM(CASE WHEN DATE_FORMAT(invoice_date, '%%Y-%%m') = DATE_FORMAT(CURDATE(), '%%Y-%%m') THEN 1 ELSE 0 END), 0) AS month_bills,
                    COALESCE(SUM(grand_total), 0) AS total_revenue,
                    COUNT(*) AS total_invoices
                FROM invoices;
                """
            )
            raw_kpis = cur.fetchone() or {}
            kpis = {
                "today_sales": float(raw_kpis.get("today_sales") or 0),
                "today_bills": int(raw_kpis.get("today_bills") or 0),
                "month_sales": float(raw_kpis.get("month_sales") or 0),
                "month_bills": int(raw_kpis.get("month_bills") or 0),
                "total_revenue": float(raw_kpis.get("total_revenue") or 0),
                "total_invoices": int(raw_kpis.get("total_invoices") or 0),
            }

            cur.execute(
                """
                SELECT
                    DATE_FORMAT(DATE(invoice_date), '%%Y-%%m-%%d') AS sale_date,
                    COUNT(*) AS bill_count,
                    ROUND(SUM(subtotal), 2) AS taxable_total,
                    ROUND(SUM(cgst_total + sgst_total + igst_total), 2) AS tax_total,
                    ROUND(SUM(grand_total), 2) AS revenue
                FROM invoices
                WHERE invoice_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
                GROUP BY sale_date
                ORDER BY sale_date ASC;
                """
            )
            daily_sales = [
                {
                    "sale_date": r["sale_date"],
                    "bill_count": int(r["bill_count"] or 0),
                    "taxable_total": float(r["taxable_total"] or 0),
                    "tax_total": float(r["tax_total"] or 0),
                    "revenue": float(r["revenue"] or 0),
                }
                for r in cur.fetchall()
            ]

            cur.execute(
                """
                SELECT
                    DATE_FORMAT(invoice_date, '%%Y-%%m') AS sale_month,
                    COUNT(*) AS bill_count,
                    ROUND(SUM(subtotal), 2) AS taxable_total,
                    ROUND(SUM(cgst_total + sgst_total + igst_total), 2) AS tax_total,
                    ROUND(SUM(grand_total), 2) AS revenue
                FROM invoices
                WHERE invoice_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
                GROUP BY DATE_FORMAT(invoice_date, '%%Y-%%m')
                ORDER BY sale_month ASC;
                """
            )
            monthly_sales = [
                {
                    "sale_month": r["sale_month"],
                    "bill_count": int(r["bill_count"] or 0),
                    "taxable_total": float(r["taxable_total"] or 0),
                    "tax_total": float(r["tax_total"] or 0),
                    "revenue": float(r["revenue"] or 0),
                }
                for r in cur.fetchall()
            ]

            cur.execute(
                """
                SELECT
                    m.category,
                    COALESCE(SUM(ii.qty), 0) AS units_sold,
                    ROUND(COALESCE(SUM(ii.line_total), 0), 2) AS total_sales
                FROM invoice_items ii
                JOIN medicine_batches b ON b.batch_id = ii.batch_id
                JOIN medicines m ON m.medicine_id = b.medicine_id
                GROUP BY m.category
                ORDER BY total_sales DESC;
                """
            )
            category_breakdown = [
                {
                    "category": r["category"],
                    "units_sold": int(r["units_sold"] or 0),
                    "total_sales": float(r["total_sales"] or 0),
                }
                for r in cur.fetchall()
            ]

            cur.execute(
                """
                SELECT
                    payment_mode,
                    COUNT(*) AS bill_count,
                    ROUND(COALESCE(SUM(grand_total), 0), 2) AS total_sales
                FROM invoices
                GROUP BY payment_mode
                ORDER BY total_sales DESC;
                """
            )
            payment_breakdown = [
                {
                    "payment_mode": r["payment_mode"],
                    "bill_count": int(r["bill_count"] or 0),
                    "total_sales": float(r["total_sales"] or 0),
                }
                for r in cur.fetchall()
            ]

    return {
        "kpis": kpis,
        "daily_sales": daily_sales,
        "monthly_sales": monthly_sales,
        "category_breakdown": category_breakdown,
        "payment_breakdown": payment_breakdown,
    }


# --- Customers (B2B & B2C) ---
@app.get("/api/customers")
def list_customers(q: Optional[str] = None):
    with get_db() as conn:
        with conn.cursor() as cur:
            if q:
                like = f"%{q.strip()}%"
                cur.execute(
                    "SELECT * FROM customers WHERE customer_name LIKE %s OR phone LIKE %s ORDER BY customer_id DESC;",
                    (like, like),
                )
            else:
                cur.execute("SELECT * FROM customers ORDER BY customer_id ASC;")
            rows = cur.fetchall()
    return {"customers": rows}


@app.post("/api/customers", status_code=201)
def create_customer(payload: CustomerCreateRequest):
    clean_gstin = payload.customer_gstin.strip().upper() if payload.customer_gstin else None
    if payload.customer_type == "B2C":
        clean_gstin = None
        state_code = payload.state_code.strip()
    else:
        if not clean_gstin or len(clean_gstin) != 15:
            raise HTTPException(status_code=400, detail="A valid 15-digit GSTIN is required for B2B customers.")
        if not clean_gstin[:2].isdigit():
            raise HTTPException(status_code=400, detail="The first 2 characters of B2B GSTIN must be a 2-digit state code.")
        state_code = clean_gstin[:2]

    with get_db() as conn:
        try:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO customers (customer_name, phone, patient_or_animal_name, doctor_name, customer_gstin, state_code)
                    VALUES (%s, %s, %s, %s, %s, %s);
                    """,
                    (
                        payload.customer_name.strip(),
                        payload.phone.strip(),
                        payload.patient_or_animal_name.strip() if payload.patient_or_animal_name else None,
                        payload.doctor_name.strip() if payload.doctor_name else None,
                        clean_gstin,
                        state_code,
                    ),
                )
                new_id = cur.lastrowid
            conn.commit()
            return {"customer_id": new_id, "message": f"{payload.customer_type} customer '{payload.customer_name.strip()}' registered."}
        except pymysql.MySQLError as exc:
            conn.rollback()
            err_code = exc.args[0] if exc.args else 500
            err_msg = exc.args[1] if len(exc.args) > 1 else str(exc)
            raise HTTPException(status_code=500, detail=f"Database error ({err_code}): {err_msg}")


# --- Atomic GST Billing, Invoice History & Line-Item Returns ---
@app.get("/api/invoices")
def list_invoices(q: Optional[str] = None):
    sql = """
        SELECT i.invoice_id, i.invoice_number, i.invoice_date, i.payment_mode,
               i.subtotal AS subtotal_amount, i.cgst_total AS cgst_amount,
               i.sgst_total AS sgst_amount, i.igst_total AS igst_amount, i.grand_total,
               c.customer_name, c.phone AS customer_phone, c.customer_gstin, c.state_code AS customer_state,
               COUNT(ii.item_id) AS item_count
        FROM invoices i
        JOIN customers c ON c.customer_id = i.customer_id
        LEFT JOIN invoice_items ii ON ii.invoice_id = i.invoice_id
        WHERE 1=1
    """
    params = []
    if q:
        sql += " AND (i.invoice_number LIKE %s OR c.customer_name LIKE %s OR c.phone LIKE %s)"
        like = f"%{q.strip()}%"
        params.extend([like, like, like])

    sql += " GROUP BY i.invoice_id ORDER BY i.invoice_id DESC LIMIT 100;"

    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute(sql, params)
            rows = cur.fetchall()
    return {"count": len(rows), "invoices": rows}


@app.post("/api/invoices/generate", status_code=201)
def generate_gst_invoice(payload: InvoiceCreateRequest):
    items_json = json.dumps([item.model_dump() for item in payload.items])

    with get_db() as conn:
        try:
            with conn.cursor() as cur:
                cur.execute(
                    "CALL sp_generate_gst_invoice(%s, %s, %s, @out_inv_id, @out_inv_no);",
                    (payload.customer_id, payload.payment_mode, items_json),
                )
                summary = cur.fetchone()
                while cur.nextset():
                    pass

                if not summary or not summary.get("invoice_id"):
                    conn.rollback()
                    raise HTTPException(status_code=500, detail="Invoice procedure returned no summary.")

                invoice_id = summary["invoice_id"]
                full_invoice = _fetch_full_invoice(cur, invoice_id)

            # Persist the invoice and stock deduction permanently in MySQL
            conn.commit()
            return full_invoice

        except HTTPException:
            conn.rollback()
            raise
        except pymysql.MySQLError as exc:
            conn.rollback()
            err_code = exc.args[0] if exc.args else 500
            err_msg = exc.args[1] if len(exc.args) > 1 else str(exc)
            if err_code == 1644:
                raise HTTPException(status_code=400, detail=err_msg)
            raise HTTPException(status_code=500, detail=f"Database error ({err_code}): {err_msg}")


@app.get("/api/invoices/{invoice_id}")
def get_invoice_detail(invoice_id: int):
    with get_db() as conn:
        with conn.cursor() as cur:
            return _fetch_full_invoice(cur, invoice_id)


@app.delete("/api/invoices/{invoice_id}/items/{item_id}")
def return_invoice_item(invoice_id: int, item_id: int):
    with get_db() as conn:
        try:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT ii.item_id, ii.batch_id, ii.qty, m.brand_name, b.batch_number
                    FROM invoice_items ii
                    JOIN medicine_batches b ON b.batch_id = ii.batch_id
                    JOIN medicines m ON m.medicine_id = b.medicine_id
                    WHERE ii.invoice_id = %s AND ii.item_id = %s;
                    """,
                    (invoice_id, item_id),
                )
                target = cur.fetchone()
                if not target:
                    raise HTTPException(status_code=404, detail="Invoice line item not found.")

                cur.execute(
                    "DELETE FROM invoice_items WHERE invoice_id = %s AND item_id = %s;",
                    (invoice_id, item_id),
                )
                cur.execute(
                    """
                    SELECT COUNT(*) AS cnt
                    FROM information_schema.triggers
                    WHERE trigger_schema = DATABASE()
                      AND trigger_name = 'trg_restore_stock_after_item_delete';
                    """
                )
                if int((cur.fetchone() or {}).get("cnt") or 0) == 0:
                    cur.execute(
                        "UPDATE medicine_batches SET stock_qty = stock_qty + %s WHERE batch_id = %s;",
                        (int(target["qty"]), int(target["batch_id"])),
                    )

                cur.execute("SELECT state_code FROM store_profile LIMIT 1;")
                store = cur.fetchone() or {"state_code": "09"}

                cur.execute(
                    """
                    SELECT c.state_code AS customer_state
                    FROM invoices i
                    JOIN customers c ON c.customer_id = i.customer_id
                    WHERE i.invoice_id = %s;
                    """,
                    (invoice_id,),
                )
                inv_meta = cur.fetchone()
                if not inv_meta:
                    raise HTTPException(status_code=404, detail="Parent invoice not found.")

                cur.execute(
                    "SELECT qty, unit_price AS unit_rate, discount_pct, gst_rate FROM invoice_items WHERE invoice_id = %s;",
                    (invoice_id,),
                )
                remaining = cur.fetchall()

                if not remaining:
                    cur.execute("DELETE FROM invoices WHERE invoice_id = %s;", (invoice_id,))
                    conn.commit()
                    return {
                        "invoice_deleted": True,
                        "message": (
                            f"Returned {target['qty']} x {target['brand_name']} ({target['batch_number']}). "
                            "Stock restored via MySQL trigger and empty invoice removed."
                        ),
                    }

                intrastate = store["state_code"] == inv_meta["customer_state"]
                sub_total = 0.0
                cgst_total = 0.0
                sgst_total = 0.0
                igst_total = 0.0

                for row in remaining:
                    disc = float(row.get("discount_pct") or 0.0)
                    taxable = round(float(row["unit_rate"]) * int(row["qty"]) * (1.0 - disc / 100.0), 2)
                    gst_amt = round(taxable * (float(row["gst_rate"]) / 100.0), 2)
                    sub_total += taxable
                    if intrastate:
                        half = round(gst_amt / 2.0, 2)
                        cgst_total += half
                        sgst_total += round(gst_amt - half, 2)
                    else:
                        igst_total += gst_amt

                grand_total = round(sub_total + cgst_total + sgst_total + igst_total, 2)

                cur.execute(
                    """
                    UPDATE invoices
                    SET subtotal = %s,
                        cgst_total = %s,
                        sgst_total = %s,
                        igst_total = %s,
                        grand_total = %s
                    WHERE invoice_id = %s;
                    """,
                    (
                        round(sub_total, 2),
                        round(cgst_total, 2),
                        round(sgst_total, 2),
                        round(igst_total, 2),
                        grand_total,
                        invoice_id,
                    ),
                )
                updated_invoice = _fetch_full_invoice(cur, invoice_id)
            conn.commit()
            return {
                "invoice_deleted": False,
                "message": (
                    f"Returned {target['qty']} x {target['brand_name']} ({target['batch_number']}). "
                    "Stock restored via MySQL trigger and invoice totals updated."
                ),
                "data": updated_invoice,
            }
        except HTTPException:
            conn.rollback()
            raise
        except pymysql.MySQLError as exc:
            conn.rollback()
            err_code = exc.args[0] if exc.args else 500
            err_msg = exc.args[1] if len(exc.args) > 1 else str(exc)
            raise HTTPException(status_code=500, detail=f"Database error ({err_code}): {err_msg}")


def _fetch_full_invoice(cur, invoice_id: int):
    cur.execute("SELECT * FROM store_profile LIMIT 1;")
    store = cur.fetchone()

    cur.execute(
        """
        SELECT i.*,
               i.subtotal AS subtotal_amount,
               i.cgst_total AS cgst_amount,
               i.sgst_total AS sgst_amount,
               i.igst_total AS igst_amount,
               c.customer_name, c.phone AS customer_phone,
               c.patient_or_animal_name, c.doctor_name, c.customer_gstin, c.state_code AS customer_state
        FROM invoices i
        JOIN customers c ON c.customer_id = i.customer_id
        WHERE i.invoice_id = %s;
        """,
        (invoice_id,),
    )
    header = cur.fetchone()
    if not header:
        raise HTTPException(status_code=404, detail="Invoice not found.")

    cur.execute(
        """
        SELECT ii.*, ii.unit_price AS unit_rate,
               m.brand_name, m.generic_name, m.category, m.schedule_type, m.hsn_code,
               b.batch_number, b.expiry_date, b.mrp
        FROM invoice_items ii
        JOIN medicine_batches b ON b.batch_id = ii.batch_id
        JOIN medicines m ON m.medicine_id = b.medicine_id
        WHERE ii.invoice_id = %s
        ORDER BY ii.item_id ASC;
        """,
        (invoice_id,),
    )
    lines = cur.fetchall()

    return {"store": store, "invoice": header, "items": lines}


frontend_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "frontend"))
if os.path.isdir(frontend_dir):
    app.mount("/", StaticFiles(directory=frontend_dir, html=True), name="frontend")