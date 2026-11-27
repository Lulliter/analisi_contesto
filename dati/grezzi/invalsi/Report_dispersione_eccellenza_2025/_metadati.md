# dati/grezzi/invalsi/Report_dispersione_eccellenza_2025/*

**Ente/fonte:** Invalsi — Servizio statistico, open data: "Eccellenza accademica e dispersione scolastica implicita: valori percentuali" 
                Risposta del 13/11/2026 a email di domande da `Pierangelo Grosso | Area 2 - Servizio Statistico| INVALSI | Via Ippolito Nievo, 35 | 00153 Roma`
**Di cosa si tratta**: tavola analitica relativa alle indagini di popolazione svolte dall’INVALSI con diversi dettagli territoriali (Italia, Area Geografica, Regione, Provincia, Aree interne, SLL (sistemi locali del lavoro) e Comuni). Inoltre, vengono messe a disposizione le sottocategorie per svolgere analisi mirate per variabili quali genere, origine, tipologia di istituto e per annualità. 
**URL / API:** https://serviziostatistico.invalsi.it/invalsi_ss_data/eccellenza-accademica-e-dispersione-scolastica-implicita-valori-percentuali/
**Come riscaricare:** a mano 
**Data ultimo download:** 2026-11-27
**Data di ultima pubblicazione:** 2025-12-03
**Periodo coperto:** 2017/18 - 2024/25
**Unità territoriale:** Italia, regione, provincia, comune (istituto principale e plesso), sistemi locali del lavoro (SLL), aree interne SNAI 2014 e 2021
**Licenza:** <es. CC BY 4.0 (ISTAT)>

**File:**

- `Report_generale_unito_dispersione_e_eccellenti_agg_2025.csv` — + 2 file con note 

**Note (come leggere i dati):**

- Le percentuali si riferiscono solo a chi ha dati validi in tutte e quattro le prove.
- Dispersione implicita, grado 8: livelli 1 o 2 in italiano e matematica e sotto A2 in inglese. Grado 13: livelli 1 o 2 e sotto B1 in inglese.
- Eccellenza, grado 8: almeno livello 4 in italiano e matematica e A2 in inglese. Grado 13: almeno livello 4 e B2 in inglese.
- Variabilità: percentuale media di variabilità all'interno del singolo strato.
- Codice 999 = dato mancante (gestito in `01_dati.R`).
- Percentuali in scala 0-100. Non sono fornite le informazioni per aggregati con meno del 50% di casi validi (dice la fonte).

**Insidie (rotture di serie ed errori):**

- Grado 8 dal 2017-18; grado 13 dal 2018-19; nessun dato per 2019-20 (prove non svolte).
- Dal 2020-21 sono eliminati gli aggregati con una sola scuola (privacy). Fino al 2018-19 sono inclusi solo gli istituti che hanno autorizzato la pubblicazione dei dati nel RAV. Rottura di serie per i confronti nel tempo.
- Dei 44 comuni della provincia di Parma (dal file di riferimento) ne compaiono solo 10. Dei 34 assenti, 27 hanno una sola scuola secondaria, 3 ne hanno due e 4 nessuna (dal registro MIM, classificazione per nome del grado). Il modulo usa solo livello provinciale e regionale.
- 999 = dato mancante: 93 righe hanno tutti e quattro gli indicatori a 999.
- Nel file ci sono 93 righe con copertura sotto il 50% (minimo 9,6%), mentre la fonte dichiara di non fornire quegli aggregati: da chiedere a INVALSI.
- La colonna `aggregazione` mescola totale, genere, cittadinanza, indirizzo e combinazioni: non sommare i sottogruppi.
- Provincia ASCOLI PICENO compare con due id (44 e 109) e valori diversi in quattro chiavi duplicate. Fuori dal perimetro del modulo, da chiedere alla fonte.

**Storico aggiornamenti:** 

- 2026-11-27 prima acquisizione (2024/25)
