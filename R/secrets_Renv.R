# Guida: salvare chiavi API e credenziali in ~/.Renviron ----
# Da eseguire a mano, riga per riga, quando serve una nuova credenziale.
# Riferimento: https://solutions.posit.co/connections/db/best-practices/managing-credentials/

# Principio ----
# Le credenziali stanno in UN solo file, ~/.Renviron (nella home, fuori da ogni repo),
# e gli script le leggono con Sys.getenv("NOME"). Mai scriverle negli script.

# 1. Aprire ~/.Renviron ----
# Lo crea se non esiste e lo apre in RStudio
library(usethis)
usethis::edit_r_environ()

# 2. Aggiungere una riga per credenziale, nel formato NOME=valore ----
# - senza spazi attorno a "=" e, di norma, senza virgolette
# - NOME in maiuscolo, con un prefisso per servizio
# - lasciare una riga vuota alla fine del file
#
# Esempi:
# ANTHROPIC_API_KEY="sk-ant-..."

# MOVOT_SERVER="nome_server"
# MOVOT_UID="nome_utente"
# MOVOT_PWD="password"

# 3. Salvare e riavviare R ----
# .Renviron viene letto solo all'avvio della sessione
.rs.restartR()

# 4. Controllare che le variabili ci siano (senza stamparne il valore) ----
# TRUE = presente, FALSE = mancante o vuota
nzchar(Sys.getenv(c("MOVOT_SERVER", "MOVOT_UID", "MOVOT_PWD")))
nzchar(Sys.getenv(c("ANTHROPIC_API_KEY")))

# 5. Usarle negli script ----
# Esempio:
# DBI::dbConnect(odbc::odbc(), ..., UID = Sys.getenv("MOVOT_UID"), PWD = Sys.getenv("MOVOT_PWD"))


# Attenzioni ----
# - Non stampare mai Sys.getenv("..._PWD") in console, né nei documenti Quarto.
# - Se si usa un .Renviron di progetto (nella cartella del repo) invece di quello
#   nella home, va aggiunto a .gitignore: altrimenti finisce su GitHub.
# - Per cambiare una password: modificare la riga in ~/.Renviron e riavviare R.
