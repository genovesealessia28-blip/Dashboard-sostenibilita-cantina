"""Genera lo script SQL con schema e dati simulati della cantina dimostrativa."""
anni = {2021:(182000,1.42,4.8,0.61,0.18,560),2022:(190000,1.36,4.5,0.58,0.24,540),2023:(176000,1.31,4.3,0.55,0.35,520),2024:(195000,1.22,3.9,0.51,0.48,480),2025:(201000,1.12,3.6,0.47,0.61,450)}
voci=[(1,'Vetro e packaging','Packaging'),(2,'Vigneto (input e mezzi)','Campagna'),(3,'Energia di cantina','Cantina'),(4,'Trasporti e distribuzione','Logistica'),(5,'Tappi ed etichette','Packaging')]
altri={2:0.22,3:0.17,4:0.19,5:0.06}
part=[(1,'Biesina','Grillo',6.2),(2,'Fontanelle','Catarratto',8.5),(3,'Ciavolo',"Nero d''Avola",5.1),(4,'Spagnola','Inzolia',3.4),(5,'Sappusi','Syrah',2.8)]
rese={2024:[92,105,84,90,78],2025:[88,101,86,83,80]}
tratt={2024:[8,9,7,8,6],2025:[7,8,6,7,5]}
L=["""-- Cantina dimostrativa: schema e dati SIMULATI
-- Modello a stella: tabelle dimensione (dim_) e tabelle dei fatti (fact_).
-- Le tabelle dei fatti contengono solo TOTALI; i rapporti si calcolano nelle query e in DAX.
-- Testato con SQLite; sintassi compatibile con SQL Server, PostgreSQL e MySQL.

DROP TABLE IF EXISTS fact_vigneto;
DROP TABLE IF EXISTS fact_emissioni;
DROP TABLE IF EXISTS fact_consumi;
DROP TABLE IF EXISTS fact_produzione;
DROP TABLE IF EXISTS dim_voce_impronta;
DROP TABLE IF EXISTS dim_particella;
DROP TABLE IF EXISTS dim_vendemmia;

CREATE TABLE dim_vendemmia (
  anno            INTEGER PRIMARY KEY,
  peso_vetro_g    INTEGER NOT NULL      -- peso medio della bottiglia vuota
);

CREATE TABLE dim_particella (
  id_particella   INTEGER PRIMARY KEY,
  nome            VARCHAR(50) NOT NULL,
  varieta         VARCHAR(50) NOT NULL,
  ettari          DECIMAL(5,2) NOT NULL
);

CREATE TABLE dim_voce_impronta (
  id_voce         INTEGER PRIMARY KEY,
  voce            VARCHAR(50) NOT NULL,
  area            VARCHAR(30) NOT NULL
);

CREATE TABLE fact_produzione (
  anno            INTEGER PRIMARY KEY REFERENCES dim_vendemmia(anno),
  bottiglie       INTEGER NOT NULL,
  litri_vino      DECIMAL(12,2) NOT NULL
);

CREATE TABLE fact_consumi (
  anno            INTEGER PRIMARY KEY REFERENCES dim_vendemmia(anno),
  kwh_totali      DECIMAL(12,2) NOT NULL,
  kwh_rinnovabili DECIMAL(12,2) NOT NULL,
  acqua_litri     DECIMAL(12,2) NOT NULL
);

CREATE TABLE fact_emissioni (
  anno            INTEGER NOT NULL REFERENCES dim_vendemmia(anno),
  id_voce         INTEGER NOT NULL REFERENCES dim_voce_impronta(id_voce),
  kg_co2e         DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (anno, id_voce)
);

CREATE TABLE fact_vigneto (
  anno            INTEGER NOT NULL REFERENCES dim_vendemmia(anno),
  id_particella   INTEGER NOT NULL REFERENCES dim_particella(id_particella),
  quintali_uva    DECIMAL(10,2) NOT NULL,
  trattamenti     INTEGER NOT NULL,
  PRIMARY KEY (anno, id_particella)
);

-- ===== DATI SIMULATI =====
"""]
for a,v in anni.items(): L.append(f"INSERT INTO dim_vendemmia VALUES ({a}, {v[5]});")
for p in part: L.append(f"INSERT INTO dim_particella VALUES ({p[0]}, '{p[1]}', '{p[2]}', {p[3]});")
for v in voci: L.append(f"INSERT INTO dim_voce_impronta VALUES ({v[0]}, '{v[1]}', '{v[2]}');")
for a,v in anni.items(): L.append(f"INSERT INTO fact_produzione VALUES ({a}, {v[0]}, {v[0]*0.75:.2f});")
for a,v in anni.items():
    kwh=v[3]*v[0]; L.append(f"INSERT INTO fact_consumi VALUES ({a}, {kwh:.2f}, {kwh*v[4]:.2f}, {v[2]*v[0]*0.75:.2f});")
for a,v in anni.items():
    vetro=round(0.48*v[5]/450,3); resto=v[1]-vetro; s=sum(altri.values())
    per={1:vetro}; per.update({k:resto*x/s for k,x in altri.items()})
    for k in range(1,6): L.append(f"INSERT INTO fact_emissioni VALUES ({a}, {k}, {per[k]*v[0]:.2f});")
for a in (2024,2025):
    for i,p in enumerate(part): L.append(f"INSERT INTO fact_vigneto VALUES ({a}, {p[0]}, {rese[a][i]*p[3]:.2f}, {tratt[a][i]});")
import sys
open(sys.argv[1],'w').write("\n".join(L)+"\n")
