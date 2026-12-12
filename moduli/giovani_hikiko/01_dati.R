# ___________________________________________________________________________
# Modulo: giovani_hikiko
# Fonte:  Regione Emilia-Romagna, "Il ritiro sociale in adolescenza", prima
#         rilevazione nei servizi (situazioni note al 15/6/2023), report 2024
# Input:  dati/grezzi/rer_ritiro_sociale/rer_ritiro_distretti_2023.csv
#           Tabella 1 (pp. 10-11) trascritta a mano: 38 ambiti distrettuali, senza
#           la riga Totale; Castelnuovo ne' Monti vuoto nel report (NA)
#         dati/grezzi/rer_pop_residente/06_resident_DistClasScuola_Sesso.csv
#           solo per il controllo § 4d
# Output: moduli/giovani_hikiko/output/ritiro_distretti_rev.rds (+ .csv)
#           1 riga = ambito distrettuale dell'Emilia-Romagna, colonne provincia e
#           distretto separate; valori come stampati (unica correzione: spazio in
#           "MODENA- Castelfranco Emilia"); nessuna riga di totale (i totali si
#           calcolano in 02_output.R)
#         moduli/giovani_hikiko/output/ritiro_prov_calc.rds (+ .csv)
#           dataset DI CONTROLLO, calcolato da noi (colonne _calc): 1 riga = provincia
# Controlli (§ 4, dataframe ctrl_*): a) somme vs totali stampati; b) tassi ricalcolati;
#           c) quadro per provincia (ritiro_prov_calc); d) residenti di Parma vs Regione 2026 (sommario)
# NB: fonte MONO-modulo → lettura qui, non in ingestione/. Sono segnalazioni dei
#     servizi, non un campione: dettagli in dati/grezzi/rer_ritiro_sociale/_metadati.md
# ___________________________________________________________________________

# Setup -------------------------------------------------------------------
library(here)
library(dplyr)
library(tidyr)
library(readr)
library(stringr)

# Parametri ---------------------------------------------------------------
file_in <- here("dati", "grezzi", "rer_ritiro_sociale", "rer_ritiro_distretti_2023.csv")
dir_out <- here("moduli", "giovani_hikiko", "output")
ANNO <- 2023

# totali stampati nella Tabella 1 (p. 11), solo per controllo
TOT_SEGNALAZIONI_STAMPATO <- 762
TOT_POP_11_19_STAMPATO <- 373893

# popolazione per distretto della Regione (al 1/1/2026), solo per il controllo § 4d
file_pop <- here("dati", "grezzi", "rer_pop_residente", "06_resident_DistClasScuola_Sesso.csv")

# 1. Carica input ---------------------------------------------------------
ritiro_grezzo <- read_csv(file_in, show_col_types = FALSE)

# 2. Provincia e distretto ------------------------------------------------
# il report scrive "MODENA- Castelfranco Emilia" (manca lo spazio): lo aggiungo
# prima di separare su " - " (FORLI'-CESENA e Cesena-Valle Savio hanno trattini interni)
ritiro_distretti <- ritiro_grezzo |>
  mutate(ambito_distrettuale = str_replace(ambito_distrettuale, "^MODENA- ", "MODENA - ")) |>
  separate_wider_delim(ambito_distrettuale, delim = " - ", names = c("provincia", "distretto"),
                       too_many = "merge", cols_remove = FALSE)

ritiro_distretti

# 3. Dataset pulito (da usare) ---------------------------------------------
# solo valori come stampati, una riga per distretto, nessun totale
ritiro_distretti_rev <- ritiro_distretti |>
  mutate(anno = ANNO) |>
  select(anno, provincia, distretto, n_segnalazioni, pop_11_19, segnalazioni_x1000)

ritiro_distretti_rev

saveRDS(ritiro_distretti_rev, file.path(dir_out, "ritiro_distretti_rev.rds"))
write_csv(ritiro_distretti_rev, file.path(dir_out, "ritiro_distretti_rev.csv"))

# 4. CHECK (dataframe separati, tutto calcolato da noi: suffisso _calc) --------
# ___ a) somma dei distretti vs totali stampati: calc e stampato devono coincidere -----
ctrl_totali <- ritiro_distretti_rev |>
  summarise(n_segnalazioni_calc = sum(n_segnalazioni, na.rm = TRUE),
            pop_11_19_calc = sum(pop_11_19, na.rm = TRUE)) |>
  mutate(n_segnalazioni_stampato = TOT_SEGNALAZIONI_STAMPATO,
         pop_11_19_stampato = TOT_POP_11_19_STAMPATO)

ctrl_totali

# ___ b) tasso ricalcolato vs stampato: nessuna riga = numeratore e denominatore coerenti -----
ctrl_tassi <- ritiro_distretti_rev |>
  mutate(segnalazioni_x1000_calc = round(n_segnalazioni / pop_11_19 * 1000, 1)) |>
  filter(segnalazioni_x1000_calc != segnalazioni_x1000)

ctrl_tassi

# ___ c) quadro per provincia: residenti 11-19 anni (potenziali interessati) e situazioni  segnalate. -----
# Tasso CALCOLATO qui (somma segnalazioni / somma residenti dei distretti
#    x 1.000): il report stampa i tassi solo per distretto e per la regione.
#    Reggio Emilia: Castelnuovo ne' Monti è vuoto nel report (né segnalazioni né residenti),
#    quindi il tasso è coerente ma i residenti della provincia sono sottostimati.
#    Salvato a parte: serve a 02_output.R per la riga della provincia di Parma
ritiro_prov_calc <- ritiro_distretti_rev |>
  group_by(anno, provincia) |>
  summarise(n_distretti = n(),
            n_distretti_con_dati = sum(!is.na(n_segnalazioni)),
            pop_11_19_calc = sum(pop_11_19, na.rm = TRUE),
            n_segnalazioni_calc = sum(n_segnalazioni, na.rm = TRUE),
            .groups = "drop") |>
  mutate(segnalazioni_x1000_calc = round(n_segnalazioni_calc / pop_11_19_calc * 1000, 1)) |>
  arrange(desc(segnalazioni_x1000_calc))

ritiro_prov_calc

saveRDS(ritiro_prov_calc, file.path(dir_out, "ritiro_prov_calc.rds"))
write_csv(ritiro_prov_calc, file.path(dir_out, "ritiro_prov_calc.csv"))

# ___ d) controllo SOMMARIO dei residenti dei distretti di Parma con una fonte indipendente: -----
#    Regione ER, residenti al 1/1/2026 per classi d'età scolare (11-13 + 14-18 anni).
#    NON è un controllo esatto (anno diverso, mancano i 19enni): ci si aspetta che
#    gli 11-18enni 2026 siano un po' meno degli 11-19enni 2023 del report, circa una leva in meno.
#    Il file ha 3 righe di intestazione e note in coda; colonne per classe: maschi, femmine, totale
#    (X13 = totale 11-13, X16 = totale 14-18); separatore delle migliaia "." e accenti in latin1
pop_pr_2026 <- read_delim(file_pop, delim = ";", skip = 4, col_names = FALSE,
                          col_types = cols(.default = col_character()),
                          locale = locale(encoding = "latin1")) |>
  filter(str_detect(X1, "AUSL PR")) |>
  transmute(distretto_pop = str_remove_all(X1, "Distr\\. San\\. | \\(AUSL PR\\)"),
            pop_11_18_2026 = parse_number(X13, locale = locale(grouping_mark = ".")) +
                             parse_number(X16, locale = locale(grouping_mark = ".")))

pop_pr_2026

# affiancati ai residenti 11-19 anni del report (nomi dei distretti allineati a mano)
ctrl_pop_pr <- ritiro_distretti_rev |>
  filter(provincia == "PARMA") |>
  mutate(distretto_pop = case_when(
    distretto == "Val Taro e Val Ceno" ~ "Valli Taro e Ceno",
    .default = distretto)) |>
  select(distretto, distretto_pop, pop_11_19) |>
  left_join(pop_pr_2026, by = "distretto_pop") |>
  mutate(diff_pct_calc = round((pop_11_18_2026 / pop_11_19 - 1) * 100, 1))

ctrl_pop_pr
