# ___________________________________________________________________________
# Modulo: formaz_e_rientro — 00_prep_iefp_regione.R
# Scopo:  iscritti e qualificati IeFP in provincia di Parma, forniti dalla Regione su richiesta
#         (richiesta n. 2 in _TODO.qmd): da xlsx a una tabella unica, letta poi da
#         01_dati.R / 02_output.R
# Input:  dati/grezzi/iefp_cpia_ER_PR/IeFP_Regione_Ballabeni/dati_X_Cariparma - def_v2.xlsx
#           (copia corretta da Luisa dell'originale "def.xlsx", email di Silvia Ballabeni,
#            RER, 23/11/2026; foglio "Q&A" = risposte della Regione, novembre 2026)
#           foglio "enti"   = enti di formazione accreditati,             a.s. 2022/23 - 2026/27
#           foglio "scuole" = istituti professionali statali in sussidiarietà, a.s. 2022/23 - 2025/26
# Output: moduli/formaz_e_rientro/output/iefp_pr.rds (+ .csv), 15 righe:
#           tipo_ente, anno_inizio, anno, percorso, durata, n_corsi, n_istituti,
#           iscritti, iscritti_stranieri, qualificati
#           (n_corsi solo per gli enti, n_istituti solo per le scuole: unità diverse,
#            non confrontabili, quindi in colonne separate)
#
# Come leggere i numeri (chiarito con la Regione: foglio "Q&A" di "def_v2.xlsx", 2026-11):
#   - "iscritti" = iscritti alle CLASSI CONCLUSIVE (3° anno per la qualifica, 4° per il
#     diploma), non a tutto il percorso. Enti e scuole si possono sommare;
#     qualificati / iscritti = % di qualificati sugli iscritti all'ultimo anno
#     (non conta chi esce prima)
#   - "qualificati" nella riga del diploma (4° anno) sono diplomati
#   - scuole: comprendono le classi IeFP E gli studenti dei quinquenni IP con PFI
#     integrato sugli standard IeFP (accordo USR-Regione del 9/12/2025); il fact sheet
#     USR conta solo le classi IeFP (a Parma 27 alunni nel 2024/25, contro 401).
#     Questi studenti sono già negli iscritti MIM degli istituti professionali:
#     non sommarli ai dati MIM
#   - scuole, diploma: 4° anno attivo dal 2025/26 (84 iscritti = qualificati dell'anno
#     prima); nel 2022/23 - 2024/25 zero, senza righe nell'xlsx
#   - enti 2026/27: solo iscritti (anno in corso), qualificati NA;
#     scuole 2026/27 non ancora disponibili (Regione: circa aprile 2027; nell'xlsx
#     riga con "?" e percorso vuoto, che si toglie)
# ___________________________________________________________________________

# Setup -------------------------------------------------------------------
library(here)
library(dplyr)
library(stringr)
library(readr)
library(readxl)

# Parametri ---------------------------------------------------------------
file_in <- here("dati", "grezzi", "iefp_cpia_ER_PR", "IeFP_Regione_Ballabeni",
                "dati_X_Cariparma - def_v2.xlsx")
dir_out <- here("moduli", "formaz_e_rientro", "output")

# le 6 colonne dei due fogli, nell'ordine dell'xlsx; la 2a cambia nome per foglio
# ("num. corsi" negli enti, "num. istituzioni scolastiche" nelle scuole).
# La durata non è nell'xlsx: si ricava dal percorso (qualifica 3 anni, diploma 4)
COLONNE  <- c("anno", "n_2a_colonna", "percorso",
              "iscritti", "iscritti_stranieri", "qualificati")
TIPI_COL <- c("text", "numeric", "text",
              "numeric", "numeric", "numeric")

# riscontro: qualificati negli istituti professionali di Parma dai fact sheet USR
# (dati/grezzi/iefp_cpia_ER_PR/IeFP_Regione/MIM_factsheet_IeFP_*.pdf, p. 10)
QUALIF_SCUOLE_USR <- c("2022" = 307L,   # fact sheet 2023/24
                       "2023" = 293L)   # fact sheet 2024/25

# 1. Leggi i due fogli --------------------------------------------------------
# riga 1 = titolo, riga 2 = intestazione → si saltano e si danno i nomi di COLONNE.
# In coda al foglio ci sono righe vuote e una nota (elenco degli enti / istituti,
# solo in colonna A): hanno percorso vuoto e si tolgono, come la riga "2026/2027 | ?"
# delle scuole ("?" letto come NA per non avere warning).
# nome_2a = nome da dare alla 2a colonna (n_corsi / n_istituti)
leggi_foglio <- function(foglio, nome_2a) {
  read_excel(file_in, sheet = foglio, skip = 2,
             col_names = COLONNE, col_types = TIPI_COL, na = c("", "?")) |>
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
         durata      = case_when(percorso == "qualifica" ~ 3,
                                 percorso == "diploma"   ~ 4),
         across(c(durata, n_corsi, n_istituti, iscritti, iscritti_stranieri, qualificati),
                as.integer)) |>
  select(tipo_ente, anno_inizio, anno, percorso, durata, n_corsi, n_istituti,
         iscritti, iscritti_stranieri, qualificati) |>
  arrange(tipo_ente, anno_inizio, desc(percorso))

iefp_pr

# 3. Controlli ----------------------------------------------------------------
# righe attese: enti 5 anni × 2 percorsi = 10; scuole 4 anni qualifica + 1 diploma = 5
count(iefp_pr, tipo_ente, percorso)
stopifnot(nrow(iefp_pr) == 15,
          !anyNA(iefp_pr$percorso),
          !anyNA(iefp_pr$anno_inizio))

# dove mancano i numeri (atteso: solo enti 2026/27, qualificati NA)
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

# Domande alla Regione (S. Ballabeni) ----------------------------------------
# Domande e risposte di novembre 2026 nel foglio "Q&A" di def_v2.xlsx
#
# 1. D: "num. iscritti" comprende tutto il triennio o solo l'ultimo anno?
#    R: solo le classi conclusive (3° anno per la qualifica, 4° per il diploma)
# 2. D: scuole, 401 iscritti nel 2024/25 contro 27 in classi IeFP nel fact sheet USR:
#       la differenza sono candidati esterni o studenti che poi proseguono?
#    R: comprendono le classi IeFP e gli studenti dei quinquenni con PFI, senza
#       distinzione; il fact sheet USR conta solo le classi IeFP
# 3. D: 2025/26 è il primo anno con il 4° anno nelle scuole a Parma (zero nel
#       2022/23 - 2024/25)? Gli 84 iscritti vengono dai quinquenni (qualificati con PFI)?
#    R: il 4° anno è per chi ha la qualifica dell'anno prima: gli 84 iscritti del
#       2025/26 sono qualificati del 2024/25
# 4. D: scuole 2026/27?
#    R: non ancora disponibili, circa ad aprile 2027
#
# Non ancora chieste:
# - iscritti per anno di corso (1°, 2°, 3°), non solo l'ultimo
# - enti 2026/27: iscritti provvisori o definitivi? A che data?
# - "qualificati" di quale anno: esame a fine a.s. indicato (giugno 2023 per 2022/23)?
# - provincia: sede del corso o residenza dell'allievo?
# - dalla richiesta originaria (_TODO.qmd, richiesta 2): ritirati / uscite precoci,
#   qualificati stranieri, genere, qualifiche per settore
