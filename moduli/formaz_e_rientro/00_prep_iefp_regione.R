# ___________________________________________________________________________
# Modulo: formaz_e_rientro — 00_prep_iefp_regione.R
# Scopo:  iscritti e qualificati IeFP in provincia di Parma, forniti dalla Regione su richiesta
#         (richiesta n. 2 in _TODO.qmd): da xlsx a una tabella unica, letta poi da
#         01_dati.R / 02_output.R
# Input:  dati/grezzi/iefp_cpia_ER_PR/IeFP_Regione_Ballabeni/dati_X_Cariparma - def.xlsx
#           (email di Silvia Ballabeni, RER, 23/11/2026; foglio "meta" = fonte)
#           foglio "enti"   = enti di formazione accreditati,             a.s. 2022/23 - 2026/27
#           foglio "scuole" = istituti professionali statali in sussidiarietà, a.s. 2022/23 - 2025/26
# Output: moduli/formaz_e_rientro/output/iefp_pr.rds (+ .csv), 18 righe:
#           tipo_ente, anno_inizio, anno, percorso, durata, n_corsi, n_istituti,
#           iscritti, iscritti_stranieri, qualificati
#           (n_corsi solo per gli enti, n_istituti solo per le scuole: unità diverse,
#            non confrontabili, quindi in colonne separate)
#
# Come leggere i numeri (DA CHIARIRE con la Regione, v. fondo file):
#   - "qualificati" nella riga del diploma (4° anno) sono diplomati
#   - non è chiaro cosa contino gli "iscritti" (tutto il triennio o solo l'ultimo anno?).
#     Finché non è chiaro: enti e scuole NON si sommano e qualificati / iscritti
#     NON è un tasso di successo
#   - scuole: gli "iscritti" NON sono gli alunni delle classi IeFP (fact sheet USR:
#     a Parma 27 alunni, 1 classe terza, nel 2024/25, contro 401 nell'xlsx). La gran
#     parte dei qualificati delle scuole viene dai quinquenni IP con percorso
#     personalizzato (PFI, ~62% in regione) o da candidati esterni
#   - scuole, diploma 2022/23 - 2024/25: righe vuote nell'xlsx → restano NA.
#     Quasi certamente zero: secondo i fact sheet USR, a Parma non c'erano classi
#     di 4° anno IeFP nelle scuole (diplomati solo a Modena e Rimini)
#   - enti 2026/27: solo iscritti (anno in corso, forse provvisori), qualificati NA
# ___________________________________________________________________________

# Setup -------------------------------------------------------------------
library(here)
library(dplyr)
library(stringr)
library(readr)
library(readxl)

# Parametri ---------------------------------------------------------------
file_in <- here("dati", "grezzi", "iefp_cpia_ER_PR", "IeFP_Regione_Ballabeni",
                "dati_X_Cariparma - def.xlsx")
dir_out <- here("moduli", "formaz_e_rientro", "output")

# le 7 colonne dei due fogli, nell'ordine dell'xlsx; la 2a cambia nome per foglio
# ("num. corsi" negli enti, "num. istituzioni scolastiche" nelle scuole)
COLONNE  <- c("anno", "n_2a_colonna", "percorso", "durata",
              "iscritti", "iscritti_stranieri", "qualificati")
TIPI_COL <- c("text", "numeric", "text", "numeric",
              "numeric", "numeric", "numeric")

# riscontro: qualificati negli istituti professionali di Parma dai fact sheet USR
# (dati/grezzi/iefp_cpia_ER_PR/IeFP_Regione/MIM_factsheet_IeFP_*.pdf, p. 10)
QUALIF_SCUOLE_USR <- c("2022" = 307L,   # fact sheet 2023/24
                       "2023" = 293L)   # fact sheet 2024/25

# 1. Leggi i due fogli --------------------------------------------------------
# riga 1 = titolo, riga 2 = intestazione → si saltano e si danno i nomi di COLONNE.
# In coda al foglio ci sono righe vuote e una nota (elenco degli enti / istituti,
# solo in colonna A): hanno percorso vuoto e si tolgono.
# nome_2a = nome da dare alla 2a colonna (n_corsi / n_istituti)
leggi_foglio <- function(foglio, nome_2a) {
  read_excel(file_in, sheet = foglio, skip = 2,
             col_names = COLONNE, col_types = TIPI_COL) |>
    filter(!is.na(percorso)) |>
    rename("{nome_2a}" := n_2a_colonna)
}

iefp_enti   <- leggi_foglio("enti",   "n_corsi")
iefp_enti

iefp_scuole <- leggi_foglio("scuole", "n_istituti")
iefp_scuole

# 2. Unisci e pulisci ---------------------------------------------------------
# bind_rows mette NA in n_corsi per le scuole e in n_istituti per gli enti;
# anno "2022/2023" → anno_inizio 2022 e anno "2022/23"; percorso in breve
iefp_pr <- bind_rows(
  "Enti di formazione accreditati"          = iefp_enti,
  "Istituti professionali in sussidiarietà" = iefp_scuole,
  .id = "tipo_ente"
) |>
  mutate(anno_inizio = as.integer(str_sub(anno, 1, 4)),
         anno        = paste0(anno_inizio, "/", str_sub(anno, -2)),
         percorso    = case_when(str_detect(percorso, "qualifica") ~ "qualifica",
                                 str_detect(percorso, "diploma")   ~ "diploma"),
         across(c(durata, n_corsi, n_istituti, iscritti, iscritti_stranieri, qualificati),
                as.integer)) |>
  select(tipo_ente, anno_inizio, anno, percorso, durata, n_corsi, n_istituti,
         iscritti, iscritti_stranieri, qualificati) |>
  arrange(tipo_ente, anno_inizio, desc(percorso))

iefp_pr

# 3. Controlli ----------------------------------------------------------------
# righe attese: enti 5 anni × 2 percorsi = 10; scuole 4 anni × 2 percorsi = 8
count(iefp_pr, tipo_ente, percorso)
stopifnot(nrow(iefp_pr) == 18,
          !anyNA(iefp_pr$percorso),
          !anyNA(iefp_pr$anno_inizio))

# dove mancano i numeri (atteso: scuole diploma 2022-2024 tutto NA; enti 2026/27 qualificati NA)
iefp_pr |>
  filter(if_any(c(iscritti, iscritti_stranieri, qualificati), is.na)) |>
  select(tipo_ente, anno, percorso, n_corsi, n_istituti, iscritti, qualificati)

# stranieri e qualificati non superano gli iscritti
stopifnot(all(iefp_pr$iscritti_stranieri <= iefp_pr$iscritti, na.rm = TRUE),
          all(iefp_pr$qualificati        <= iefp_pr$iscritti, na.rm = TRUE))

# riscontro coi fact sheet USR
qualif_scuole <- iefp_pr |>
  filter(tipo_ente == "Istituti professionali in sussidiarietà",
         anno_inizio %in% names(QUALIF_SCUOLE_USR), percorso == "qualifica") |>
  pull(qualificati, name = anno_inizio)

qualif_scuole
stopifnot(identical(qualif_scuole, QUALIF_SCUOLE_USR))

# 4. Salva --------------------------------------------------------------------
if (!dir.exists(dir_out)) dir.create(dir_out, recursive = TRUE)
saveRDS(iefp_pr, file.path(dir_out, "iefp_pr.rds"))
write_csv(iefp_pr, file.path(dir_out, "iefp_pr.csv"), na = "")

# DA CHIEDERE alla Regione (S. Ballabeni) ------------------------------------
# 1. "num. iscritti": iscritti a tutto il triennio (1°+2°+3° anno) o solo all'anno
#    finale? Nelle scuole l'intestazione dice "annualità". Se possibile: iscritti
#    per anno di corso.
# 2. Scuole, diploma (4° anno) 2022/23 - 2024/25: confermare che le celle vuote
#    sono zero (i fact sheet USR non riportano 4° anno a Parma).
# 3. Scuole 2026/27: iscritti dell'anno in corso, come per gli enti.
# 4. Enti 2026/27: iscritti provvisori o definitivi? A che data?
# 5. Scuole: gli "iscritti" (401 nel 2024/25, contro 27 alunni in classi IeFP del fact
#    sheet USR) comprendono gli studenti dei quinquenni con PFI e i candidati esterni?
#    Si può avere la distinzione?
# 6. "Qualificati" di quale anno: esame a fine a.s. indicato (giugno 2023 per 2022/23)?
# 7. Provincia: sede del corso o residenza dell'allievo?
# 8. Per la richiesta originaria (_TODO.qmd, richiesta 2): ritirati / uscite precoci
#    in corso d'anno, qualificati stranieri, genere, qualifiche per settore.
