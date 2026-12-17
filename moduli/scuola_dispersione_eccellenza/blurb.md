# Dispersione scolastica implicita ed eccellenza (scuole secondarie, Parma e Emilia-Romagna)

**Fonte:** INVALSI, Servizio statistico, "Eccellenza accademica e dispersione scolastica implicita: valori percentuali" (https://serviziostatistico.invalsi.it/invalsi_ss_data/eccellenza-accademica-e-dispersione-scolastica-implicita-valori-percentuali/)  
**Anno dati:** a.s. 2017-18 / 2024-25 (senza 2019-20)  
**Ultimo aggiornamento:** 2026-11-27  
**Output principali:** `plot_disp_trend_sec1_pr_er`, `plot_disp_trend_sec2_pr_er` (trend PR/ER/IT nei due gradi, dal 2020/21), `plot_disp_prov_sec1_er`, `plot_disp_prov_sec2_er` (province ER, ultimo anno), `plot_disp_origine_pr_er` (III media per origine: dispersione ed eccellenze), tabelle `disp_genere_tab_ft` / `disp_indirizzo_tab_ft` (+ tabella dati `invalsi_disp_ecc_er_prov`)  

# Messaggio

- **Che cosa misura**: la quota di studenti in difficoltà insieme in italiano, matematica e inglese. In terza media (grado 8), dove il titolo non è ancora in gioco, INVALSI la chiama *rischio di dispersione implicita*; alla fine delle superiori (grado 13) *dispersione implicita*, perché il diploma certifica competenze che lo studente non ha. Nello stesso file c'è la misura speculare, l'*eccellenza*: livelli alti nelle stesse tre materie.
- **Terza media, Parma in calo ma sopra la regione**: nel 2024/25 è a rischio il 10,3% dei ragazzi, contro il 9,3% dell'Emilia-Romagna e il 12,3% dell'Italia. Dal 2020/21 la quota scende ovunque (a Parma dal 12,3%), ma Parma resta circa un punto sopra la media regionale per tutta la serie ed è terza in regione dopo Ferrara (11,4%) e Piacenza (11,3%).
- **Quinta superiore, Parma sotto la regione ma in risalita**: nel 2024/25 la dispersione implicita è al 4,3% a Parma, 5,0% in Emilia-Romagna, 8,7% in Italia (Parma è la metà dell'Italia e settima tra le nove province). Dopo il minimo del 2023/24 (Parma 2,4%, ER 3,2%, Italia 6,6%) il 2024/25 risale a tutti i livelli territoriali: il rialzo non è un fatto locale. Parma sta sotto la regione dal 2021/22; nei primi due anni della serie stava sopra.
- **Il genere pesa più in terza media**: a Parma 13,1% dei maschi contro 7,4% delle femmine (ER 10,9% e 7,6%), divario più ampio che in regione; alla quinta superiore 5,4% contro 3,3%. È lo stesso squilibrio dell'abbandono esplicito (ELET), misurato nel modulo `scuola_abband_neet`.
- **Il fattore di rischio è l'arrivo recente, non la cittadinanza**: in terza media a Parma è a rischio il 16,5% dei nati all'estero, l'11,9% di chi è nato in Italia da genitori stranieri e l'8,4% dei nativi; le eccellenze sono speculari (5,3%, 8,9%, 25,7%). Per i nati all'estero Parma è scesa molto (dal 25,4% del 2020/21) e sta sotto la media regionale (21,0%). È l'unica fonte trovata finora che dia questa distinzione anche per provincia.
- **Al diploma la fragilità sta negli indirizzi**: in Emilia-Romagna la dispersione implicita colpisce il 17,1% dei professionali dei servizi e il 23,5% di quelli di industria e artigianato, contro il 2,4-3,7% dei tecnici e lo 0,1-3,2% dei licei. Nei tecnici l'Emilia-Romagna fa molto meglio dell'Italia (10,4-11,3%). Il dettaglio per indirizzo esiste solo per regione e Italia.

# Note

- Le percentuali sono calcolate solo su chi ha tutte e quattro le prove valide (italiano, matematica, inglese lettura e ascolto): chi era assente, verosimilmente più fragile, non è contato. Il file non fornisce errori standard: scarti di 1-2 punti tra province non vanno letti come differenze.
- Rotture di serie: grado 8 dal 2017/18, grado 13 dal 2018/19, nessun dato per il 2019/20 (prove non svolte). Fino al 2018/19 sono inclusi solo gli istituti che avevano autorizzato la pubblicazione nel RAV; dal 2020/21 sono esclusi gli aggregati con una sola scuola (privacy). Per questo i grafici di trend partono dal 2020/21 (`ANNO_TREND_PRIMO`), mentre la tabella dati conserva tutta la serie.
- La colonna `aggregazione` mescola totale, genere, origine, indirizzo e loro combinazioni: i sottogruppi non si sommano. `01_dati.R` tiene le combinazioni semplici e tratta il codice 999 come dato mancante.
- Il modulo resta a livello di provincia e regione: dei 44 comuni della provincia il file ne contiene 10 (gli altri hanno una sola scuola secondaria o nessuna).
- Confronto con il Bes dell'ISTAT (modulo `scuola_abband_neet`): il Bes conta chi è sotto il livello adeguato in una materia per volta (a Parma quattro studenti su dieci), questa fonte isola chi è in difficoltà in tutte e tre. Soglie e basi diverse, non si sommano né si sottraggono; le province però si ordinano quasi allo stesso modo.
- Questo modulo legge direttamente da `dati/grezzi/`, senza passare da `ingestione/`: la fonte serve solo qui.
