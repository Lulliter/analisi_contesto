# iefp_cpia_ER_PR

**Ente/fonte:** CPIA di Parma (bilancio di sostenibilità, sito); Regione Emilia-Romagna — Formazione e lavoro (atti IeFP 2026/27); INAPP — XXIII Rapporto di monitoraggio IeFP e Duale (2026)
**Di cosa si tratta**: materiali sulla "seconda chance" formativa (istruzione degli adulti e istruzione e formazione professionale) per il modulo `formaz_e_rientro`. Documenti, non dataset: i numeri utili sono pochi e trascritti a mano in `cpia_parma_iscritti.csv`
**URL / API:** CPIA Parma https://www.cpiaparma.edu.it/ ; IeFP Regione https://formazionelavoro.regione.emilia-romagna.it/iefp ; INAPP https://www.inapp.gov.it/
**Come riscaricare:** scarico manuale dai siti (pdf/docx); il csv si aggiorna a mano aggiungendo una riga per anno
**Data ultimo download:** 2026-09-23
**Data di ultima pubblicazione:** CPIA bilancio 2025; IeFP atti gennaio 2026 (a.s. 2026/27); INAPP 2026 (dati a.f. 2023/24)
**Periodo coperto:** CPIA a.s. 2024/25 (un anno; FAMI 2022-25); IeFP offerta 2026/27; INAPP 2023/24
**Unità territoriale:** CPIA provincia di Parma; IeFP Regione (offerta per provincia, iscritti solo regionali)
**Licenza:** documenti pubblici, licenza non dichiarata (citare la fonte)

**File:**

- `cpia_parma_iscritti.csv` — TRASCRIZIONE A MANO: iscritti e gruppi di livello del CPIA di Parma per anno, con fonte e nota (2026-09-23: solo 2024/25, 3.058 alunni e 162 gruppi, anno dedotto)
- `CPIA_PR/susbilanc_CPIA-Parma.pdf` — bilancio di sostenibilità del CPIA: 3.058 alunni, 162 gruppi, genere per tipo di percorso (p. 39), 5 gruppi in carcere; l'anno di riferimento non è dichiarato
- `CPIA_PR/SITO_CPIA_PARMA.docx` — testo del sito: contesto, 3 sedi associate + 28 punti di erogazione, tipi di percorso, "oltre 3.000 iscritti nel 2024/25", liste d'attesa
- `CPIA_PR/tabellacorsiFAMI22-25.xlsx-Foglio1(1).pdf` — corsi di italiano su fondi FAMI 2022-25: 44 corsi, 744 iscritti, 463 frequentanti, 271 certificazioni, per livello e sede (parte dell'offerta, non il totale)
- `IeFP_Regione/*.pdf` — delibere, nota congiunta Regione-USR e allegati 1-5 per l'a.s. 2026/27: offerta (istituti professionali e enti accreditati per provincia, hub propedeutici, qualifiche). A Parma: 2 istituti professionali con IeFP, 7 enti accreditati, 1 hub. NIENTE iscritti
- `IeFP_Regione/MIM_factsheet_IeFP_2023_24.pdf` — fact sheet dell'Ufficio scolastico regionale sull'IeFP negli istituti professionali, per provincia (a.s. 2023/24: classi e iscritti per anno di corso; qualificati 2022/23). Solo istituti professionali, niente enti di formazione
- `IeFP_Regione/MIM_factsheet_IeFP_2024_25.pdf` — stesso fact sheet USR, a.s. 2024/25 (rev. 10/04/2025): Parma 4 istituti accreditati, 27 alunni in 1 classe terza IeFP, nessun 4° anno; qualificati 2023/24 = 293; diplomati di 4° anno solo a Modena e Rimini. Scaricato da https://www.istruzioneer.gov.it/dati/fact-sheet/
- `IeFP_Regione_Ballabeni/dati_X_Cariparma - def.xlsx` — DATI SU RICHIESTA, originale come arrivato (email di Silvia Ballabeni, RER, 23/11/2026; richiesta n. 2): iscritti alle classi conclusive, di cui stranieri, qualificati IeFP in provincia di Parma per percorso (qualifica/diploma); foglio "enti" (2022/23-2026/27), foglio "scuole" (istituti professionali in sussidiarietà, 2022/23-2025/26). Non modificare
- `IeFP_Regione_Ballabeni/dati_X_Cariparma - def_v2.xlsx` — copia corretta a mano da Luisa (anno ripetuto su ogni riga, intestazioni "classi conclusive", n. istituti per il diploma 2025/26, riga 2026/27 "?"), numeri identici all'originale, più foglio "Q&A" con le risposte della Regione (novembre 2026). È il file letto da `moduli/formaz_e_rientro/00_prep_iefp_regione.R`
- `IeFP_Regione_Ballabeni/Per Sito Parma.docx` — testo descrittivo sulla IeFP in Emilia-Romagna, inviato dalla Regione insieme ai dati; nessun numero per Parma
- `IeFP_Regione/Bevilacqua_slide_Sist_IeFP_RER_ott2026.pdf` — slide sul sistema IeFP regionale presentate a Parma (Ufficio scolastico di Parma, 2026): offerta 2025/26 e 7 enti accreditati, nessun numero di allievi
- `Inapp_Rapporto_IeFP/*.pdf` — rapporto completo e schede di sintesi: allievi, qualificati, diplomati per REGIONE (ER 2023/24: 15.817 allievi, metà enti di formazione e metà istituti professionali)

**Note/insidie:** il CPIA non compare nei file studenti open data del MIM (0 alunni per tutte le 130 sedi CPIA d'Italia, verificato 2026-09-23): la sede è in anagrafe ma gli iscritti no. Gli allievi IeFP negli istituti professionali sono già dentro gli iscritti MIM di quegli istituti e non si distinguono. Gli iscritti IeFP per provincia esistono nel sistema informativo regionale (SIFER) ma non sono in questi file: da richiedere alla Regione. Dati della Regione: gli iscritti sono quelli delle classi conclusive (3°/4° anno), non di tutto il percorso; nelle scuole comprendono anche gli studenti dei quinquenni con PFI, già contati negli iscritti MIM.

**Storico aggiornamenti:**

- 2026-09-23 prima acquisizione (Luisa: documenti; Claude: csv e metadati)
- 2026-10-15 aggiunti fact sheet USR IeFP 2023/24 e slide sul sistema IeFP a Parma (in attesa degli iscritti per provincia dalla Regione, richiesta n. 2)
- 2026-11-26 arrivati i dati della Regione (`IeFP_Regione_Ballabeni/`); aggiunto fact sheet USR 2024/25 (Claude)
- 2026-11-30 risposte della Regione nel foglio Q&A di `def_v2.xlsx`; lo script legge `def_v2` (Claude)
