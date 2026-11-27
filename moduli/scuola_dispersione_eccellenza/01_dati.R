# ___________________________________________________________________________
# Modulo: scuola_dispersione_eccellenza
# Fonte:  INVALSI - Servizio statistico, eccellenza accademica e dispersione
#         scolastica implicita (valori percentuali), a.s. 2017-18 / 2024-25
# Input:  dati/grezzi/invalsi/Report_dispersione_eccellenza_2025/
#         Report_generale_unito_dispersione_e_eccellenti_agg_2025.csv
# Output: moduli/scuola_dispersione_eccellenza/output/invalsi_disp_ecc_er_prov.{rds,csv}
# ___________________________________________________________________________

# Setup -------------------------------------------------------------------
library(dplyr)
library(here)
library(janitor)

# Parametri ---------------------------------------------------------------
file_in <- here(
  "dati",
  "grezzi",
  "invalsi",
  "Report_dispersione_eccellenza_2025",
  "Report_generale_unito_dispersione_e_eccellenti_agg_2025.csv"
)
dir_out <- here("moduli", "scuola_dispersione_eccellenza", "output")
# Codice di dato mancante, secondo il Tracciato
codice_mancante <- 999

# Province dell'Emilia-Romagna, con i nomi come compaiono nel file
prov_er <- c(
  "PIACENZA",
  "PARMA",
  "REGGIO NELL'EMILIA",
  "MODENA",
  "BOLOGNA",
  "FERRARA",
  "RAVENNA",
  "FORLÌ-CESENA",
  "RIMINI"
)

# 1. Carica input ---------------------------------------------------------
# Separatore ";", decimali con virgola, codifica Latin-1
dati_grezzi <- read.csv2(
  file_in,
  fileEncoding = "ISO-8859-1",
  check.names = FALSE
) # 48.038 righe

tabyl(dati_grezzi$Denominazione)
tabyl(dati_grezzi$Aggregato_territoriale)

# 2. Pulizia / trasformazioni ---------------------------------------------
invalsi_disp_ecc_er_prov <- dati_grezzi |>
  # Nomi in minuscolo senza accenti, come da template
  janitor::clean_names() |>
  # 999 = dato mancante: diventa NA
  mutate(across(
    c(
      pct_dispersione,
      variabilita_dispersione,
      pct_eccellenze,
      variabilita_eccellenti
    ),
    ~ na_if(.x, codice_mancante)
  )) |>
  # Territori: Italia (confronto), Emilia-Romagna (confronto), province ER (Parma compresa).
  # I comuni non sono usati: nel file mancano 34 dei 44 della provincia di Parma (vedi _metadati.md)
  filter(
    (aggregato_territoriale == "Italia" & denominazione == "ITALIA") |
      (aggregato_territoriale == "Regione" &
        denominazione == "EMILIA-ROMAGNA") |
      (aggregato_territoriale == "Provincia" & denominazione %in% prov_er)
  )

# 3. Controlli ------------------------------------------------------------
# Chiave attesa unica: territorio, aggregazione, grado, anno (0 righe = ok)
invalsi_disp_ecc_er_prov |>
  count(
    aggregato_territoriale,
    denominazione,
    aggregazione,
    grado,
    anno,
    name = "n"
  ) |>
  filter(n > 1)

# Righe con dato mancante per indicatore, dopo il passaggio 999 -> NA
invalsi_disp_ecc_er_prov |>
  summarise(across(
    c(
      pct_dispersione,
      variabilita_dispersione,
      pct_eccellenze,
      variabilita_eccellenti
    ),
    ~ sum(is.na(.x))
  ))

# Righe con copertura sotto il 50% (la fonte non dovrebbe fornirle, vedi Note)
invalsi_disp_ecc_er_prov |>
  filter(pct_copertura < 50) |>
  count(aggregato_territoriale, grado, anno, name = "n")

# 4. Salva nel proprio output/ --------------------------------------------
dir.create(dir_out, showWarnings = FALSE, recursive = TRUE)
saveRDS(
  invalsi_disp_ecc_er_prov,
  file.path(dir_out, "invalsi_disp_ecc_er_prov.rds")
)
write.csv(
  invalsi_disp_ecc_er_prov,
  file.path(dir_out, "invalsi_disp_ecc_er_prov.csv"),
  row.names = FALSE,
  fileEncoding = "UTF-8"
)
