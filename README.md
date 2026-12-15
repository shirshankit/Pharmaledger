# Shri Mali Medical Hall (`PharmaLedger`)

3NF Medical, Veterinary, Cosmetic, Generic & Surgical Pharmacy POS and GST Inventory Management System built with **FastAPI**, **MySQL 8.4**, and a single-file **HTML/JS** frontend.

## Tech Stack

- **Backend:** Python, FastAPI, PyMySQL (`autocommit=False`), Uvicorn (`backend/main.py`)
- **Frontend:** Vanilla HTML/CSS/JS + Chart.js (`frontend/index.html`) served by FastAPI
- **Database:** MySQL 8.4 (`pharmaledger`) with 7 normalized tables, 4 SQL views, 3 triggers, and 1 stored procedure (`database/pharmaledger_backup.sql`)

## Database Schema & Objects

- **Tables (8):** `store_profile`, `suppliers`, `customers`, `medicines` (260 seeded SKUs from the master PDF across `Human`, `Veterinary`, `Cosmetic`, `Surgical`), `medicine_batches`, `invoices`, `invoice_items`, `app_users`
- **Views (4):** `vw_fefo_available_stock`, `vw_near_expiry_batches`, `vw_low_stock_alerts`, `vw_gstr1_hsn_summary`
- **Triggers (3):** `trg_validate_batch_before_sale`, `trg_deduct_stock_after_sale`, `trg_restore_stock_after_item_delete`
- **Stored Procedure (1):** `sp_generate_gst_invoice`

## Validation Rules

- Every write endpoint commits explicitly on success and rolls back on failure (`autocommit=False`).
- Allowed GST slabs: `5%`, `18%`.
- Customer and supplier phone numbers: strictly 10 numeric digits (`^\d{10}$`).
- Party and location text fields (`customer_name`, `patient_or_animal_name`, `doctor_name`, `supplier_name`, `city`): max 50 characters.
- `B2C` customers clear `customer_gstin` to `None`; `B2B` customers require a 15-character GSTIN and sync its first 2 digits to `state_code`.

## Features (8 Tabs)

1. **POS Billing Counter** — FEFO batch search, pagination, quick customer modal, GST cart & invoice generation
2. **Stock, Expiry & Price** — Complete batch inventory with quantity, expiry status, purchase rate, MRP, and selling price
3. **Purchase / Stock Inward** — Batch inward entry & master medicine catalog registration
4. **Customers & Suppliers (B2B/B2C)** — B2C/B2B customer & wholesale supplier management
5. **Sales Analytics (Charts)** — KPIs, daily/monthly bar & line charts, category & payment mode pie charts
6. **Past Invoices & Returns** — Invoice lookup, printable GST receipt, and line-item stock return
7. **Expiry & Low-Stock Alerts** — Near-expiry/expired batches (with expired stock removal) and reorder shortfall alerts
8. **GSTR-1 HSN Report** — Monthly HSN-wise taxable value and CGST/SGST/IGST summary

## Setup & Run

1. **Restore database (if setting up fresh):**
   ```bash
   mysql -u pharma_app -p pharmaledger < database/pharmaledger_backup.sql
   ```
2. **Install Python dependencies:**
   ```bash
   cd backend
   python3 -m venv .venv
   .venv/bin/pip install -r requirements.txt
   ```
3. **Configure login credentials (recommended before exposing online):**
   Copy `.env.example` to `.env` (or export environment variables):
   - `APP_AUTH_USER` (default: `shirshankit`)
   - `APP_AUTH_PASSWORD` (default: `ShriMali@2026` — change in production; additional `admin`/`staff` users can be added or deleted from **Manage Users** in the UI)
   - `APP_SESSION_SECRET` (random secret string so sessions survive restarts)
   - `APP_COOKIE_SECURE=true` when serving over HTTPS
4. **Start the server:**
   ```bash
   cd backend
   .venv/bin/uvicorn main:app --reload --host 127.0.0.1 --port 8000
   ```
5. **Verify health & open UI:**
   - Health API: `http://127.0.0.1:8000/api/health`
   - Web App: `http://127.0.0.1:8000/`

## Free Cloud Deployment (Render + Raff Technologies — No Credit Card)

1. **Create a free MySQL 8.4 database on Raff Technologies (`rafftechnologies.com`):**
   - Create a MySQL 8.4 database and copy its `Host`, `Port`, `User`, `Password`, and `Database` name.
   - Import the cloud-ready SQL file (without `DEFINER` clauses) from your terminal:
     ```bash
     mysql -h <RAFF_HOST> -P <RAFF_PORT> -u <RAFF_USER> -p --ssl-mode=REQUIRED <RAFF_DB> < database/pharmaledger_cloud.sql
     ```
2. **Deploy the web service on Render (`render.com`):**
   - Connect your GitHub repository (`Blueprint` using `render.yaml`, or Web Service with root directory `backend`, build `pip install -r requirements.txt`, start `uvicorn main:app --host 0.0.0.0 --port $PORT`).
   - Fill in `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`, `APP_AUTH_PASSWORD` (with `DB_SSL=true` and `APP_COOKIE_SECURE=true` already set in `render.yaml`).
   - *(Optional)* Ping `https://<your-app>.onrender.com/api/health` every 10–14 minutes via `cron-job.org` to avoid Render's 15-minute idle sleep.

## 24×7 Free Cloud Deployment (Azure for Students + DuckDNS + HTTPS)

1. Launch an **Ubuntu 22.04 / 24.04** VM on **Azure for Students** and open inbound **TCP ports 80 and 443** in the VM's Network Security Group.
2. Create a free subdomain on **DuckDNS** (e.g., `shrimalimedical.duckdns.org`) pointing to the VM's Public IP.
3. Clone this repository on the VM and run:
   ```bash
   sudo APP_AUTH_PASSWORD="YourStrongPassword" bash deploy/setup_server.sh shrimalimedical.duckdns.org
   ```
   This installs MySQL 8.4, restores `database/pharmaledger_backup.sql`, creates the Python `.venv`, configures `pharmaledger.service` (`systemd`, `Restart=always`), and enables free automatic HTTPS via Caddy.
