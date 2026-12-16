# build.R --------------------------------------------------------------
# Input:  moduli/<nome>/NN_*.R  (script numerati di ogni modulo)
# Output: moduli/<nome>/output/*.rds e *.csv rigenerati;
#         (opz.) cache _freeze/sito invalidata cosi' quarto ri-esegue le pagine
# Scopo:  ricostruire dati e grafici di TUTTI i moduli prima di renderizzare
#         il sito (quarto_render lo lancio a mano dopo).
# Nota:   freeze:auto ri-esegue una pagina solo se cambia il .qmd; qui a
#         cambiare sono i .rds a monte, percio' va svuotata la cache.
# Uso:    ➡️ source("build.R")   oppure  ➡️ Rscript build.R
# Prima:  se sono cambiati i dati GREZZI di una fonte multi-modulo, lanciare a
#         mano il relativo script di ingestione/ (00-05: shp/SITUAS, censimento,
#         MIM studenti, previsioni ISTAT, BES dei territori, BES nazionale) — build.R parte
#         dai dati/puliti/ e non li rigenera
# Dopo:  quarto::quarto_render() oppure Build -> Render Website
# ----------------------------------------------------------------------

library(here)
library(base) 

# Parametri ------------------------------------------------------------
moduli_dir     <- here("moduli")
pulisci_freeze <- TRUE   # invalida _freeze/sito a fine build (vedi Nota)

# Moduli da costruire: sottocartelle di moduli/ che non iniziano per "_"
moduli <- list.dirs(moduli_dir, recursive = FALSE, full.names = FALSE)
moduli <- moduli[!startsWith(moduli, "_")]

# Controllo delle regole dei grafici (2026-09-18) --------------------------
# Quattro regole (v. README): tema solo da R/grafici.R, larghezza unica dal default
# di _quarto.yml, numeri italiani, group = esplicito nelle barre affiancate. Il build si ferma se un modulo o una pagina
# le viola, con il file e la riga: meglio qui che scoprirlo sul sito.
f_controlla_regole <- function() {
  cerca <- function(files, pattern, messaggio, togli_commenti = TRUE) {
    trovati <- character()
    for (f in files) {
      righe <- readLines(f, warn = FALSE)
      if (togli_commenti) righe <- sub("#.*$", "", righe)   # negli script R ignora i commenti
      hit <- grep(pattern, righe, perl = TRUE)
      if (length(hit)) trovati <- c(trovati, paste0(f, ":", hit))
    }
    if (length(trovati)) stop(messaggio, "\n  ", paste(trovati, collapse = "\n  "), call. = FALSE)
  }
  script_moduli <- list.files(moduli_dir, pattern = "^[0-9]+_.*\\.R$",
                              recursive = TRUE, full.names = TRUE)
  script_moduli <- script_moduli[!grepl("/_", script_moduli)]  # niente _template
  pagine <- list.files(here("sito"), pattern = "\\.qmd$", recursive = TRUE, full.names = TRUE)
  cerca(script_moduli, "theme_(minimal|grey|gray|bw|classic|light|void)\\(|base_size *=",
        "Tema ggplot definito in un modulo: usare f_theme_sito() e varianti (R/grafici.R)")
  cerca(script_moduli, "big\\.mark *= *['\"]\\.['\"](?![^)]*decimal\\.mark)",
        "big.mark = '.' senza decimal.mark = ',' (numeri ambigui)")
  cerca(pagine, "^#\\| *fig-width",
        "fig-width in un chunk: la larghezza e' unica, dal default di _quarto.yml",
        togli_commenti = FALSE)   # nei .qmd le opzioni di chunk iniziano con #|
  # 4. barre affiancate (position_dodge) con tooltip/data_id senza group = esplicito:
  #    ggplot mette tooltip e data_id nel gruppo e inverte l'ordine delle barre
  #    rispetto alle etichette (errore ricorrente: scuola_disabilita, giovani_ict_social)
  for (f in script_moduli) {
    righe <- sub("#.*$", "", readLines(f, warn = FALSE))
    inizi <- grep("geom_(col|bar)_interactive\\(", righe)
    for (i in inizi) {
      # blocco = dalla riga della chiamata fino a quando le parentesi tornano in pari
      aperte <- 0; j <- i
      repeat {
        aperte <- aperte + nchar(gsub("[^(]", "", righe[j])) - nchar(gsub("[^)]", "", righe[j]))
        if (aperte <= 0 || j >= length(righe)) break
        j <- j + 1
      }
      blocco <- paste(righe[i:j], collapse = " ")
      if (grepl("position_dodge", blocco) && !grepl("group *=", blocco))
        stop("geom_col_interactive con position_dodge senza group = (etichette e barre in ordine diverso)\n  ",
             f, ":", i, call. = FALSE)
    }
  }
  message("Regole dei grafici: ok")
}
f_controlla_regole()

# Costruzione ----------------------------------------------------------
# Ogni script gira in una sessione R pulita (come fa quarto al render),
# cosi' nessuna variabile passa "sporca" da uno script all'altro.
rscript <- file.path(R.home("bin"), "Rscript")
for (m in moduli) {
  script <- sort(list.files(
    file.path(moduli_dir, m),
    pattern = "^[0-9]+_.*\\.R$", full.names = TRUE
  ))
  for (s in script) {
    message("== ", m, " / ", basename(s))
    # Gli script stampano i grafici "a schermo" (controllo visivo in RStudio).
    # In Rscript non c'e' schermo e R aprirebbe Rplots.pdf, che non conosce
    # i caratteri tipografici (warning mbcsToSbcs): dirotto la stampa su png
    # temporanei (ragg, unicode ok)
    avvio <- "options(device = function(...) ragg::agg_png(tempfile(fileext = '.png'), ...))"
    esito <- system2(rscript, c("-e", shQuote(paste0(avvio, "; source('", s, "')"))))
    if (esito != 0) stop("Errore nello script: ", s)
  }
}

# Pannello del piano strategico (margine destro) --------------------------
# Rigenera assets/indice_ps.html dalle `categories` delle pagine di sito/temi/
# source(here("sito", "_indice_ps.R"))  # pannello PS disattivato 2026-10-15

# Invalida la cache di Quarto ------------------------------------------
if (pulisci_freeze) {
  freeze_sito <- here("_freeze", "sito")
  if (dir.exists(freeze_sito)) unlink(freeze_sito, recursive = TRUE)
  message("Cache _freeze/sito invalidata.")
}

message("\nFatto. Ora lancia tu:  `quarto::quarto_render()` oppure Build `-> Render Website`")
