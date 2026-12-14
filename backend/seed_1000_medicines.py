from datetime import date, timedelta
import json
import random
import pymysql
from main import DB_CONFIG

HUMAN_SALTS = [
    ("Azithral", "Azithromycin", "Alembic", "H", "30042019", 5.0),
    ("Pan-D", "Pantoprazole 40mg + Domperidone 30mg", "Alkem", "H", "30049099", 5.0),
    ("Telma", "Telmisartan 40mg", "Glenmark", "H", "30049099", 5.0),
    ("Glycomet-GP", "Glimepiride + Metformin", "USV Ltd", "H", "30049099", 5.0),
    ("Montair-LC", "Montelukast 10mg + Levocetirizine 5mg", "Cipla", "H", "30049099", 5.0),
    ("Calpol", "Paracetamol", "GSK", "OTC", "30049099", 5.0),
    ("Shelcal", "Calcium 500mg + Vitamin D3", "Torrent", "OTC", "30049099", 5.0),
    ("Clavam", "Amoxicillin + Clavulanic Acid", "Alkem", "H", "30041030", 5.0),
    ("Ecosprin", "Aspirin Gastro-Resistant", "USV Ltd", "OTC", "30049099", 5.0),
    ("Atorva", "Atorvastatin", "Zydus", "H", "30049099", 5.0),
    ("Allegra", "Fexofenadine Hydrochloride", "Sanofi", "OTC", "30049099", 5.0),
    ("Zerodol-SP", "Aceclofenac + Paracetamol + Serratiopeptidase", "Ipca", "H", "30049099", 5.0),
    ("Razo-D", "Rabeprazole 20mg + Domperidone 30mg", "Dr. Reddy's", "H", "30049099", 5.0),
    ("Taxim-O", "Cefixime", "Alkem", "H", "30042019", 5.0),
    ("Becosules", "Vitamin B-Complex + Vitamin C", "Pfizer", "OTC", "30045020", 5.0),
    ("Limcee", "Ascorbic Acid Chewable 500mg", "Abbott", "OTC", "30045020", 5.0),
    ("Omez", "Omeprazole 20mg", "Dr. Reddy's", "OTC", "30049099", 5.0),
    ("Neurobion Forte", "Mecobalamin + Pyridoxine + Nicotinamide", "Procter & Gamble", "OTC", "30045020", 5.0),
    ("Thyronorm", "Levothyroxine Sodium", "Abbott", "H", "30043919", 5.0),
    ("Amlokind-AT", "Amlodipine 5mg + Atenolol 50mg", "Mankind", "H", "30049099", 5.0),
    ("Digene", "Magaldrate + Simethicone", "Abbott", "OTC", "30049099", 5.0),
    ("Betadine Gargle", "Povidone-Iodine 2% w/v", "Win-Medicare", "OTC", "30049099", 5.0),
    ("Ascoril LS", "Levosalbutamol + Ambroxol + Guaifenesin", "Glenmark", "H", "30049099", 5.0),
    ("Ciplox Eye Drops", "Ciprofloxacin 0.3% w/v", "Cipla", "H", "30042019", 5.0),
    ("Volini Gel", "Diclofenac Diethylamine + Methyl Salicylate", "Sun Pharma", "OTC", "30049099", 5.0),
]
HUMAN_FORMS = ["10mg Tab", "20mg Tab", "40mg Tab", "50mg Tab", "100mg Tab", "250mg Cap", "500mg Tab", "650mg Tab", "60ml Syrup", "100ml Susp", "15g Gel", "10ml Drops", "SR Tab", "Forte Tab", "Plus Tab", "DS Susp", "MD Tab", "Kid Tab", "XR Tab", "30ml Vial"]

COSMETIC_LINES = [
    ("Pilgrim", "Niacinamide 10% + Zinc Serum", "Pilgrim India", "33049990", 18.0),
    ("Pilgrim", "Redensyl + Anagain Hair Growth Serum", "Pilgrim India", "33059090", 18.0),
    ("Cetaphil", "Gentle Skin Hydrating Cleanser", "Galderma", "33049990", 18.0),
    ("Minimalist", "Salicylic Acid 2% Face Cleanser", "Uprising Science", "33049990", 18.0),
    ("Neutrogena", "Ultra Sheer Dry-Touch Sunscreen SPF 50+", "Johnson & Johnson", "33049990", 18.0),
    ("Bioderma", "Sebium Hydra Moisturizing Cream", "NAOS Skin Care", "33049990", 18.0),
    ("La Shield", "Fisico Matte Mineral Sunscreen SPF 50", "Glenmark", "33049990", 18.0),
    ("Sebamed", "Clear Face Cleansing Foam pH 5.5", "Sebapharma", "33049990", 18.0),
    ("Dermaco", "Hyaluronic Acid 2% + Vitamin B5 Serum", "Honasa Consumer", "33049990", 18.0),
    ("Himalaya", "Purifying Neem Face Wash", "Himalaya Wellness", "33049990", 18.0),
]
COSMETIC_PACKS = ["30ml Dropper", "50ml Tube", "75ml Tube", "100ml Pump", "125ml Bottle", "150ml Tube", "200ml Lotion", "250ml Wash", "50g Cream", "100g Gel", "15g Under-Eye", "30g Night Gel", "60ml Mist", "120ml Toner", "80g Scrub", "100ml Oil", "200ml Shampoo", "150ml Conditioner", "40g SPF Stick", "75g Balm"]

VET_LINES = [
    ("Intas Vet", "Meloxicam + Paracetamol Bolus", "Intas Animal Health", "H", "30049099", 5.0),
    ("Virbac Vet", "Ivermectin 1% w/v Injection", "Virbac Animal Health", "H", "30049099", 5.0),
    ("Vetoquinol", "Enrofloxacin 10% Veterinary Inj", "Vetoquinol India", "H", "30042019", 5.0),
    ("Zoetis Vet", "Ceftiofur Sodium Sterile Powder", "Zoetis India", "H", "30042019", 5.0),
    ("Himalaya Vet", "Liv.52 Protec Liquid Liver Tonic", "Himalaya Animal Health", "OTC", "30049099", 5.0),
    ("MSD Vet", "Albendazole + Ivermectin Oral Susp", "MSD Animal Health", "OTC", "30049099", 5.0),
    ("Neomec Vet", "Oxytetracycline Long Acting Inj", "Intas Animal Health", "H", "30042019", 5.0),
    ("Calvimax Vet", "Chelated Calcium + Phosphorus + Vit D3", "Cargill Animal Nutrition", "OTC", "23099090", 5.0),
    ("Ectomin Vet", "Cypermethrin Ectoparasiticide Wash", "Elanco Animal Health", "OTC", "38089199", 18.0),
    ("Mastiwok Vet", "Intramammary Cefoperazone Suspension", "Alivira Animal Health", "H", "30042019", 5.0),
]
VET_PACKS = ["1 Bolus Strip", "4 Bolus Pack", "10ml Vial", "30ml Vial", "100ml Vial", "250ml Oral", "500ml Drench", "1L Can", "5L Herd Can", "50g Powder", "100g Sachet", "500g Mineral Mix", "1kg Feed Supp", "10 Tab Pet Pack", "20 Tab Pet Pack", "60ml Pet Syrup", "100ml Spot-On", "15g Wound Spray", "100ml Antiseptic", "1 Syringe Tube"]

SURGICAL_LINES = [
    ("Romsons", "Sterile Latex Surgical Gloves", "Romsons Scientific", "40151100", 5.0),
    ("Romsons", "IV Cannula Venflon Fixator", "Romsons Scientific", "90183930", 5.0),
    ("Dispovan", "Single-Use Sterile Syringe with Needle", "HMD Healthcare", "90183100", 5.0),
    ("3M Littmann", "Micropore Surgical Paper Tape", "3M India", "30051090", 5.0),
    ("Johnson & Johnson", "Ethicon Absorbable Surgical Suture", "J&J Medical", "30061010", 5.0),
]
SURGICAL_PACKS = ["Size 6.5 Pair", "Size 7.0 Pair", "Size 7.5 Pair", "Size 8.0 Pair", "2ml Box/10", "5ml Box/10", "10ml Box/10", "18G Green", "20G Pink", "22G Blue", "24G Yellow", "1-Inch Roll", "2-Inch Roll", "3-Inch Roll", "Gauze Swab 10x10", "Crepe Bandage 10cm", "N95 Respirator", "Digital Thermometer", "Foley Catheter 16Fr", "Urine Bag 2000ml"]


def build_catalog():
    items = []
    # 1. 500 Human Medicines (25 salts x 20 forms = 500)
    for idx, (brand, salt, mfg, sched, hsn, gst) in enumerate(HUMAN_SALTS, start=1):
        for f_idx, form in enumerate(HUMAN_FORMS, start=1):
            items.append((f"{brand} {form}", f"{salt} ({form})", mfg, "Human", sched, hsn, gst, 25))

    # 2. 200 Cosmetic Medicines (10 lines x 20 packs = 200)
    for brand, comp, mfg, hsn, gst in COSMETIC_LINES:
        for pack in COSMETIC_PACKS:
            items.append((f"{brand} {comp} - {pack}", comp, mfg, "Cosmetic", "OTC", hsn, gst, 15))

    # 3. 200 Veterinary Medicines (10 lines x 20 packs = 200)
    for brand, comp, mfg, sched, hsn, gst in VET_LINES:
        for pack in VET_PACKS:
            items.append((f"{brand} {comp} ({pack})", comp, mfg, "Veterinary", sched, hsn, gst, 20))

    # 4. 100 Surgical Items (5 lines x 20 packs = 100)
    for brand, comp, mfg, hsn, gst in SURGICAL_LINES:
        for pack in SURGICAL_PACKS:
            items.append((f"{brand} {comp} [{pack}]", comp, mfg, "Surgical", "OTC", hsn, gst, 30))

    return items  # Exact 500 + 200 + 200 + 100 = 1000 items


def run_seed():
    random.seed(42)
    today = date.today()
    conn = pymysql.connect(**DB_CONFIG)
    try:
        with conn.cursor() as cur:
            # Keep only allowed GST slabs (5% and 18%) on existing medicine rows
            cur.execute("UPDATE medicines SET gst_rate = 5.00 WHERE gst_rate NOT IN (5.00, 18.00);")

            cur.execute("SELECT supplier_id FROM suppliers ORDER BY supplier_id ASC;")
            supplier_ids = [r["supplier_id"] for r in cur.fetchall()]
            if not supplier_ids:
                raise RuntimeError("No suppliers found. Run 04_seed_data.sql first.")

            catalog = build_catalog()
            inserted_meds = 0
            inserted_batches = 0

            for i, med in enumerate(catalog, start=1):
                brand_name, generic_name, mfg, cat, sched, hsn, gst, reorder = med
                cur.execute(
                    """
                    INSERT IGNORE INTO medicines (
                        brand_name, generic_name, manufacturer, category,
                        schedule_type, hsn_code, gst_rate, reorder_level
                    )
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s);
                    """,
                    (brand_name, generic_name, mfg, cat, sched, hsn, gst, reorder),
                )
                if cur.rowcount == 1:
                    inserted_meds += 1
                    med_id = cur.lastrowid
                    sup_id = supplier_ids[i % len(supplier_ids)]
                    prefix = {"Human": "HM", "Cosmetic": "CS", "Veterinary": "VT", "Surgical": "SG"}[cat]
                    batch_no = f"{prefix}-{2600 + i}"
                    mfg_d = today - timedelta(days=random.randint(20, 150))
                    exp_d = today + timedelta(days=random.randint(45, 720))
                    purchase = round(random.uniform(15.0, 260.0), 2)
                    mrp = round(purchase * random.uniform(1.28, 1.45), 2)
                    selling = round(mrp * random.uniform(0.90, 0.96), 2)
                    qty = random.randint(25, 140)

                    cur.execute(
                        """
                        INSERT IGNORE INTO medicine_batches (
                            medicine_id, supplier_id, batch_number, mfg_date,
                            expiry_date, purchase_rate, mrp, selling_rate, stock_qty
                        )
                        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s);
                        """,
                        (med_id, sup_id, batch_no, mfg_d, exp_d, purchase, mrp, selling, qty),
                    )
                    if cur.rowcount == 1:
                        inserted_batches += 1

            # Seed sample daily & monthly historical invoices if fewer than 5 invoices exist
            cur.execute("SELECT COUNT(*) AS c FROM invoices;")
            if cur.fetchone()["c"] < 5:
                cur.execute("SELECT customer_id FROM customers ORDER BY customer_id ASC;")
                cust_ids = [r["customer_id"] for r in cur.fetchall()]
                cur.execute(
                    """
                    SELECT batch_id FROM medicine_batches
                    WHERE expiry_date > DATE_ADD(CURDATE(), INTERVAL 60 DAY) AND stock_qty >= 20
                    ORDER BY batch_id DESC LIMIT 20;
                    """
                )
                batch_ids = [r["batch_id"] for r in cur.fetchall()]
                modes = ["Cash", "UPI", "Card", "UPI", "Cash"]

                for offset_days in [90, 62, 35, 14, 7, 4, 2, 1, 0]:
                    if len(batch_ids) < 2 or not cust_ids:
                        break
                    sample_items = json.dumps([
                        {"batch_id": batch_ids[offset_days % len(batch_ids)], "qty": 2, "discount_pct": 0.0},
                        {"batch_id": batch_ids[(offset_days + 3) % len(batch_ids)], "qty": 1, "discount_pct": 5.0},
                    ])
                    cur.execute(
                        "CALL sp_generate_gst_invoice(%s, %s, %s, @out_id, @out_no);",
                        (cust_ids[offset_days % len(cust_ids)], modes[offset_days % len(modes)], sample_items),
                    )
                    summary = cur.fetchone()
                    while cur.nextset():
                        pass
                    if summary and summary.get("invoice_id") and offset_days > 0:
                        cur.execute(
                            "UPDATE invoices SET invoice_date = DATE_SUB(NOW(), INTERVAL %s DAY) WHERE invoice_id = %s;",
                            (offset_days, summary["invoice_id"]),
                        )

        conn.commit()
        print(f"Done! Inserted {inserted_meds} new medicines (500 Human, 200 Cosmetic, 200 Vet, 100 Surgical) and {inserted_batches} batches.")
    finally:
        conn.close()


if __name__ == "__main__":
    run_seed()