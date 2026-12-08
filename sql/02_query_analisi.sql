-- Query di analisi sulla cantina dimostrativa
-- Ogni query trasforma i TOTALI delle tabelle dei fatti in indicatori.
-- Il "1.0 *" davanti alle divisioni evita la divisione intera (es. 7 / 2 = 3).

-- 1) Indicatori chiave per vendemmia
--    Impronta, acqua ed energia sono rapporti: totale diviso per bottiglie o litri.
CREATE VIEW v_indicatori_annuali AS
SELECT
  p.anno,
  p.bottiglie,
  ROUND(1.0 * e.kg_co2e_tot / p.bottiglie, 2)              AS co2e_kg_bottiglia,
  ROUND(1.0 * c.acqua_litri / p.litri_vino, 1)             AS acqua_l_per_l_vino,
  ROUND(1.0 * c.kwh_totali / p.bottiglie, 2)               AS kwh_bottiglia,
  ROUND(1.0 * c.kwh_rinnovabili / c.kwh_totali, 2)         AS rinnovabile_pct,
  v.peso_vetro_g
FROM fact_produzione p
JOIN fact_consumi c   ON c.anno = p.anno
JOIN dim_vendemmia v  ON v.anno = p.anno
JOIN (
  SELECT anno, SUM(kg_co2e) AS kg_co2e_tot
  FROM fact_emissioni
  GROUP BY anno
) e ON e.anno = p.anno;

-- 2) Da dove viene l'impronta: kg CO2e per bottiglia, per voce e per anno
CREATE VIEW v_impronta_per_voce AS
SELECT
  f.anno,
  d.voce,
  d.area,
  ROUND(1.0 * f.kg_co2e / p.bottiglie, 2) AS co2e_kg_bottiglia
FROM fact_emissioni f
JOIN dim_voce_impronta d ON d.id_voce = f.id_voce
JOIN fact_produzione p   ON p.anno = f.anno;

-- 3) Rese per particella (quintali per ettaro)
CREATE VIEW v_rese_vigneti AS
SELECT
  f.anno,
  d.nome      AS particella,
  d.varieta,
  d.ettari,
  ROUND(1.0 * f.quintali_uva / d.ettari, 0) AS resa_q_ha,
  f.trattamenti
FROM fact_vigneto f
JOIN dim_particella d ON d.id_particella = f.id_particella;

-- 4) Variazione 2025 sul 2024, con una self-join della vista 1
SELECT
  a.anno,
  ROUND(a.co2e_kg_bottiglia / b.co2e_kg_bottiglia - 1, 3)  AS var_co2e,
  ROUND(a.acqua_l_per_l_vino / b.acqua_l_per_l_vino - 1, 3) AS var_acqua,
  ROUND(a.kwh_bottiglia / b.kwh_bottiglia - 1, 3)          AS var_kwh,
  ROUND(a.rinnovabile_pct - b.rinnovabile_pct, 2)          AS var_rinnovabili_pp
FROM v_indicatori_annuali a
JOIN v_indicatori_annuali b ON b.anno = a.anno - 1
WHERE a.anno = 2025;
