# Dashboard di sostenibilità per una cantina

Prototipo di analisi dei dati di sostenibilità per un'azienda vitivinicola, realizzato con **SQL** e **Power BI**.

> **Nota:** tutti i dati sono **simulati** e riguardano una cantina dimostrativa inventata. Il progetto serve a mostrare il metodo, non descrive un'azienda reale.

![Report Power BI](report_powerbi.png)

## L'idea

Le cantine registrano già nel gestionale molti dati utili per misurare la sostenibilità: bottiglie prodotte, consumi di energia e acqua, materiali di imballaggio, rese dei vigneti. Questo prototipo mostra come trasformarli in pochi indicatori chiari, da seguire nel tempo e da usare anche nella rendicontazione di sostenibilità o nell'etichetta ambientale digitale.

Gli indicatori calcolati sono:

- **Impronta di carbonio per bottiglia** (kg CO₂e)
- **Acqua per litro di vino** (litri)
- **Energia per bottiglia** (kWh)
- **Quota di energia rinnovabile** (%)
- **Resa per ettaro** di ogni particella di vigneto (quintali)
- **Variazione rispetto alla vendemmia precedente** di ciascun indicatore

## Il modello dei dati

Il database segue un **modello a stella**:

- tre tabelle **dimensione**: `dim_vendemmia` (l'anno), `dim_particella` (i vigneti) e `dim_voce_impronta` (le voci dell'impronta: vetro, vigneto, energia, trasporti, tappi ed etichette);
- quattro tabelle dei **fatti**: `fact_produzione`, `fact_consumi`, `fact_emissioni` e `fact_vigneto`.

Le tabelle dei fatti contengono solo **totali**, mai rapporti: kg di CO₂e totali, bottiglie totali, kWh totali. Gli indicatori "per bottiglia" o "per litro" si calcolano dopo, dividendo un totale per un altro totale. Così il risultato resta corretto a qualunque livello di aggregazione: la media di più rapporti, invece, darebbe un valore sbagliato quando le quantità prodotte cambiano da un anno all'altro.

## Contenuto della repository

| Percorso | Contenuto |
| --- | --- |
| `sql/01_schema_e_dati.sql` | Creazione delle tabelle e inserimento dei dati simulati |
| `sql/02_query_analisi.sql` | Viste con gli indicatori per vendemmia, la ripartizione dell'impronta, le rese dei vigneti e la variazione 2025 sul 2024 |
| `powerbi/modello.tmdl` | Relazioni e misure DAX del modello semantico di Power BI, in formato TMDL |
| `data/*.csv` | Le stesse tabelle in formato CSV, pronte da caricare in Power BI o in Excel |
| `scripts/genera_dati.py` | Script Python che genera i dati simulati |
| `report_powerbi.png` | Screenshot del report Power BI |

## Power BI

Il modello semantico collega le tabelle con sei relazioni (dalle dimensioni ai fatti) e contiene undici misure DAX, organizzate in tre cartelle: basi, indicatori e variazioni. Un esempio:

```dax
CO2e per bottiglia = DIVIDE([CO2e totale kg], [Bottiglie totali])

Var CO2e vs anno prec =
VAR AnnoCorrente = MAX(dim_vendemmia1[anno])
VAR Attuale = CALCULATE([CO2e per bottiglia], dim_vendemmia1[anno] = AnnoCorrente)
VAR Precedente = CALCULATE([CO2e per bottiglia], dim_vendemmia1[anno] = AnnoCorrente - 1)
RETURN DIVIDE(Attuale - Precedente, Precedente)
```

Nel report originale i dati sono stati importati da un file Excel, per questo nei nomi delle tabelle di Power BI compare un numero finale (`dim_vendemmia1`, `fact_produzione4`…).

Il report contiene un filtro per vendemmia, le schede con i quattro indicatori principali, l'andamento dell'impronta dal 2021 al 2025, la ripartizione dell'impronta per voce e la tabella dei vigneti. Il filtro dell'anno è impostato in modo da non agire sul grafico dell'andamento, che mostra sempre tutte le vendemmie.

## Risultati (dati simulati)

Nella vendemmia 2025 la cantina dimostrativa registra 1,12 kg CO₂e per bottiglia (−8,2% sul 2024), 3,6 litri d'acqua per litro di vino, 0,47 kWh per bottiglia e il 61% di energia da fonti rinnovabili. Il vetro è la voce che pesa di più sull'impronta.

## Come riprodurlo

1. Esegui `sql/01_schema_e_dati.sql` e poi `sql/02_query_analisi.sql` in un database SQL, per esempio SQLite.
2. In Power BI carica i file della cartella `data`, crea le relazioni e le misure descritte in `powerbi/modello.tmdl` (nel servizio Power BI: modello semantico → Vista TMDL).

## Autrice

Alessia Genovese – MSc Economics and Data Analysis, Università di Verona
