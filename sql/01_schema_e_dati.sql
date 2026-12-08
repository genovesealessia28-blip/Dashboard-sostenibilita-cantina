-- Cantina dimostrativa: schema e dati SIMULATI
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

INSERT INTO dim_vendemmia VALUES (2021, 560);
INSERT INTO dim_vendemmia VALUES (2022, 540);
INSERT INTO dim_vendemmia VALUES (2023, 520);
INSERT INTO dim_vendemmia VALUES (2024, 480);
INSERT INTO dim_vendemmia VALUES (2025, 450);
INSERT INTO dim_particella VALUES (1, 'Biesina', 'Grillo', 6.2);
INSERT INTO dim_particella VALUES (2, 'Fontanelle', 'Catarratto', 8.5);
INSERT INTO dim_particella VALUES (3, 'Ciavolo', 'Nero d''Avola', 5.1);
INSERT INTO dim_particella VALUES (4, 'Spagnola', 'Inzolia', 3.4);
INSERT INTO dim_particella VALUES (5, 'Sappusi', 'Syrah', 2.8);
INSERT INTO dim_voce_impronta VALUES (1, 'Vetro e packaging', 'Packaging');
INSERT INTO dim_voce_impronta VALUES (2, 'Vigneto (input e mezzi)', 'Campagna');
INSERT INTO dim_voce_impronta VALUES (3, 'Energia di cantina', 'Cantina');
INSERT INTO dim_voce_impronta VALUES (4, 'Trasporti e distribuzione', 'Logistica');
INSERT INTO dim_voce_impronta VALUES (5, 'Tappi ed etichette', 'Packaging');
INSERT INTO fact_produzione VALUES (2021, 182000, 136500.00);
INSERT INTO fact_produzione VALUES (2022, 190000, 142500.00);
INSERT INTO fact_produzione VALUES (2023, 176000, 132000.00);
INSERT INTO fact_produzione VALUES (2024, 195000, 146250.00);
INSERT INTO fact_produzione VALUES (2025, 201000, 150750.00);
INSERT INTO fact_consumi VALUES (2021, 111020.00, 19983.60, 655200.00);
INSERT INTO fact_consumi VALUES (2022, 110200.00, 26448.00, 641250.00);
INSERT INTO fact_consumi VALUES (2023, 96800.00, 33880.00, 567600.00);
INSERT INTO fact_consumi VALUES (2024, 99450.00, 47736.00, 570375.00);
INSERT INTO fact_consumi VALUES (2025, 94470.00, 57626.70, 542700.00);
INSERT INTO fact_emissioni VALUES (2021, 1, 108654.00);
INSERT INTO fact_emissioni VALUES (2021, 2, 51488.94);
INSERT INTO fact_emissioni VALUES (2021, 3, 39786.91);
INSERT INTO fact_emissioni VALUES (2021, 4, 44467.72);
INSERT INTO fact_emissioni VALUES (2021, 5, 14042.44);
INSERT INTO fact_emissioni VALUES (2022, 1, 109440.00);
INSERT INTO fact_emissioni VALUES (2022, 2, 51205.00);
INSERT INTO fact_emissioni VALUES (2022, 3, 39567.50);
INSERT INTO fact_emissioni VALUES (2022, 4, 44222.50);
INSERT INTO fact_emissioni VALUES (2022, 5, 13965.00);
INSERT INTO fact_emissioni VALUES (2023, 1, 97680.00);
INSERT INTO fact_emissioni VALUES (2023, 2, 45677.50);
INSERT INTO fact_emissioni VALUES (2023, 3, 35296.25);
INSERT INTO fact_emissioni VALUES (2023, 4, 39448.75);
INSERT INTO fact_emissioni VALUES (2023, 5, 12457.50);
INSERT INTO fact_emissioni VALUES (2024, 1, 99840.00);
INSERT INTO fact_emissioni VALUES (2024, 2, 47458.12);
INSERT INTO fact_emissioni VALUES (2024, 3, 36672.19);
INSERT INTO fact_emissioni VALUES (2024, 4, 40986.56);
INSERT INTO fact_emissioni VALUES (2024, 5, 12943.12);
INSERT INTO fact_emissioni VALUES (2025, 1, 96480.00);
INSERT INTO fact_emissioni VALUES (2025, 2, 44220.00);
INSERT INTO fact_emissioni VALUES (2025, 3, 34170.00);
INSERT INTO fact_emissioni VALUES (2025, 4, 38190.00);
INSERT INTO fact_emissioni VALUES (2025, 5, 12060.00);
INSERT INTO fact_vigneto VALUES (2024, 1, 570.40, 8);
INSERT INTO fact_vigneto VALUES (2024, 2, 892.50, 9);
INSERT INTO fact_vigneto VALUES (2024, 3, 428.40, 7);
INSERT INTO fact_vigneto VALUES (2024, 4, 306.00, 8);
INSERT INTO fact_vigneto VALUES (2024, 5, 218.40, 6);
INSERT INTO fact_vigneto VALUES (2025, 1, 545.60, 7);
INSERT INTO fact_vigneto VALUES (2025, 2, 858.50, 8);
INSERT INTO fact_vigneto VALUES (2025, 3, 438.60, 6);
INSERT INTO fact_vigneto VALUES (2025, 4, 282.20, 7);
INSERT INTO fact_vigneto VALUES (2025, 5, 224.00, 5);
