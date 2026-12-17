# ___________________________________________________________________________
# Modulo: giovani_hikiko
# Scopo:  tabella delle situazioni di ritiro sociale segnalate dai servizi nei
#         distretti della provincia di Parma, con totale provinciale e regionale
# Input:  output/ritiro_distretti_rev.rds (dati della fonte) e ritiro_prov_calc.rds (controllo, per il totale di Parma), da 01_dati.R
# Output: output/tab_ritiro_distretti_ft.rds (flextable) + .csv
# ___________________________________________________________________________

# Setup -------------------------------------------------------------------
library(here)
library(dplyr)
library(readr)
library(glue)
library(flextable)

source(here("R", "formatting.R"))   # f_ft, f_ft_titolo_note

# Parametri ---------------------------------------------------------------
dir_mod <- here("moduli", "giovani_hikiko", "output")
BG_PARMA <- "#FAECD1"   # giallo pallido di Parma, come in pop_titolo_studio, pop_famiglie_comuni e giovani_ingresso_lavoro
BG_ER <- "#D4E6E3"      # verde pallido dell'Emilia-Romagna: grn_md (#539d90) al 25% su bianco

# 1. Carica ---------------------------------------------------------------
ritiro_distretti_rev <- readRDS(file.path(dir_mod, "ritiro_distretti_rev.rds"))
ritiro_prov_calc <- readRDS(file.path(dir_mod, "ritiro_prov_calc.rds"))

# 2. Tabella distretti di Parma -------------------------------------------
# __ tab_ritiro_distretti_ft ----
ritiro_pr <- ritiro_distretti_rev |>
  filter(provincia == "PARMA")

# righe di sintesi CALCOLATE da noi (il report non stampa il totale provinciale):
# provincia di Parma dal dataset di controllo; Emilia-Romagna come somma di tutte le province
# (coincide con la riga Totale stampata, verificato in 01_dati.R § 4a)
ritiro_tot_pr <- ritiro_prov_calc |>
  filter(provincia == "PARMA") |>
  transmute(distretto = "Provincia (somma dei distretti)",
            n_segnalazioni = n_segnalazioni_calc, pop_11_19 = pop_11_19_calc,
            segnalazioni_x1000 = segnalazioni_x1000_calc)

ritiro_tot_er <- ritiro_prov_calc |>
  summarise(n_segnalazioni = sum(n_segnalazioni_calc), pop_11_19 = sum(pop_11_19_calc)) |>
  mutate(distretto = "Emilia-Romagna",
         segnalazioni_x1000 = round(n_segnalazioni / pop_11_19 * 1000, 1))

# tabella da mostrare: distretti come stampati + le due righe di sintesi
# nomi dei distretti come nel resto del sito (Valli Taro e Ceno)
tab_ritiro_distretti_prep <- ritiro_pr |>
  mutate(distretto = if_else(distretto == "Val Taro e Val Ceno", "Valli Taro e Ceno", distretto)) |>
  bind_rows(ritiro_tot_pr, ritiro_tot_er) |>
  select(distretto, n_segnalazioni, pop_11_19, segnalazioni_x1000)

tab_ritiro_distretti_prep

tab_ritiro_distretti_ft <- tab_ritiro_distretti_prep |>
  f_ft() |>
  colformat_double(j = c("n_segnalazioni", "pop_11_19"), digits = 0, big.mark = ".", decimal.mark = ",") |>
  colformat_double(j = "segnalazioni_x1000", digits = 1, decimal.mark = ",") |>
  set_header_labels(distretto = "Distretto", n_segnalazioni = "Situazioni segnalate",
                    pop_11_19 = "Residenti 11-19 anni", segnalazioni_x1000 = "Ogni 1.000 residenti 11-19 anni") |>
  align(align = "center", part = "header") |>
  # provincia di Parma in giallo pallido, Emilia-Romagna in verde pallido (colori dei territori nei trend)
  bg(i = ~ distretto == "Provincia (somma dei distretti)", bg = BG_PARMA, part = "body") |>
  bg(i = ~ distretto == "Emilia-Romagna", bg = BG_ER, part = "body") |>
  f_ft_titolo_note(
    titolo = "Ragazzi in ritiro sociale segnalati dai servizi, provincia di Parma (giugno 2023)",
    note = c("Fonte: Regione Emilia-Romagna, Il ritiro sociale in adolescenza, prima rilevazione nei servizi (2024), Tabella 1.",
             "Situazioni note al 15 giugno 2023 a neuropsichiatria infantile, servizi sociali, centri per le famiglie, servizi educativi e spazi giovani; non è un campione e non stima il fenomeno. Totali di provincia e regione calcolati come somma dei distretti.")
  )

tab_ritiro_distretti_ft

# 3. Salva ----------------------------------------------------------------
saveRDS(tab_ritiro_distretti_ft, file.path(dir_mod, "tab_ritiro_distretti_ft.rds"))
write_csv(tab_ritiro_distretti_prep, file.path(dir_mod, "tab_ritiro_distretti_ft.csv"))
