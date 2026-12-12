# rer_ritiro_sociale

**Ente/fonte:** Regione Emilia-Romagna, Settore Politiche sociali — "Il ritiro sociale in adolescenza. Le tendenze del fenomeno nella prima rilevazione dei Servizi e degli Enti di formazione professionale dell'Emilia-Romagna. Anno 2023" (collana Adolescenti in Emilia-Romagna, 2024)
**Di cosa si tratta**: prima rilevazione regionale delle situazioni di ritiro sociale di ragazzi note ai servizi territoriali (neuropsichiatria infantile, servizi sociali, centri adolescenza, centri per le famiglie, servizi educativi, spazi giovani) e, a parte, agli enti di formazione professionale. Casi "in superficie": conta chi è già arrivato a un servizio, non stima il fenomeno
**URL / API:** https://sociale.regione.emilia-romagna.it/novita/prodotti-editoriali/2024/il-ritiro-sociale-in-adolescenza (pdf scaricato a mano da Luisa: il dominio non è raggiungibile dalla rete di Claude)
**Come riscaricare:** scarico manuale del pdf; tabella trascritta a mano nel csv
**Data ultimo download:** 2026-12-11
**Data di ultima pubblicazione:** 2024-05 (creazione del pdf; il colophon dice "maggio 2023", refuso)
**Periodo coperto:** situazioni note al 15 giugno 2023 (questionari arrivati a luglio 2023)
**Unità territoriale:** 38 ambiti distrettuali dell'Emilia-Romagna (4 in provincia di Parma: Parma, Fidenza, Sud Est, Val Taro e Val Ceno) + totale regionale
**Licenza:** documento pubblico, licenza non dichiarata (citare la fonte)

**File:**

- `RER_ritirosociale2024.pdf` — il report (40 pagine circa)
- `rer_ritiro_distretti_2023.csv` — TRASCRIZIONE A MANO (2026-12-11) della Tabella 1 (pp. 10-11): una riga per ambito distrettuale, SENZA la riga "Totale" del report (i totali stampati, 762 segnalazioni e 373.893 residenti, sono parametri di controllo in `moduli/giovani_hikiko/01_dati.R`); nomi degli ambiti come stampati (compresi "MODENA- Castelfranco Emilia" senza spazio e apostrofi tipografici); colonna `fonte` = tabella e pagina

**Note (come leggere i dati):**

- Segnalazioni dei servizi, non un campione: il report dice esplicitamente che i dati non si fondano su campionamenti scientifici né sono confrontati con un gruppo di controllo (p. 9). Dopo la raccolta i referenti distrettuali hanno incrociato le segnalazioni delle diverse fonti per togliere i doppioni (p. 9)
- Nessuna definizione formale: i servizi hanno segnalato in base agli indicatori delle Linee di indirizzo regionali sul ritiro sociale (evitamento delle attività tra coetanei, assenze "strategiche", pochi contatti sociali); spesso senza diagnosi
- Età 10-25 anni, ma il 97% ha 11-19 anni: per questo il tasso usa come denominatore i residenti 11-19 anni al 1/1/2023
- Le differenze tra distretti dipendono anche da quanto e quali servizi hanno partecipato e da come hanno interpretato il ritiro (pp. 11-12): non leggerle come differenze nella diffusione del fenomeno
- Gli enti di formazione professionale hanno segnalato altri 74 casi (72 sedi), non ripartiti per distretto e non sommati ai 762

**Insidie (rotture di serie ed errori):**

- Riga di Castelnuovo ne' Monti vuota nel report (nel csv NA)
- Tassi stampati con un decimale; il report non stampa totali provinciali: si calcolano in `moduli/giovani_hikiko/02_output.R`

**Storico aggiornamenti:**

- 2026-12-11 prima acquisizione (edizione 2024, dati 2023)
