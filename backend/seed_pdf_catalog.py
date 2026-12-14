from datetime import date, timedelta
import json
import random
import pymysql
from main import DB_CONFIG

# Master catalog transcribed from the 15-page PDF (260 SKUs across 4 divisions).
# Project rule: allowed GST slabs are strictly 5% and 18% (12% items align to 5%).
# Tuple format: (code, brand_name, composition, pack, category, manufacturer, schedule, hsn, gst_rate, mrp, reorder_level)

HUMAN_ITEMS = [
    ("HM-001", "Dolo 650 Tablet", "Paracetamol 650 mg", "15 Tabs", "Human", "Micro Labs", "OTC", "30049099", 5.0, 33.60, 40),
    ("HM-002", "Calpol 500 Tablet", "Paracetamol 500 mg", "15 Tabs", "Human", "GSK", "OTC", "30049099", 5.0, 15.10, 40),
    ("HM-003", "Crocin Advance 500", "Paracetamol 500 mg", "20 Tabs", "Human", "Haleon", "OTC", "30049099", 5.0, 20.00, 35),
    ("HM-004", "Combiflam Tablet", "Ibuprofen 400 mg + Paracetamol 325 mg", "20 Tabs", "Human", "Sanofi", "OTC", "30049099", 5.0, 45.50, 30),
    ("HM-005", "Zerodol-SP Tablet", "Aceclofenac 100 mg + Paracetamol 325 mg + Serratiopeptidase 15 mg", "10 Tabs", "Human", "Ipca", "H", "30049099", 5.0, 118.00, 25),
    ("HM-006", "Zerodol-P Tablet", "Aceclofenac 100 mg + Paracetamol 325 mg", "10 Tabs", "Human", "Ipca", "H", "30049099", 5.0, 66.00, 25),
    ("HM-007", "Voveran SR 100", "Diclofenac Sodium 100 mg", "15 Tabs", "Human", "Novartis", "H", "30049099", 5.0, 142.00, 20),
    ("HM-008", "Ultracet Tablet", "Tramadol 37.5 mg + Paracetamol 325 mg", "15 Tabs", "Human", "Janssen", "H", "30049099", 5.0, 235.00, 15),
    ("HM-009", "Meftal-Spas Tablet", "Mefenamic Acid 250 mg + Dicyclomine 10 mg", "10 Tabs", "Human", "Blue Cross", "H", "30049099", 5.0, 52.00, 30),
    ("HM-010", "Nucoxia 90 Tablet", "Etoricoxib 90 mg", "15 Tabs", "Human", "Zydus", "H", "30049099", 5.0, 268.00, 20),
    ("HM-011", "Augmentin 625 Duo", "Amoxicillin 500 mg + Clavulanic Acid 125 mg", "10 Tabs", "Human", "GSK", "H", "30041030", 5.0, 223.40, 30),
    ("HM-012", "Moxikind-CV 625", "Amoxicillin 500 mg + Clavulanic Acid 125 mg", "10 Tabs", "Human", "Mankind", "H", "30041030", 5.0, 204.00, 30),
    ("HM-013", "Azithral 500 Tablet", "Azithromycin 500 mg", "5 Tabs", "Human", "Alembic", "H", "30042019", 5.0, 131.50, 30),
    ("HM-014", "Azee 500 Tablet", "Azithromycin 500 mg", "5 Tabs", "Human", "Cipla", "H", "30042019", 5.0, 132.00, 30),
    ("HM-015", "Taxim-O 200 Tablet", "Cefixime 200 mg", "10 Tabs", "Human", "Alkem", "H1", "30042019", 5.0, 118.50, 25),
    ("HM-016", "Zifi 200 Tablet", "Cefixime 200 mg", "10 Tabs", "Human", "FDC", "H1", "30042019", 5.0, 119.00, 25),
    ("HM-017", "Cepodem 200 Tablet", "Cefpodoxime Proxetil 200 mg", "10 Tabs", "Human", "Sun Pharma", "H1", "30042019", 5.0, 215.00, 20),
    ("HM-018", "Ciplox 500 Tablet", "Ciprofloxacin 500 mg", "10 Tabs", "Human", "Cipla", "H", "30042019", 5.0, 46.80, 25),
    ("HM-019", "Levomac 500 Tablet", "Levofloxacin 500 mg", "10 Tabs", "Human", "Macleods", "H", "30042019", 5.0, 96.00, 20),
    ("HM-020", "Norflox-TZ Tablet", "Norfloxacin 400 mg + Tinidazole 600 mg", "10 Tabs", "Human", "Cipla", "H", "30042019", 5.0, 94.50, 25),
    ("HM-021", "O2 Tablet", "Ofloxacin 200 mg + Ornidazole 500 mg", "10 Tabs", "Human", "Medley", "H", "30042019", 5.0, 168.00, 25),
    ("HM-022", "Flagyl 400 Tablet", "Metronidazole 400 mg", "15 Tabs", "Human", "Abbott", "H", "30049099", 5.0, 23.40, 30),
    ("HM-023", "Doxy-1 L-DR Forte", "Doxycycline 100 mg + Lactic Acid Bacillus", "10 Caps", "Human", "USV Ltd", "H", "30042019", 5.0, 89.00, 20),
    ("HM-024", "Monocef 1g Injection", "Ceftriaxone 1000 mg", "1 Vial", "Human", "Aristo", "H1", "30042019", 5.0, 65.80, 20),
    ("HM-025", "Piptaz 4.5g Injection", "Piperacillin 4000 mg + Tazobactam 500 mg", "1 Vial", "Human", "Cipla", "H1", "30041030", 5.0, 485.00, 10),
    ("HM-026", "Pan 40 Tablet", "Pantoprazole 40 mg", "15 Tabs", "Human", "Alkem", "H", "30049099", 5.0, 170.00, 35),
    ("HM-027", "Pan-D Capsule", "Pantoprazole 40 mg + Domperidone 30 mg", "15 Caps", "Human", "Alkem", "H", "30049099", 5.0, 218.00, 35),
    ("HM-028", "Omez 20 Capsule", "Omeprazole 20 mg", "20 Caps", "Human", "Dr. Reddy's", "OTC", "30049099", 5.0, 62.00, 30),
    ("HM-029", "Razo-D Capsule", "Rabeprazole 20 mg + Domperidone 30 mg", "15 Caps", "Human", "Dr. Reddy's", "H", "30049099", 5.0, 234.00, 25),
    ("HM-030", "Aciloc 150 Tablet", "Ranitidine 150 mg", "30 Tabs", "Human", "Cadila", "H", "30049099", 5.0, 44.50, 25),
    ("HM-031", "Digene Gel Mint", "Magnesium Hydroxide + Simethicone + Magaldrate", "200 ml", "Human", "Abbott", "OTC", "30049099", 5.0, 148.00, 20),
    ("HM-032", "Gelusil MPS Liquid", "Activated Dimethicone + Magnesium Hydroxide", "200 ml", "Human", "Pfizer", "OTC", "30049099", 5.0, 139.00, 20),
    ("HM-033", "Ondem 4 Tablet", "Ondansetron 4 mg", "10 Tabs", "Human", "Alkem", "H", "30049099", 5.0, 54.00, 25),
    ("HM-034", "Domstal 10 Tablet", "Domperidone 10 mg", "10 Tabs", "Human", "Torrent", "H", "30049099", 5.0, 31.50, 25),
    ("HM-035", "Cremaffin Plus Syrup", "Liquid Paraffin + Milk of Magnesia + Sodium Picosulfate", "225 ml", "Human", "Abbott", "OTC", "30049099", 5.0, 246.00, 15),
    ("HM-036", "Duphalac Oral Solution", "Lactulose 10 g/15 ml", "150 ml", "Human", "Abbott", "OTC", "30049099", 5.0, 198.00, 15),
    ("HM-037", "Econorm 250 Sachet", "Saccharomyces boulardii 250 mg", "1 Sachet", "Human", "Dr. Reddy's", "OTC", "30049099", 5.0, 55.00, 30),
    ("HM-038", "Enterogermina Respules", "Bacillus clausii 2 Billion Spores", "5 ml", "Human", "Sanofi", "OTC", "30049099", 5.0, 62.50, 30),
    ("HM-039", "Electral Powder", "WHO Oral Rehydration Salts (ORS)", "21.8 g", "Human", "FDC", "OTC", "30049099", 5.0, 22.50, 50),
    ("HM-040", "Allegra 120 Tablet", "Fexofenadine 120 mg", "10 Tabs", "Human", "Sanofi", "OTC", "30049099", 5.0, 218.80, 25),
    ("HM-041", "Okacet Tablet", "Cetirizine 10 mg", "10 Tabs", "Human", "Cipla", "OTC", "30049099", 5.0, 21.00, 40),
    ("HM-042", "Montair-LC Tablet", "Montelukast 10 mg + Levocetirizine 5 mg", "15 Tabs", "Human", "Cipla", "H", "30049099", 5.0, 315.00, 30),
    ("HM-043", "Atarax 25 Tablet", "Hydroxyzine 25 mg", "15 Tabs", "Human", "Dr. Reddy's", "H", "30049099", 5.0, 88.00, 20),
    ("HM-044", "Sinarest New Tablet", "Paracetamol + Phenylephrine + Chlorpheniramine", "15 Tabs", "Human", "Centaur", "OTC", "30049099", 5.0, 118.00, 30),
    ("HM-045", "Ascoril LS Syrup", "Levosalbutamol + Ambroxol + Guaifenesin", "100 ml", "Human", "Glenmark", "H", "30049099", 5.0, 128.00, 25),
    ("HM-046", "Benadryl Cough Formula", "Diphenhydramine + Ammonium Chloride + Sodium Citrate", "150 ml", "Human", "Johnson & Johnson", "OTC", "30049099", 5.0, 138.00, 25),
    ("HM-047", "Grilinctus Syrup", "Dextromethorphan + Chlorpheniramine + Guaifenesin", "100 ml", "Human", "Franco-Indian", "H", "30049099", 5.0, 126.00, 20),
    ("HM-048", "Asthalin Inhaler", "Salbutamol 100 mcg/puff", "200 MDI", "Human", "Cipla", "H", "30049099", 5.0, 162.00, 15),
    ("HM-049", "Foracort 200 Inhaler", "Formoterol 6 mcg + Budesonide 200 mcg", "120 MDI", "Human", "Cipla", "H", "30049099", 5.0, 432.00, 12),
    ("HM-050", "Budecort 0.5mg Respules", "Budesonide 0.5 mg/2 ml", "2 ml", "Human", "Cipla", "H", "30049099", 5.0, 26.50, 30),
    ("HM-051", "Telma 40 Tablet", "Telmisartan 40 mg", "15 Tabs", "Human", "Glenmark", "H", "30049099", 5.0, 232.00, 25),
    ("HM-052", "Telma-H Tablet", "Telmisartan 40 mg + Hydrochlorothiazide 12.5 mg", "15 Tabs", "Human", "Glenmark", "H", "30049099", 5.0, 268.00, 20),
    ("HM-053", "Stamlo 5 Tablet", "Amlodipine 5 mg", "15 Tabs", "Human", "Dr. Reddy's", "H", "30049099", 5.0, 136.00, 25),
    ("HM-054", "Metolar XR 50 Tablet", "Metoprolol Succinate 50 mg", "15 Tabs", "Human", "Cipla", "H", "30049099", 5.0, 118.00, 20),
    ("HM-055", "Concor 5 Tablet", "Bisoprolol 5 mg", "10 Tabs", "Human", "Merck", "H", "30049099", 5.0, 112.00, 20),
    ("HM-056", "Lasix 40 Tablet", "Furosemide 40 mg", "15 Tabs", "Human", "Sanofi", "H", "30049099", 5.0, 18.20, 25),
    ("HM-057", "Dytor 10 Tablet", "Torsemide 10 mg", "15 Tabs", "Human", "Cipla", "H", "30049099", 5.0, 96.00, 20),
    ("HM-058", "Ecosprin 75 Tablet", "Aspirin 75 mg", "14 Tabs", "Human", "USV Ltd", "OTC", "30049099", 5.0, 5.40, 40),
    ("HM-059", "Clopitab 75 Tablet", "Clopidogrel 75 mg", "15 Tabs", "Human", "Lupin", "H", "30049099", 5.0, 114.00, 20),
    ("HM-060", "Atorva 10 Tablet", "Atorvastatin 10 mg", "15 Tabs", "Human", "Zydus", "H", "30049099", 5.0, 96.50, 25),
    ("HM-061", "Rosuvas 10 Tablet", "Rosuvastatin 10 mg", "15 Tabs", "Human", "Sun Pharma", "H", "30049099", 5.0, 198.00, 20),
    ("HM-062", "Glycomet 500 SR Tablet", "Metformin 500 mg Sustained Release", "20 Tabs", "Human", "USV Ltd", "H", "30049099", 5.0, 46.00, 30),
    ("HM-063", "Glycomet-GP 1 Tablet", "Glimepiride 1 mg + Metformin 500 mg", "15 Tabs", "Human", "USV Ltd", "H", "30049099", 5.0, 142.00, 25),
    ("HM-064", "Janumet 50/500 Tablet", "Sitagliptin 50 mg + Metformin 500 mg", "15 Tabs", "Human", "MSD", "H", "30049099", 5.0, 368.00, 15),
    ("HM-065", "Jardiance 10 Tablet", "Empagliflozin 10 mg", "10 Tabs", "Human", "Boehringer Ingelheim", "H", "30049099", 5.0, 595.00, 12),
    ("HM-066", "Human Mixtard 30/70", "Biphasic Isophane Insulin 40 IU/ml", "10 ml Vial", "Human", "Novo Nordisk", "H", "30043110", 5.0, 176.00, 15),
    ("HM-067", "Lantus Solostar Pen", "Insulin Glargine 100 IU/ml", "3 ml Pen", "Human", "Sanofi", "H", "30043110", 5.0, 725.00, 10),
    ("HM-068", "Thyronorm 50 mcg", "Levothyroxine Sodium 50 mcg", "120 Tabs", "Human", "Abbott", "H", "30043919", 5.0, 184.00, 20),
    ("HM-069", "Eltroxin 100 mcg", "Levothyroxine Sodium 100 mcg", "120 Tabs", "Human", "GSK", "H", "30043919", 5.0, 216.00, 20),
    ("HM-070", "Wysolone 10 Tablet", "Prednisolone 10 mg", "15 Tabs", "Human", "Pfizer", "H", "30043200", 5.0, 34.50, 25),
    ("HM-071", "Defcort 6 Tablet", "Deflazacort 6 mg", "10 Tabs", "Human", "Macleods", "H", "30043200", 5.0, 132.00, 20),
    ("HM-072", "Neurobion Forte Tablet", "Vitamin B1 + B2 + B3 + B5 + B6 + B12", "30 Tabs", "Human", "Procter & Gamble", "OTC", "30045020", 5.0, 41.70, 35),
    ("HM-073", "Becosules Capsule", "B-Complex Forte with Vitamin C", "20 Caps", "Human", "Pfizer", "OTC", "30045020", 5.0, 54.80, 35),
    ("HM-074", "Shelcal 500 Tablet", "Elemental Calcium 500 mg + Vitamin D3 250 IU", "15 Tabs", "Human", "Torrent", "OTC", "30045090", 5.0, 131.00, 30),
    ("HM-075", "Uprise-D3 60K Capsule", "Cholecalciferol 60,000 IU", "8 Caps", "Human", "Alkem", "OTC", "30045090", 5.0, 268.00, 20),
    ("HM-076", "Limcee 500 Chewable", "Ascorbic Acid (Vitamin C) 500 mg", "15 Tabs", "Human", "Abbott", "OTC", "30045020", 5.0, 24.80, 35),
    ("HM-077", "Evion 400 Capsule", "Tocopheryl Acetate (Vitamin E) 400 mg", "10 Caps", "Human", "Procter & Gamble", "OTC", "30045020", 5.0, 38.90, 30),
    ("HM-078", "Zincovit Tablet", "Multivitamin + Multiminerals + Grape Seed Extract", "15 Tabs", "Human", "Apex", "OTC", "30045090", 5.0, 110.00, 30),
    ("HM-079", "Liv.52 DS Tablet", "Herbal Hepatoprotective Formulation", "60 Tabs", "Human", "Himalaya Wellness", "OTC", "30049011", 5.0, 195.00, 20),
    ("HM-080", "Orofer-XT Tablet", "Ferrous Ascorbate 100 mg + Folic Acid 1.5 mg", "10 Tabs", "Human", "Emcure", "OTC", "30049099", 5.0, 168.00, 25),
    ("HM-081", "Dexorange Syrup", "Ferric Ammonium Citrate + Cyanocobalamin + Folic Acid", "200 ml", "Human", "Franco-Indian", "OTC", "30049099", 5.0, 174.00, 20),
    ("HM-082", "Folvite 5 mg Tablet", "Folic Acid 5 mg", "45 Tabs", "Human", "Pfizer", "OTC", "30045020", 5.0, 72.00, 25),
    ("HM-083", "Vertin 16 Tablet", "Betahistine 16 mg", "15 Tabs", "Human", "Abbott", "H", "30049099", 5.0, 298.00, 20),
    ("HM-084", "Stugeron Tablet", "Cinnarizine 25 mg", "25 Tabs", "Human", "Janssen", "H", "30049099", 5.0, 168.00, 20),
    ("HM-085", "Nexito 10 Tablet", "Escitalopram 10 mg", "15 Tabs", "Human", "Sun Pharma", "H", "30049099", 5.0, 148.00, 15),
    ("HM-086", "Zapiz 0.5 Tablet", "Clonazepam 0.5 mg", "15 Tabs", "Human", "Intas", "H1", "30049099", 5.0, 56.00, 15),
    ("HM-087", "Levipil 500 Tablet", "Levetiracetam 500 mg", "10 Tabs", "Human", "Sun Pharma", "H", "30049099", 5.0, 142.00, 15),
    ("HM-088", "Gabapin NT 100 Tablet", "Gabapentin 100 mg + Nortriptyline 10 mg", "15 Tabs", "Human", "Intas", "H", "30049099", 5.0, 256.00, 15),
    ("HM-089", "T-Bact Ointment", "Mupirocin 2% w/w", "5 g", "Human", "GSK", "H", "30042019", 5.0, 124.00, 20),
    ("HM-090", "Soframycin Skin Cream", "Framycetin Sulphate 1% w/w", "30 g", "Human", "Sanofi", "OTC", "30042019", 5.0, 58.00, 25),
    ("HM-091", "Betadine 5% Ointment", "Povidone-Iodine 5% w/w", "20 g", "Human", "Win-Medicare", "OTC", "30049099", 5.0, 112.00, 25),
    ("HM-092", "Candid Cream", "Clotrimazole 1% w/w", "30 g", "Human", "Glenmark", "OTC", "30049099", 5.0, 114.00, 25),
    ("HM-093", "Lulifin Cream", "Luliconazole 1% w/w", "20 g", "Human", "Sun Pharma", "H", "30049099", 5.0, 225.00, 20),
    ("HM-094", "Volini Pain Relief Gel", "Diclofenac Diethylamine + Methyl Salicylate + Menthol", "30 g", "Human", "Sun Pharma", "OTC", "30049099", 5.0, 142.00, 25),
    ("HM-095", "Ciplox Eye/Ear Drops", "Ciprofloxacin 0.3% w/v", "10 ml", "Human", "Cipla", "H", "30042019", 5.0, 19.50, 30),
    ("HM-096", "Moxicip Eye Drops", "Moxifloxacin 0.5% w/v", "5 ml", "Human", "Cipla", "H", "30042019", 5.0, 148.00, 20),
    ("HM-097", "Refresh Tears Eye Drops", "Carboxymethylcellulose Sodium 0.5% w/v", "10 ml", "Human", "Allergan", "OTC", "30049099", 5.0, 158.00, 20),
    ("HM-098", "Otrivin Adult Nasal Spray", "Xylometazoline Hydrochloride 0.1% w/v", "10 ml", "Human", "Haleon", "OTC", "30049099", 5.0, 98.00, 25),
    ("HM-099", "Normal Saline (NS) 0.9%", "Sodium Chloride 0.9% w/v IV Infusion", "500 ml", "Human", "Otsuka", "OTC", "30049099", 5.0, 38.00, 30),
    ("HM-100", "Ringer Lactate (RL) IV", "Compound Sodium Lactate IV Infusion", "500 ml", "Human", "Otsuka", "OTC", "30049099", 5.0, 46.00, 30),
]

VETERINARY_ITEMS = [
    ("VT-001", "Hitek Injection", "Ivermectin 1% w/v (Cattle/Sheep/Swine)", "10 ml", "Veterinary", "Virbac Animal Health", "H", "30049099", 5.0, 98.00, 20),
    ("VT-002", "Neomec Bolus", "Ivermectin 100 mg (Livestock)", "1 Bolus", "Veterinary", "Intas Animal Health", "H", "30049099", 5.0, 38.00, 25),
    ("VT-003", "Albomar Oral Suspension", "Albendazole 2.5% w/v (Ruminants)", "60 ml", "Veterinary", "Virbac Animal Health", "OTC", "30049099", 5.0, 52.00, 20),
    ("VT-004", "Fentas Plus Bolus", "Fenbendazole 3000 mg + Ivermectin 100 mg", "1 Bolus", "Veterinary", "Intas Animal Health", "OTC", "30049099", 5.0, 84.00, 25),
    ("VT-005", "Nilzan Oral Suspension", "Levamisole 1.5% + Oxyclozanide 3%", "100 ml", "Veterinary", "Virbac Animal Health", "OTC", "30049099", 5.0, 92.00, 20),
    ("VT-006", "Drontal Plus Tasty", "Praziquantel + Pyrantel + Febantel (Canine)", "2 Tabs", "Veterinary", "Elanco Animal Health", "OTC", "30049099", 5.0, 255.00, 15),
    ("VT-007", "Kiwof Plus Tablet", "Praziquantel 50 mg + Pyrantel 144 mg + Febantel 150 mg", "4 Tabs", "Veterinary", "Sava Vet", "OTC", "30049099", 5.0, 340.00, 15),
    ("VT-008", "Kiwof Puppy Suspension", "Pyrantel Pamoate + Febantel (Puppies)", "15 ml", "Veterinary", "Sava Vet", "OTC", "30049099", 5.0, 135.00, 15),
    ("VT-009", "Bravecto Chewable 20-40kg", "Fluralaner 1000 mg (Canine Ectoparasiticide)", "1 Chew", "Veterinary", "MSD Animal Health", "H", "30049099", 5.0, 2450.00, 5),
    ("VT-010", "NexGard 10-25kg", "Afoxolaner 68 mg Chewable (Canine)", "1 Chew", "Veterinary", "Boehringer Ingelheim", "H", "30049099", 5.0, 890.00, 8),
    ("VT-011", "Frontline Plus Medium Dog", "Fipronil 9.8% + (S)-Methoprene 8.8% Spot-On", "1.34 ml", "Veterinary", "Boehringer Ingelheim", "OTC", "38089199", 5.0, 560.00, 10),
    ("VT-012", "Butox Vet Liquid", "Deltamethrin 1.25% w/v Ectoparasiticide", "50 ml", "Veterinary", "MSD Animal Health", "OTC", "38089199", 5.0, 118.00, 20),
    ("VT-013", "Taktic Liquid", "Amitraz 12.5% w/v Dip/Spray", "50 ml", "Veterinary", "MSD Animal Health", "OTC", "38089199", 5.0, 142.00, 15),
    ("VT-014", "Intacef 3g Injection", "Ceftriaxone 3000 mg Vet Vial", "1 Vial", "Veterinary", "Intas Animal Health", "H", "30042019", 5.0, 185.00, 15),
    ("VT-015", "Intacef Tazo 3375mg", "Ceftriaxone 3000 mg + Tazobactam 375 mg", "1 Vial", "Veterinary", "Intas Animal Health", "H", "30042019", 5.0, 265.00, 15),
    ("VT-016", "Moxel 3g Injection", "Amoxicillin 2000 mg + Cloxacillin 1000 mg", "1 Vial", "Veterinary", "Alembic Vet", "H", "30041030", 5.0, 148.00, 15),
    ("VT-017", "Enrocin 10% Injection", "Enrofloxacin 100 mg/ml (Livestock)", "30 ml", "Veterinary", "MSD Animal Health", "H", "30042019", 5.0, 136.00, 15),
    ("VT-018", "Bayrocin 50mg Tablet", "Enrofloxacin 50 mg (Canine/Feline)", "10 Tabs", "Veterinary", "Elanco Animal Health", "H", "30042019", 5.0, 145.00, 15),
    ("VT-019", "Terramycin LA Injection", "Oxytetracycline Long Acting 200 mg/ml", "30 ml", "Veterinary", "Zoetis India", "H", "30042019", 5.0, 178.00, 15),
    ("VT-020", "Dicrysticin-S Large Dose", "Procaine Penicillin + Streptomycin Sulphate", "1 Vial", "Veterinary", "Zydus Animal Health", "H", "30041030", 5.0, 68.00, 20),
    ("VT-021", "Gentamicin Vet Injection", "Gentamicin Sulphate 40 mg/ml", "30 ml", "Veterinary", "Intervet", "H", "30042019", 5.0, 72.00, 20),
    ("VT-022", "Berenil RTU Injection", "Diminazene Aceturate + Phenazone", "30 ml", "Veterinary", "MSD Animal Health", "H", "30049099", 5.0, 215.00, 15),
    ("VT-023", "Butalex Injection", "Buparvaquone 50 mg/ml (Theileriosis)", "20 ml", "Veterinary", "MSD Animal Health", "H", "30049099", 5.0, 490.00, 10),
    ("VT-024", "Melonex Injection", "Meloxicam 5 mg/ml (Cattle/Dogs)", "30 ml", "Veterinary", "Intas Animal Health", "H", "30049099", 5.0, 86.00, 20),
    ("VT-025", "Melonex Plus Bolus", "Meloxicam 100 mg + Paracetamol 1500 mg", "4 Bolus", "Veterinary", "Intas Animal Health", "H", "30049099", 5.0, 96.00, 25),
    ("VT-026", "Megludyne Injection", "Flunixin Meglumine 50 mg/ml", "30 ml", "Veterinary", "Virbac Animal Health", "H", "30049099", 5.0, 260.00, 15),
    ("VT-027", "Carodyl 75mg Tablet", "Carprofen 75 mg Chewable (Canine)", "10 Tabs", "Veterinary", "Sava Vet", "H", "30049099", 5.0, 290.00, 15),
    ("VT-028", "Avilin Vet Injection", "Pheniramine Maleate 22.75 mg/ml", "30 ml", "Veterinary", "MSD Animal Health", "H", "30049099", 5.0, 48.00, 20),
    ("VT-029", "Dexona Vet Injection", "Dexamethasone Sodium Phosphate 4 mg/ml", "30 ml", "Veterinary", "Zydus Animal Health", "H", "30043200", 5.0, 64.00, 20),
    ("VT-030", "Isoflud Injection", "Isoflupredone Acetate 2 mg/ml", "10 ml", "Veterinary", "Zydus Animal Health", "H", "30043200", 5.0, 168.00, 15),
    ("VT-031", "Tribivet Injection", "Vitamin B1 + B6 + B12 Vet", "30 ml", "Veterinary", "Intas Animal Health", "OTC", "30045020", 5.0, 94.00, 20),
    ("VT-032", "Belamyl Vet Injection", "Liver Extract + Vitamin B-Complex", "30 ml", "Veterinary", "Zydus Animal Health", "OTC", "30045020", 5.0, 78.00, 20),
    ("VT-033", "Tonophosphan Injection", "Toldimfos Sodium 20% w/v", "30 ml", "Veterinary", "MSD Animal Health", "OTC", "30049099", 5.0, 182.00, 15),
    ("VT-034", "Caldee-12 Injection", "Calcium Levulinate + Vitamin D3 + B12", "30 ml", "Veterinary", "Vetoquinol India", "OTC", "30045090", 5.0, 96.00, 20),
    ("VT-035", "Mifex IV Infusion", "Calcium Borogluconate + Magnesium + Phosphorus", "450 ml", "Veterinary", "Elanco Animal Health", "OTC", "30049099", 5.0, 195.00, 15),
    ("VT-036", "Ostovet Forte Liquid", "Chelated Calcium + Phosphorus + Vitamin D3 + B12", "1 Litre", "Veterinary", "Virbac Animal Health", "OTC", "23099090", 5.0, 235.00, 20),
    ("VT-037", "Vimeral Liquid", "Vitamin A, D3, E & B12 Supplement", "120 ml", "Veterinary", "Virbac Animal Health", "OTC", "23099090", 5.0, 164.00, 20),
    ("VT-038", "Agrimin Forte Powder", "Chelated Mineral Mixture (Dairy Cattle)", "1 kg", "Veterinary", "Virbac Animal Health", "OTC", "23099090", 5.0, 245.00, 20),
    ("VT-039", "Brotone Liver Tonic", "Hepatic Stimulant & Growth Promoter", "500 ml", "Veterinary", "Virbac Animal Health", "OTC", "23099090", 5.0, 188.00, 20),
    ("VT-040", "Liv.52 Protec Liquid", "Herbal Liver & Appetite Tonic (Livestock)", "1 Litre", "Veterinary", "Himalaya Animal Health", "OTC", "30049011", 5.0, 280.00, 20),
    ("VT-041", "Rumentas Bolus", "Probiotics + Prebiotics + Amino Acids (Rumen)", "10 Bolus", "Veterinary", "Intas Animal Health", "OTC", "23099090", 5.0, 145.00, 20),
    ("VT-042", "Bloatosil Suspension", "Simethicone 1% w/v Antifoaming Agent", "100 ml", "Veterinary", "Vetoquinol India", "OTC", "30049099", 5.0, 62.00, 20),
    ("VT-043", "Neblon Powder", "Herbal Antidiarrheal & Astringent Powder", "100 g", "Veterinary", "Natural Remedies", "OTC", "30049011", 5.0, 54.00, 25),
    ("VT-044", "Pendistrin-SH Tube", "Procaine Penicillin + Streptomycin + Hydrocortisone", "6 ml Tube", "Veterinary", "Zydus Animal Health", "H", "30041030", 5.0, 46.00, 25),
    ("VT-045", "Mammitel Intramammary", "Cefoperazone 250 mg Mastitis Suspension", "10 ml Syringe", "Veterinary", "Alivira Animal Health", "H", "30042019", 5.0, 95.00, 20),
    ("VT-046", "Wisprec Cream", "Herbal Antimastitis & Anti-inflammatory Cream", "50 g", "Veterinary", "Natural Remedies", "OTC", "30049011", 5.0, 76.00, 20),
    ("VT-047", "Himax Ointment", "Herbal Antiseptic & Fly-Repellent Wound Ointment", "50 g", "Veterinary", "Indian Herbs", "OTC", "30049011", 5.0, 68.00, 25),
    ("VT-048", "Topicure Spray", "Herbal Maggoticidal & Wound Healing Spray", "100 ml", "Veterinary", "Natural Remedies", "OTC", "30049011", 5.0, 148.00, 20),
    ("VT-049", "Lorexane Cream", "Gamma Benzene Hexachloride + Proflavine + Cetrimide", "50 g", "Veterinary", "Virbac Animal Health", "OTC", "30049099", 5.0, 64.00, 20),
    ("VT-050", "Replanta Powder", "Herbal Uterine Ecbolic & Cleansing Powder", "100 g", "Veterinary", "Indian Herbs", "OTC", "30049011", 5.0, 66.00, 20),
    ("VT-051", "Uterotone Liquid", "Herbal Uterine Tonic & Placenta Expeller", "450 ml", "Veterinary", "Cattle Remedies", "OTC", "30049011", 5.0, 168.00, 15),
    ("VT-052", "Receptal Injection", "Buserelin Acetate 0.004 mg/ml (GnRH)", "10 ml", "Veterinary", "MSD Animal Health", "H", "30043919", 5.0, 580.00, 10),
    ("VT-053", "Pragma Injection", "Cloprostenol Sodium 250 mcg/ml", "2 ml", "Veterinary", "Intas Animal Health", "H", "30049099", 5.0, 115.00, 15),
    ("VT-054", "Sharkoferrol Pet Syrup", "Iron + Calcium + Vitamins (Canine/Feline)", "200 ml", "Veterinary", "Alembic Vet", "OTC", "30045090", 5.0, 210.00, 15),
    ("VT-055", "Nutricoat Advance Syrup", "Omega-3 & Omega-6 Fatty Acids (Pet Coat)", "200 ml", "Veterinary", "Virbac Animal Health", "OTC", "23099090", 5.0, 340.00, 15),
    ("VT-056", "Petben Shampoo", "Benzoyl Peroxide 2.5% Medicated Pet Shampoo", "200 ml", "Veterinary", "Sava Vet", "OTC", "33051090", 18.0, 285.00, 15),
    ("VT-057", "Micodin Shampoo", "Miconazole 2% + Chlorhexidine 2% Vet Shampoo", "200 ml", "Veterinary", "Intas Animal Health", "OTC", "33051090", 18.0, 320.00, 15),
    ("VT-058", "Oticlear Ear Cleanser", "Salicylic Acid + Lactic Acid Canine Ear Wash", "100 ml", "Veterinary", "Sava Vet", "OTC", "30049099", 5.0, 240.00, 15),
    ("VT-059", "Canitone Joint Support", "Glucosamine + Chondroitin + MSM (Canine)", "30 Tabs", "Veterinary", "Venky's", "OTC", "23099090", 5.0, 465.00, 12),
    ("VT-060", "Nobivac DHPPi + RL", "Canine Core Combination Vaccine (Cold Chain)", "1 Dose", "Veterinary", "MSD Animal Health", "H", "30023000", 5.0, 550.00, 10),
]

COSMETIC_ITEMS = [
    ("CS-001", "Cetaphil Gentle Skin Cleanser", "Niacinamide + Panthenol + Glycerin Cleanser", "125 ml", "Cosmetic", "Galderma", "OTC", "34013090", 18.0, 399.00, 15),
    ("CS-002", "Cetaphil Moisturising Cream", "Sweet Almond Oil + Vitamin E + Glycerin", "80 g", "Cosmetic", "Galderma", "OTC", "33049910", 18.0, 565.00, 15),
    ("CS-003", "Cetaphil DAM Lotion", "Daily Advance Ultra Hydrating Lotion", "100 g", "Cosmetic", "Galderma", "OTC", "33049990", 18.0, 540.00, 15),
    ("CS-004", "Bioderma Sensibio H2O", "Micellar Water Makeup Remover & Cleanser", "100 ml", "Cosmetic", "NAOS Skin Care", "OTC", "33049990", 18.0, 499.00, 12),
    ("CS-005", "Bioderma Atoderm Creme", "Skin Protect Complex Barrier Moisturizer", "200 ml", "Cosmetic", "NAOS Skin Care", "OTC", "33049910", 18.0, 699.00, 12),
    ("CS-006", "CeraVe Moisturising Cream", "3 Essential Ceramides + Hyaluronic Acid", "50 g", "Cosmetic", "L'Oreal", "OTC", "33049910", 18.0, 480.00, 15),
    ("CS-007", "CeraVe Foaming Cleanser", "Ceramides + Niacinamide + Hyaluronic Acid", "88 ml", "Cosmetic", "L'Oreal", "OTC", "34013090", 18.0, 450.00, 15),
    ("CS-008", "Sebamed Cleansing Foam", "pH 5.5 Montaline C40 Acne Care Foam", "150 ml", "Cosmetic", "Sebapharma", "OTC", "34013090", 18.0, 620.00, 12),
    ("CS-009", "Sebamed Baby Lotion", "pH 5.5 Allantoin + Chamomile Emollient", "200 ml", "Cosmetic", "Sebapharma", "OTC", "33049990", 18.0, 540.00, 12),
    ("CS-010", "Episoft AC Moisturizer SPF 30", "Microencapsulated Sunscreen + Emollient", "75 g", "Cosmetic", "Glenmark", "OTC", "33049990", 18.0, 595.00, 15),
    ("CS-011", "UV Doux Silicone Gel SPF 50", "Broad Spectrum PA+++ Matte Sunscreen", "50 g", "Cosmetic", "Brinton", "OTC", "33049990", 18.0, 699.00, 15),
    ("CS-012", "Photostable Gold Matte Gel", "SPF 55 PA+++ Broad Spectrum Sunscreen", "50 g", "Cosmetic", "Sun Pharma", "OTC", "33049990", 18.0, 795.00, 12),
    ("CS-013", "La Shield Fisico Matte SPF 50", "100% Mineral Zinc Oxide Sunscreen", "50 g", "Cosmetic", "Glenmark", "OTC", "33049990", 18.0, 720.00, 12),
    ("CS-014", "Blynds Emulgel SPF 40+", "Non-Comedogenic Broad Spectrum Sunscreen", "50 g", "Cosmetic", "Intas", "OTC", "33049990", 18.0, 565.00, 15),
    ("CS-015", "Neutrogena Ultra Sheer SPF 50+", "Helioplex Dry-Touch Sunblock", "30 ml", "Cosmetic", "Johnson & Johnson", "OTC", "33049990", 18.0, 299.00, 15),
    ("CS-016", "Neutrogena Hydro Boost Gel", "Hyaluronic Acid Water Gel Moisturizer", "50 g", "Cosmetic", "Johnson & Johnson", "OTC", "33049910", 18.0, 1150.00, 10),
    ("CS-017", "Acne-UV Gel SPF 50", "Oil-Free Broad Spectrum PA+++ Gel", "50 g", "Cosmetic", "Ipca", "OTC", "33049990", 18.0, 785.00, 12),
    ("CS-018", "Ahaglow S Foaming Face Wash", "Glycolic Acid 1% + Salicylic Acid 2%", "100 ml", "Cosmetic", "Torrent", "OTC", "34013090", 18.0, 515.00, 15),
    ("CS-019", "Saslic DS Foaming Face Wash", "Salicylic Acid 2% w/v Acne Cleanser", "60 ml", "Cosmetic", "Cipla", "OTC", "34013090", 18.0, 465.00, 15),
    ("CS-020", "CleanseMe Gentle Cleanser", "Colloidal Oatmeal + Allantoin Cleanser", "125 ml", "Cosmetic", "Curatio", "OTC", "34013090", 18.0, 265.00, 15),
    ("CS-021", "Venusia Max Intensive Cream", "Shea, Mango, Cocoa & Aloe Butters", "150 g", "Cosmetic", "Dr. Reddy's", "OTC", "33049910", 18.0, 595.00, 15),
    ("CS-022", "Moisturex Soft Cream", "White Soft Paraffin + Light Liquid Paraffin", "100 g", "Cosmetic", "Croslands", "OTC", "33049910", 18.0, 290.00, 15),
    ("CS-023", "Elovera IMF Moisturizing Cream", "Aloe Vera + Vitamin E + Shea Butter", "100 g", "Cosmetic", "Glenmark", "OTC", "33049910", 18.0, 375.00, 15),
    ("CS-024", "Aveeno Daily Moisturizing Lotion", "Active Naturals Colloidal Oatmeal", "71 ml", "Cosmetic", "Johnson & Johnson", "OTC", "33049990", 18.0, 385.00, 15),
    ("CS-025", "Physiogel Hypoallergenic Lotion", "BioMimic Lipid Barrier Technology", "100 ml", "Cosmetic", "GSK", "OTC", "33049990", 18.0, 495.00, 12),
    ("CS-026", "Kojivit Ultra Gel", "Kojic Acid Dipalmitate + Arbutin + Niacinamide", "30 g", "Cosmetic", "Micro Labs", "OTC", "33049990", 18.0, 645.00, 12),
    ("CS-027", "Melaglow Rich Cream", "Kojic Acid + Licorice + Niacinamide", "20 g", "Cosmetic", "Abbott", "OTC", "33049910", 18.0, 495.00, 15),
    ("CS-028", "Glyco-6 Cream", "Glycolic Acid 6% w/w Exfoliating Cream", "30 g", "Cosmetic", "Micro Labs", "OTC", "33049910", 18.0, 225.00, 15),
    ("CS-029", "Minimalist 10% Niacinamide", "Niacinamide 10% + Zinc PCA 1% Serum", "30 ml", "Cosmetic", "Uprising Science", "OTC", "33049990", 18.0, 599.00, 15),
    ("CS-030", "Minimalist 2% Salicylic Acid", "Salicylic Acid 2% Exfoliating Serum", "30 ml", "Cosmetic", "Uprising Science", "OTC", "33049990", 18.0, 549.00, 15),
    ("CS-031", "Derma Co 1% Hyaluronic Sunscreen", "Hyaluronic Acid + Vitamin E SPF 50", "50 g", "Cosmetic", "Honasa Consumer", "OTC", "33049990", 18.0, 499.00, 15),
    ("CS-032", "Re'equil Oxybenzone Free SPF 50", "OM-Cinnamate & Titanium Dioxide Sunscreen", "50 g", "Cosmetic", "Re'equil", "OTC", "33049990", 18.0, 460.00, 15),
    ("CS-033", "Sebamed Lip Defense Stick", "SPF 30 Jojoba Oil & Vitamin E Lip Balm", "4.8 g", "Cosmetic", "Sebapharma", "OTC", "33041000", 18.0, 475.00, 15),
    ("CS-034", "Chaptex Lip Care", "SPF 15 Petrolatum & Beeswax Lip Balm", "10 g", "Cosmetic", "Curatio", "OTC", "33041000", 18.0, 185.00, 20),
    ("CS-035", "Cotaryl AF Foot Cream", "Urea 12% + Lactic Acid 6% + Glycine", "75 g", "Cosmetic", "Croslands", "OTC", "33049910", 18.0, 215.00, 15),
    ("CS-036", "Moisturex Cream (Urea/Lactic)", "Urea 10% + Lactic Acid 10% Keratolytic", "100 g", "Cosmetic", "Croslands", "OTC", "33049910", 18.0, 295.00, 15),
    ("CS-037", "Caladryl Skin Allergy Lotion", "Calamine 8% + Diphenhydramine 1%", "125 ml", "Cosmetic", "Piramal", "OTC", "30049099", 5.0, 118.00, 20),
    ("CS-038", "Lacto Calamine Oil Balance", "Kaolin Clay + Zinc Oxide + Glycerin", "120 ml", "Cosmetic", "Piramal", "OTC", "33049990", 18.0, 240.00, 20),
    ("CS-039", "Tedibar Bathing Bar", "pH 5.5 Syndet Soap-Free Cleansing Bar", "75 g", "Cosmetic", "Curatio", "OTC", "34011190", 18.0, 185.00, 20),
    ("CS-040", "Dove Cream Beauty Bathing Bar", "1/4 Moisturizing Cream Mild Cleanser", "100 g", "Cosmetic", "Hindustan Unilever", "OTC", "34011190", 18.0, 72.00, 25),
    ("CS-041", "Bio-Oil Skincare Oil", "PurCellin Oil + Vitamins A & E + Calendula", "60 ml", "Cosmetic", "Marico", "OTC", "33049990", 18.0, 495.00, 12),
    ("CS-042", "Palmer's Cocoa Butter Lotion", "Cocoa Butter + Vitamin E Stretch Mark Care", "250 ml", "Cosmetic", "E.T. Browne", "OTC", "33049990", 18.0, 625.00, 12),
    ("CS-043", "Medimix Ayurvedic Classic Soap", "18 Herbs Skin Care Bathing Bar", "125 g", "Cosmetic", "Cholayil", "OTC", "34011190", 18.0, 48.00, 30),
    ("CS-044", "Himalaya Purifying Neem Face Wash", "Neem & Turmeric Herbal Cleanser", "150 ml", "Cosmetic", "Himalaya Wellness", "OTC", "34013090", 18.0, 199.00, 20),
    ("CS-045", "Biotique Bio Papaya Scrub", "Papaya Fruit Revitalizing Tan-Removal Scrub", "75 g", "Cosmetic", "Biotique", "OTC", "33049990", 18.0, 145.00, 15),
    ("CS-046", "Scalpe Plus Anti-Dandruff Shampoo", "Ketoconazole 2% + Zinc Pyrithione 1%", "75 ml", "Cosmetic", "Glenmark", "OTC", "33051090", 18.0, 298.00, 15),
    ("CS-047", "Selsun Suspension Shampoo", "Selenium Sulfide 2.5% w/v Anti-Dandruff", "120 ml", "Cosmetic", "Abbott", "OTC", "33051090", 18.0, 395.00, 15),
    ("CS-048", "Sebamed Anti-Hairloss Shampoo", "NHE Formula + Caffeine + Ginkgo Biloba", "200 ml", "Cosmetic", "Sebapharma", "OTC", "33051090", 18.0, 650.00, 12),
    ("CS-049", "VB7 Hair Supplement Tablet", "Biotin 10 mg + Calcium Pantothenate + Zinc", "10 Tabs", "Cosmetic", "Intas", "OTC", "21069099", 18.0, 245.00, 15),
    ("CS-050", "Triclenz Hair Cleanser", "Mild Sulphate-Free Daily Conditioning Shampoo", "250 ml", "Cosmetic", "Curatio", "OTC", "33051090", 18.0, 595.00, 12),
]

SURGICAL_ITEMS = [
    ("SG-001", "Dispovan 2 ml Syringe", "Sterile Single-Use with 24G Needle", "1 Unit", "Surgical", "HMD Healthcare", "OTC", "90183100", 5.0, 7.50, 100),
    ("SG-002", "Dispovan 5 ml Syringe", "Sterile Single-Use with 24G Needle", "1 Unit", "Surgical", "HMD Healthcare", "OTC", "90183100", 5.0, 10.00, 100),
    ("SG-003", "Dispovan 10 ml Syringe", "Sterile Single-Use with 22G Needle", "1 Unit", "Surgical", "HMD Healthcare", "OTC", "90183100", 5.0, 15.50, 80),
    ("SG-004", "Dispovan Insulin Syringe", "1 ml (40 IU) with 31G Fixed Needle", "10 Units", "Surgical", "HMD Healthcare", "OTC", "90183100", 5.0, 135.00, 30),
    ("SG-005", "BD Microlance Hypodermic Needle", "23G x 1.25\" Sterile Disposable Needle", "100 Units", "Surgical", "BD Medical", "OTC", "90183210", 5.0, 320.00, 20),
    ("SG-006", "Vasofix Safety IV Cannula 20G", "Pink FEP Cannula with Injection Port", "1 Unit", "Surgical", "B. Braun", "OTC", "90183930", 5.0, 145.00, 30),
    ("SG-007", "Vasofix Safety IV Cannula 22G", "Blue FEP Cannula with Injection Port", "1 Unit", "Surgical", "B. Braun", "OTC", "90183930", 5.0, 145.00, 30),
    ("SG-008", "Romsons IV Infusion Set", "Vented Drip Chamber with 21G Vein Needle", "1 Unit", "Surgical", "Romsons Scientific", "OTC", "90183930", 5.0, 45.00, 50),
    ("SG-009", "Romsons Measured Volume Set", "110 ml Burette Pediatric IV Set", "1 Unit", "Surgical", "Romsons Scientific", "OTC", "90183930", 5.0, 165.00, 20),
    ("SG-010", "Romsons Scalp Vein Set 22G", "Sterile Winged Infusion Butterfly Set", "1 Unit", "Surgical", "Romsons Scientific", "OTC", "90183930", 5.0, 22.00, 40),
    ("SG-011", "Romsons Foley Balloon Catheter", "2-Way Silicone Coated Latex 16 Fr", "1 Unit", "Surgical", "Romsons Scientific", "OTC", "90183930", 5.0, 135.00, 20),
    ("SG-012", "Romsons Uro Bag (2000 ml)", "Graduated Urine Collection Bag with NRV", "1 Unit", "Surgical", "Romsons Scientific", "OTC", "90183930", 5.0, 110.00, 25),
    ("SG-013", "Romsons Ryles Nasogastric Tube", "Radiopaque PVC Feeding Tube 14 Fr", "1 Unit", "Surgical", "Romsons Scientific", "OTC", "90183930", 5.0, 65.00, 25),
    ("SG-014", "Romsons Suction Catheter", "Sterile Atraumatic Tip 12 Fr", "1 Unit", "Surgical", "Romsons Scientific", "OTC", "90183930", 5.0, 28.00, 30),
    ("SG-015", "Romsons Oxygen Mask Adult", "Medical Grade PVC Mask with 2m Tubing", "1 Unit", "Surgical", "Romsons Scientific", "OTC", "90192090", 5.0, 95.00, 20),
    ("SG-016", "Romsons Nebulizer Mask Kit", "Medication Chamber + Adult Mask + Tubing", "1 Kit", "Surgical", "Romsons Scientific", "OTC", "90192090", 5.0, 140.00, 20),
    ("SG-017", "Ethicon Vicryl 2-0 Suture", "Polyglactin 910 Absorbable 90cm NW2317", "1 Foil", "Surgical", "J&J Medical", "OTC", "30061010", 5.0, 485.00, 15),
    ("SG-018", "Ethicon Ethilon 3-0 Suture", "Monofilament Polyamide Non-Absorbable NW3328", "1 Foil", "Surgical", "J&J Medical", "OTC", "30061010", 5.0, 245.00, 15),
    ("SG-019", "Ethicon Mersilk 2-0 Suture", "Braided Black Silk Non-Absorbable NW5036", "1 Foil", "Surgical", "J&J Medical", "OTC", "30061010", 5.0, 195.00, 15),
    ("SG-020", "Ethicon Prolene 4-0 Suture", "Polypropylene Blue Monofilament NW843", "1 Foil", "Surgical", "J&J Medical", "OTC", "30061010", 5.0, 390.00, 15),
    ("SG-021", "Paramount Surgical Blade No. 11", "Sterile Carbon Steel Scalpel Blade", "100 Blades", "Surgical", "Paramount Surgimed", "OTC", "90189099", 5.0, 650.00, 10),
    ("SG-022", "Paramount Surgical Blade No. 22", "Sterile Carbon Steel Scalpel Blade", "100 Blades", "Surgical", "Paramount Surgimed", "OTC", "90189099", 5.0, 650.00, 10),
    ("SG-023", "Surgicare Latex Surgical Gloves", "Sterile Powder-Free Size 7.0", "1 Pair", "Surgical", "Kanam Latex", "OTC", "40151100", 5.0, 42.00, 40),
    ("SG-024", "Surgicare Latex Surgical Gloves 7.5", "Sterile Powder-Free Size 7.5", "1 Pair", "Surgical", "Kanam Latex", "OTC", "40151100", 5.0, 42.00, 40),
    ("SG-025", "Nitrile Examination Gloves", "Non-Sterile Powder-Free Medium (Blue)", "100 Gloves", "Surgical", "Kimberly-Clark", "OTC", "40151900", 18.0, 580.00, 15),
    ("SG-026", "3M Micropore Surgical Tape 1\"", "Hypoallergenic Paper Tape 2.5cm x 9.1m", "1 Roll", "Surgical", "3M India", "OTC", "30051090", 5.0, 95.00, 30),
    ("SG-027", "3M Micropore Surgical Tape 2\"", "Hypoallergenic Paper Tape 5.0cm x 9.1m", "1 Roll", "Surgical", "3M India", "OTC", "30051090", 5.0, 175.00, 25),
    ("SG-028", "3M Tegaderm Transparent Dressing", "Sterile Film Dressing 6cm x 7cm (1624W)", "1 Unit", "Surgical", "3M India", "OTC", "30051090", 5.0, 72.00, 30),
    ("SG-029", "3M Dynaplast Elastic Adhesive", "Elastic Adhesive Bandage 10cm x 4m", "1 Roll", "Surgical", "3M India", "OTC", "30051090", 5.0, 265.00, 20),
    ("SG-030", "Hansaplast Washproof Bandage", "Water-Resistant Antiseptic Adhesive Strips", "20 Strips", "Surgical", "Beiersdorf", "OTC", "30051010", 5.0, 55.00, 40),
    ("SG-031", "Bactigras Medicated Tulle", "Chlorhexidine Acetate 0.5% Paraffin Gauze 10x10cm", "1 Dressing", "Surgical", "Smith & Nephew", "OTC", "30059090", 5.0, 58.00, 30),
    ("SG-032", "Sterile Gauze Swabs 10x10cm", "12-Ply 100% Bleached Absorbent Cotton", "10 Swabs", "Surgical", "Datt Mediproducts", "OTC", "30059040", 5.0, 48.00, 40),
    ("SG-033", "Absorbent Cotton Wool IP", "Surgical Grade Sterile Cotton Roll", "500 g", "Surgical", "Jaycot Industries", "OTC", "30059010", 5.0, 240.00, 20),
    ("SG-034", "Rolled Cotton Bandage 10cm", "Bleached Woven Gauze Bandage 10cm x 4m", "12 Rolls", "Surgical", "Datt Mediproducts", "OTC", "30059040", 5.0, 192.00, 20),
    ("SG-035", "Gypsona Plaster of Paris Bandage", "Fast-Setting POP Bandage 15cm x 2.7m", "1 Roll", "Surgical", "BSN Medical", "OTC", "30059090", 5.0, 145.00, 20),
    ("SG-036", "Softroll Cast Padding", "Orthopedic Synthetic Under-Cast Padding 15cm", "1 Roll", "Surgical", "BSN Medical", "OTC", "30059090", 5.0, 75.00, 20),
    ("SG-037", "Flamingo Crepe Bandage 10cm", "Cotton Elastic Compression Bandage with Clips", "1 Roll", "Surgical", "Ascent Meditech", "OTC", "30059040", 5.0, 165.00, 25),
    ("SG-038", "Tynor Lumbo Sacral Belt", "Orthopedic Back Support (Large)", "1 Unit", "Surgical", "Tynor Orthotics", "OTC", "90211000", 5.0, 990.00, 10),
    ("SG-039", "Tynor Cervical Collar Soft", "Anatomical Foam Neck Support (Medium)", "1 Unit", "Surgical", "Tynor Orthotics", "OTC", "90211000", 5.0, 360.00, 12),
    ("SG-040", "Tynor Hinged Knee Cap", "Neoprene Open Patella Knee Support (Large)", "1 Unit", "Surgical", "Tynor Orthotics", "OTC", "90211000", 5.0, 795.00, 10),
    ("SG-041", "3-Ply Surgical Face Mask", "Melt-Blown BFE >98% Earloop Mask", "50 Masks", "Surgical", "Romsons Scientific", "OTC", "63079090", 5.0, 250.00, 25),
    ("SG-042", "3M 8210 N95 Particulate Respirator", "NIOSH-Approved Particulate Mask", "1 Unit", "Surgical", "3M India", "OTC", "63079090", 5.0, 95.00, 40),
    ("SG-043", "Disposable Bouffant Surgeon Cap", "Non-Woven Elasticated Head Cover", "100 Caps", "Surgical", "Romsons Scientific", "OTC", "63079090", 5.0, 280.00, 15),
    ("SG-044", "Sterile Disposable Surgical Gown", "SMS Non-Woven Reinforced XL Gown", "1 Unit", "Surgical", "Romsons Scientific", "OTC", "62101000", 5.0, 185.00, 20),
    ("SG-045", "BD Alcohol Swabs", "70% Isopropyl Alcohol Prep Pads", "100 Swabs", "Surgical", "BD Medical", "OTC", "30059090", 5.0, 160.00, 20),
    ("SG-046", "Betadine 10% Surgical Scrub", "Povidone-Iodine Microbicidal Solution", "500 ml", "Surgical", "Win-Medicare", "OTC", "30049099", 5.0, 425.00, 15),
    ("SG-047", "Sterillium Hand Disinfectant", "Propanol-Based Surgical Hand Rub", "500 ml", "Surgical", "Bode Chemie", "OTC", "38089400", 18.0, 540.00, 15),
    ("SG-048", "Accu-Chek Active Test Strips", "Blood Glucose Diagnostic Strips", "50 Strips", "Surgical", "Roche Diagnostics", "OTC", "38220090", 5.0, 1049.00, 15),
    ("SG-049", "Omron Digital Clinical Thermometer", "MC-246 Water-Resistant Fever Thermometer", "1 Unit", "Surgical", "Omron Healthcare", "OTC", "90251990", 5.0, 290.00, 15),
    ("SG-050", "Dr. Morepen Fingertip Pulse Oximeter", "SpO2 & Pulse Rate LED Monitor", "1 Unit", "Surgical", "Morepen Labs", "OTC", "90181990", 5.0, 1290.00, 10),
]

ALL_PDF_ITEMS = HUMAN_ITEMS + VETERINARY_ITEMS + COSMETIC_ITEMS + SURGICAL_ITEMS


def validate_catalog():
    assert len(HUMAN_ITEMS) == 100, len(HUMAN_ITEMS)
    assert len(VETERINARY_ITEMS) == 60, len(VETERINARY_ITEMS)
    assert len(COSMETIC_ITEMS) == 50, len(COSMETIC_ITEMS)
    assert len(SURGICAL_ITEMS) == 50, len(SURGICAL_ITEMS)
    assert len(ALL_PDF_ITEMS) == 260, len(ALL_PDF_ITEMS)

    seen_brands = set()
    for code, brand, comp, pack, cat, mfg, sched, hsn, gst, mrp, reorder in ALL_PDF_ITEMS:
        generic_full = f"{comp} ({pack})"
        assert brand not in seen_brands, f"Duplicate brand: {brand}"
        seen_brands.add(brand)
        assert len(brand) <= 120, f"Brand too long: {brand}"
        assert len(generic_full) <= 150, f"Generic too long: {generic_full}"
        assert gst in (5.0, 18.0), f"Invalid GST for {code}: {gst}"
        assert mrp > 0, f"Invalid MRP for {code}: {mrp}"


def run_replace():
    validate_catalog()
    random.seed(2026)
    today = date.today()
    conn = pymysql.connect(**DB_CONFIG)
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT supplier_id FROM suppliers ORDER BY supplier_id ASC;")
            supplier_ids = [r["supplier_id"] for r in cur.fetchall()]
            if not supplier_ids:
                raise RuntimeError("No suppliers found.")

            # Replace old medicines, batches, and sample invoices cleanly
            cur.execute("DELETE FROM invoice_items;")
            cur.execute("DELETE FROM invoices;")
            cur.execute("DELETE FROM medicine_batches;")
            cur.execute("DELETE FROM medicines;")
            cur.execute("ALTER TABLE invoice_items AUTO_INCREMENT = 1;")
            cur.execute("ALTER TABLE invoices AUTO_INCREMENT = 1;")
            cur.execute("ALTER TABLE medicine_batches AUTO_INCREMENT = 1;")
            cur.execute("ALTER TABLE medicines AUTO_INCREMENT = 1;")

            for idx, (code, brand, comp, pack, cat, mfg, sched, hsn, gst, mrp, reorder) in enumerate(ALL_PDF_ITEMS, start=1):
                generic_full = f"{comp} ({pack})"
                cur.execute(
                    """
                    INSERT INTO medicines (
                        brand_name, generic_name, manufacturer, category,
                        schedule_type, hsn_code, gst_rate, reorder_level
                    )
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s);
                    """,
                    (brand, generic_full, mfg, cat, sched, hsn, gst, reorder),
                )
                med_id = cur.lastrowid

                # Pick category-aligned supplier when 3 default suppliers exist
                if len(supplier_ids) >= 3:
                    sup_id = {
                        "Human": supplier_ids[0],
                        "Veterinary": supplier_ids[1],
                        "Cosmetic": supplier_ids[2],
                        "Surgical": supplier_ids[2 if idx % 2 == 0 else 0],
                    }[cat]
                else:
                    sup_id = supplier_ids[idx % len(supplier_ids)]

                batch_no = f"{code}-26A"
                mfg_d = today - timedelta(days=random.randint(30, 180))
                # Include 2 near-expiry batches and 2 low-stock batches so alerts tab shows real data
                if code in ("HM-030", "VT-021"):
                    exp_d = today + timedelta(days=random.randint(15, 40))
                else:
                    exp_d = today + timedelta(days=random.randint(90, 720))

                purchase = round(mrp * random.uniform(0.68, 0.78), 2)
                selling = round(mrp * random.uniform(0.90, 0.96), 2)
                if selling > mrp:
                    selling = mrp
                if purchase > selling:
                    purchase = round(selling * 0.75, 2)

                qty = random.randint(4, max(6, reorder - 2)) if code in ("HM-025", "VT-009") else random.randint(max(reorder + 10, 30), 140)

                cur.execute(
                    """
                    INSERT INTO medicine_batches (
                        medicine_id, supplier_id, batch_number, mfg_date,
                        expiry_date, purchase_rate, mrp, selling_rate, stock_qty
                    )
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s);
                    """,
                    (med_id, sup_id, batch_no, mfg_d, exp_d, purchase, mrp, selling, qty),
                )

            # Seed sample historical & today invoices across all 4 divisions for analytics/GSTR-1
            cur.execute("SELECT customer_id FROM customers ORDER BY customer_id ASC;")
            cust_ids = [r["customer_id"] for r in cur.fetchall()]
            cur.execute(
                """
                SELECT b.batch_id
                FROM medicine_batches b
                JOIN medicines m ON m.medicine_id = b.medicine_id
                WHERE b.expiry_date > DATE_ADD(CURDATE(), INTERVAL 60 DAY) AND b.stock_qty >= 20
                ORDER BY b.batch_id ASC;
                """
            )
            batch_ids = [r["batch_id"] for r in cur.fetchall()]
            modes = ["Cash", "UPI", "Card", "UPI", "Cash"]

            sample_offsets = [90, 62, 45, 28, 14, 7, 4, 2, 1, 0]
            for i, offset_days in enumerate(sample_offsets):
                if len(batch_ids) < 20 or not cust_ids:
                    break
                b1 = batch_ids[(i * 23) % len(batch_ids)]
                b2 = batch_ids[(i * 37 + 105) % len(batch_ids)]
                b3 = batch_ids[(i * 19 + 205) % len(batch_ids)]
                sample_items = json.dumps([
                    {"batch_id": b1, "qty": 2, "discount_pct": 0.0},
                    {"batch_id": b2, "qty": 1, "discount_pct": 5.0},
                    {"batch_id": b3, "qty": 1, "discount_pct": 0.0},
                ])
                cur.execute(
                    "CALL sp_generate_gst_invoice(%s, %s, %s, @out_id, @out_no);",
                    (cust_ids[i % len(cust_ids)], modes[i % len(modes)], sample_items),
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
        print("Replaced catalog with 260 PDF SKUs (100 Human, 60 Veterinary, 50 Cosmetic, 50 Surgical) and 260 batches.")
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


if __name__ == "__main__":
    run_replace()
