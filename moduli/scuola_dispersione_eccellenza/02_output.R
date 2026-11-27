# ___________________________________________________________________________
# Modulo: scuola_dispersione_eccellenza
# Scopo:  dispersione implicita (INVALSI) per Parma, Emilia-Romagna e Italia:
#         trend nei due gradi (III media, V superiore); confronto tra
#         province ER nell'ultimo anno; III media per origine (dispersione ed
#         eccellenze); tabelle per genere (PR/ER/IT) e per indirizzo (ER/IT, V sup.)
# Input:  output/invalsi_disp_ecc_er_prov.rds (da 01_dati.R)
# Output: output/plot_*.rds + .png (ggplot; girafe() nella pagina);
#         output/*_ft.rds (flextable, riletta tal quale nella pagina)
# Pagina: sito/temi/scuola_dispersione.qmd
# ___________________________________________________________________________

# Setup -------------------------------------------------------------------
library(here)
library(dplyr)
library(tidyr)
library(stringr)
library(glue)
library(ggplot2)
library(ggiraph)
library(scales)
library(ggtext)
library(flextable)

source(here("R", "formatting.R")) # f_ft, f_ft_titolo_note (tabelle)
source(here("R", "_parma_colors.R"))
source(here("R", "grafici.R")) # temi, caption, salvataggio

# Parametri ---------------------------------------------------------------
dir_mod <- here("moduli", "scuola_dispersione_eccellenza", "output")

FONTE_INVALSI <- "INVALSI, Servizio statistico, open data \"Eccellenza accademica e dispersione scolastica implicita\" (agg. dicembre 2025)"
CAP_INVALSI <- f_caption_fonte(FONTE_INVALSI)

ANNO_ULTIMO <- 2024 # a.s. 2024/25
ANNO_TREND_PRIMO <- 2020 # a.s. 2020/21: primo anno dopo il buco del 2019/20 e la rottura di serie
TERRITORI_3 <- c("Parma", "Emilia-Romagna", "Italia")

GRADI_LBL <- c("8" = "III media", "13" = "V superiore")
# INVALSI: I generazione = nati all'estero da genitori stranieri; II = nati in Italia da genitori stranieri
ORIGINE_LBL <- c(
  "Nativo" = "Nativi",
  "Straniero II generazione" = "Nati in Italia da genitori stranieri",
  "Straniero I generazione" = "Nati all'estero"
)
COL_TERRITORI <- c(
  "Parma" = ylw_lg,
  "Emilia-Romagna" = grn_md,
  "Italia" = blu_md,
  "Altre province ER" = grey_sc
)

lab_pct <- label_percent(accuracy = 0.1, decimal.mark = ",")
lab_pct0 <- label_percent(accuracy = 1, decimal.mark = ",")

f_territorio_display <- function(territorio) {
  factor(
    case_when(
      territorio %in% TERRITORI_3 ~ territorio,
      .default = "Altre province ER"
    ),
    levels = names(COL_TERRITORI)
  )
}

# 1. Carica dati pronti ----------------------------------------------------
invalsi <- readRDS(fs::path(dir_mod, "invalsi_disp_ecc_er_prov.rds")) |>
  mutate(
    anno_inizio = as.integer(str_sub(anno, 1, 4)),
    grado_lbl = factor(GRADI_LBL[as.character(grado)], levels = GRADI_LBL),
    territorio = case_when(
      denominazione == "ITALIA" ~ "Italia",
      denominazione == "EMILIA-ROMAGNA" ~ "Emilia-Romagna",
      .default = str_replace(
        str_to_title(denominazione),
        "Nell'emilia",
        "nell'Emilia"
      )
    ),
    quota_disp = pct_dispersione / 100,
    quota_ecc = pct_eccellenze / 100
  )

# Atteso: 11 territori (9 province + ER + Italia), anni 2017-2024 senza 2019
count(invalsi, territorio)
sort(unique(invalsi$anno_inizio))

# 2. Trend della dispersione implicita, PR vs ER vs Italia -----------------
# solo dal 2020/21: prima c'è il buco del 2019/20 (prove non svolte) e la rottura di serie
# (fino al 2018/19 solo le scuole che autorizzavano la pubblicazione nel RAV)
disp_trend_prep <- invalsi |>
  filter(
    aggregazione == "Totale",
    territorio %in% TERRITORI_3,
    anno_inizio >= ANNO_TREND_PRIMO
  ) |>
  select(territorio, grado_lbl, anno_inizio, quota_disp) |>
  mutate(
    territorio_display = f_territorio_display(territorio),
    # testi calcolati qui e non dentro aes(): aes() li valuta al render della pagina,
    # dove lab_pct() e le altre funzioni di questo script non esistono
    tooltip = glue(
      "{territorio_display}, {grado_lbl} {f_lab_as(anno_inizio)}: {lab_pct(quota_disp)}"
    )
  )

disp_trend_prep

# un grafico per grado: la misura è la stessa, ma INVALSI la chiama "rischio di
# dispersione implicita" in III media e "dispersione implicita" in V superiore
f_plot_disp_trend <- function(grado_sel, titolo, soglia_inglese) {
  ggplot(
    filter(disp_trend_prep, grado_lbl == grado_sel),
    aes(
      x = anno_inizio,
      y = quota_disp,
      color = territorio_display,
      group = territorio_display
    )
  ) +
    geom_line_interactive(
      aes(tooltip = territorio_display, data_id = territorio_display),
      linewidth = rel(1.2)
    ) +
    geom_point_interactive(
      aes(tooltip = tooltip, data_id = territorio_display),
      size = 1.8
    ) +
    scale_x_continuous(
      breaks = ANNO_TREND_PRIMO:ANNO_ULTIMO,
      labels = f_lab_as(ANNO_TREND_PRIMO:ANNO_ULTIMO)
    ) +
    # stessa scala dei gemelli plot_ritardo_classi_sec*_pr_er (modulo scuola_abband_neet)
    scale_y_continuous(labels = lab_pct0, limits = c(0, 0.25)) +
    scale_color_manual(values = COL_TERRITORI) +
    f_theme_sito_trend() +
    labs(
      title = str_wrap(
        glue(
          "{titolo} (a.s. {f_lab_as(ANNO_TREND_PRIMO)}-{f_lab_as(ANNO_ULTIMO)})"
        ),
        55
      ),
      subtitle = glue(
        "Indicatore: % di studenti di {grado_sel} con livelli bassi sia in italiano sia in matematica e inglese sotto il livello {soglia_inglese}, sugli studenti con tutte le prove valide. Serie dal 2020/21: gli anni precedenti non sono confrontabili"
      ),
      caption = CAP_INVALSI,
      x = "",
      y = ""
    )
}

plot_disp_trend_sec1_pr_er <- f_plot_disp_trend(
  "III media",
  "III media: rischio di dispersione implicita",
  "A2"
)
plot_disp_trend_sec2_pr_er <- f_plot_disp_trend(
  "V superiore",
  "V superiore: dispersione implicita",
  "B1"
)

plot_disp_trend_sec1_pr_er
plot_disp_trend_sec2_pr_er

# 3. Province ER nell'ultimo anno ------------------------------------------
disp_prov_prep <- invalsi |>
  filter(aggregazione == "Totale", anno_inizio == ANNO_ULTIMO) |>
  select(territorio, grado_lbl, quota_disp) |>
  mutate(territorio_display = f_territorio_display(territorio))

# ordine delle barre: valore in III media
ordine_prov <- disp_prov_prep |>
  filter(grado_lbl == "III media") |>
  arrange(quota_disp) |>
  pull(territorio)

disp_prov_prep <- disp_prov_prep |>
  mutate(
    territorio = factor(territorio, levels = ordine_prov),
    # testi pronti (v. nota nel trend: niente funzioni locali dentro aes())
    etichetta = lab_pct(quota_disp),
    tooltip = glue("{territorio}, {grado_lbl}: {etichetta}")
  )

disp_prov_prep

# un grafico per grado (v. trend); ogni grado ordinato sul proprio valore
f_plot_disp_prov <- function(grado_sel, titolo) {
  dati <- disp_prov_prep |>
    filter(grado_lbl == grado_sel) |>
    mutate(territorio = reorder(as.character(territorio), quota_disp))

  ggplot(dati, aes(x = quota_disp, y = territorio, fill = territorio_display)) +
    geom_col_interactive(
      aes(tooltip = tooltip, data_id = territorio),
      width = 0.75
    ) +
    geom_text(aes(label = etichetta), hjust = -0.15, size = 3.5) +
    # breaks_pretty: con i default la V sup. avrebbe tacche a 2,5% e 7,5%, arrotondate male
    scale_x_continuous(
      labels = lab_pct0,
      breaks = breaks_pretty(n = 4),
      expand = expansion(mult = c(0, 0.2))
    ) +
    scale_fill_manual(values = COL_TERRITORI) +
    f_theme_sito() +
    theme(legend.position = "none") +
    labs(
      title = str_wrap(
        glue("{titolo} per provincia (a.s. {f_lab_as(ANNO_ULTIMO)})"),
        55
      ),
      subtitle = glue(
        "Indicatore: % di studenti di {grado_sel} senza le competenze di base nelle tre prove, sugli studenti con tutte le prove valide. Senza margine d'errore: scarti di 1-2 punti non vanno letti come differenze"
      ),
      caption = CAP_INVALSI,
      x = "",
      y = ""
    )
}

plot_disp_prov_sec1_er <- f_plot_disp_prov(
  "III media",
  "III media: rischio di dispersione implicita"
)
plot_disp_prov_sec2_er <- f_plot_disp_prov(
  "V superiore",
  "V superiore: dispersione implicita"
)

plot_disp_prov_sec1_er
plot_disp_prov_sec2_er

# 4. III media per origine: dispersione ed eccellenze -----------------------
# solo III media: alla V superiore arriva un gruppo selezionato (chi è uscito prima non c'è)
origine_prep <- invalsi |>
  filter(
    grado == 8,
    anno_inizio == ANNO_ULTIMO,
    territorio %in% TERRITORI_3,
    aggregazione %in% names(ORIGINE_LBL)
  ) |>
  select(territorio, aggregazione, quota_disp, quota_ecc) |>
  pivot_longer(
    c(quota_disp, quota_ecc),
    names_to = "misura",
    values_to = "quota"
  ) |>
  mutate(
    misura = factor(
      if_else(
        misura == "quota_disp",
        "Rischio di dispersione implicita",
        "Eccellenze"
      ),
      levels = c("Rischio di dispersione implicita", "Eccellenze")
    ),
    origine = factor(ORIGINE_LBL[aggregazione], levels = rev(ORIGINE_LBL)),
    # ordine inverso: con y ribaltata Parma finisce in cima a ogni gruppo
    territorio_display = factor(territorio, levels = rev(TERRITORI_3)),
    # testi pronti (v. nota nel trend: niente funzioni locali dentro aes())
    etichetta = lab_pct0(quota),
    tooltip = glue(
      "{territorio}, {origine}, {str_to_lower(misura)}: {lab_pct(quota)}"
    ),
    id = paste(territorio, origine, misura)
  )

origine_prep

# group esplicito: altrimenti il data_id (discreto) entra nel raggruppamento e il dodge
# segue l'ordine alfabetico; orientation = "y" perché le barre sono orizzontali
plot_disp_origine_pr_er <- ggplot(
  origine_prep,
  aes(
    x = quota,
    y = origine,
    fill = territorio_display,
    group = territorio_display
  )
) +
  geom_col_interactive(
    aes(tooltip = tooltip, data_id = id, group = territorio_display),
    position = position_dodge(width = 0.8, orientation = "y"),
    width = 0.75
  ) +
  geom_text(
    aes(label = etichetta),
    position = position_dodge(width = 0.8, orientation = "y"),
    hjust = -0.15,
    size = 3.2
  ) +
  facet_wrap(~misura) +
  scale_x_continuous(labels = lab_pct0, expand = expansion(mult = c(0, 0.15))) +
  scale_y_discrete(labels = label_wrap(18)) +
  scale_fill_manual(values = COL_TERRITORI, breaks = TERRITORI_3) +
  f_theme_sito() +
  theme(panel.spacing.x = unit(2, "lines")) +
  labs(
    title = str_wrap(
      glue(
        "III media: rischio di dispersione implicita ed eccellenze per origine (a.s. {f_lab_as(ANNO_ULTIMO)})"
      ),
      55
    ),
    subtitle = "Indicatore: % di studenti di III media a rischio di dispersione implicita (competenze di base mancanti in tutte e tre le prove) e % di eccellenti (livelli alti in tutte e tre), sugli studenti con tutte le prove valide, per luogo di nascita proprio e dei genitori",
    caption = CAP_INVALSI,
    x = "",
    y = ""
  )

plot_disp_origine_pr_er

# 5. Tabella per genere, PR/ER/IT, due gradi --------------------------------
disp_genere_prep <- invalsi |>
  filter(
    anno_inizio == ANNO_ULTIMO,
    territorio %in% TERRITORI_3,
    aggregazione %in% c("Totale", "Maschio", "Femmina")
  ) |>
  mutate(
    colonna = paste(
      grado,
      recode(aggregazione, Maschio = "Maschi", Femmina = "Femmine"),
      sep = "_"
    ),
    territorio = factor(territorio, levels = TERRITORI_3)
  ) |>
  select(territorio, colonna, pct_dispersione) |>
  pivot_wider(names_from = colonna, values_from = pct_dispersione) |>
  arrange(territorio) |>
  mutate(territorio = as.character(territorio)) |>
  # ordine esplicito: add_header_row unisce le celle per posizione
  select(
    territorio,
    `8_Totale`,
    `8_Maschi`,
    `8_Femmine`,
    `13_Totale`,
    `13_Maschi`,
    `13_Femmine`
  )

disp_genere_prep

disp_genere_tab_ft <- disp_genere_prep |>
  f_ft() |>
  set_header_labels(
    territorio = "",
    `8_Totale` = "Totale",
    `8_Maschi` = "Maschi",
    `8_Femmine` = "Femmine",
    `13_Totale` = "Totale",
    `13_Maschi` = "Maschi",
    `13_Femmine` = "Femmine"
  ) |>
  add_header_row(
    values = c(
      "",
      "III media: rischio di dispersione implicita",
      "V superiore: dispersione implicita"
    ),
    colwidths = c(1, 3, 3)
  ) |>
  align(align = "center", part = "header") |>
  bold(j = c("8_Totale", "13_Totale"), part = "body") |>
  f_ft_titolo_note(
    titolo = glue(
      "Studenti senza le competenze di base per genere, a.s. {f_lab_as(ANNO_ULTIMO)} (%)"
    ),
    note = c(
      glue("Fonte: {FONTE_INVALSI}."),
      "% di studenti senza le competenze di base in italiano, matematica e inglese, sugli studenti con tutte le prove valide."
    )
  )

disp_genere_tab_ft

# 6. Tabella per indirizzo, V superiore, ER e Italia -------------------------
# il dettaglio per indirizzo non esiste per provincia
disp_indirizzo_prep <- invalsi |>
  filter(
    grado == 13,
    anno_inizio == ANNO_ULTIMO,
    territorio %in% c("Emilia-Romagna", "Italia"),
    str_detect(aggregazione, "^(Liceo|Istituto)")
  ) |>
  mutate(
    # "Istituto Tecnico - Settore Economico" -> "Tecnico, economico" (tabella più stretta)
    indirizzo = str_remove(aggregazione, "_.*$") |>
      str_remove("^Istituto ") |>
      str_replace(" - Settore ", ", ") |>
      str_to_sentence(),
    sotto = coalesce(str_extract(aggregazione, "(?<=_).*$"), "Totale")
  ) |>
  filter(
    sotto %in% c("Totale", "Maschio", "Femmina"),
    territorio == "Emilia-Romagna" | sotto == "Totale"
  ) |>
  mutate(
    colonna = paste(
      territorio,
      recode(sotto, Maschio = "Maschi", Femmina = "Femmine"),
      sep = "_"
    )
  ) |>
  select(indirizzo, colonna, pct_dispersione) |>
  pivot_wider(names_from = colonna, values_from = pct_dispersione) |>
  arrange(desc(`Emilia-Romagna_Totale`)) |>
  select(
    indirizzo,
    `Emilia-Romagna_Totale`,
    `Emilia-Romagna_Maschi`,
    `Emilia-Romagna_Femmine`,
    Italia_Totale
  )

disp_indirizzo_prep

righe_prof <- which(str_detect(disp_indirizzo_prep$indirizzo, "Professionale"))

disp_indirizzo_tab_ft <- disp_indirizzo_prep |>
  f_ft() |>
  set_header_labels(
    indirizzo = "Indirizzo",
    `Emilia-Romagna_Totale` = "Totale",
    `Emilia-Romagna_Maschi` = "Maschi",
    `Emilia-Romagna_Femmine` = "Femmine",
    Italia_Totale = "Totale"
  ) |>
  add_header_row(
    values = c("", "Emilia-Romagna", "Italia"),
    colwidths = c(1, 3, 1)
  ) |>
  align(align = "center", part = "header") |>
  bg(i = righe_prof, bg = seq_factor_red[2], part = "body") |>
  f_ft_titolo_note(
    titolo = glue(
      "Dispersione implicita alla V superiore per indirizzo, a.s. {f_lab_as(ANNO_ULTIMO)} (%)"
    ),
    note = c(
      glue("Fonte: {FONTE_INVALSI}."),
      "% di diplomandi senza le competenze di base in italiano, matematica e inglese, sugli studenti con tutte le prove valide. Il dettaglio per indirizzo non è disponibile per provincia.",
      "In rosso chiaro: istituti professionali."
    )
  )

disp_indirizzo_tab_ft

# 7. Salva (rds per il sito + png; nome file = oggetto) --------------------
for (nome in c(
  "plot_disp_trend_sec1_pr_er",
  "plot_disp_trend_sec2_pr_er",
  "plot_disp_prov_sec1_er",
  "plot_disp_prov_sec2_er"
)) {
  f_salva_plot(get(nome), nome, dir_out = dir_mod, height = 6)
}
f_salva_plot(
  plot_disp_origine_pr_er,
  "plot_disp_origine_pr_er",
  dir_out = dir_mod,
  height = 6
)

# tabelle: solo rds (i dati per i bottoni sono il csv dell'oggetto di 01_dati.R)
saveRDS(disp_genere_tab_ft, fs::path(dir_mod, "disp_genere_tab_ft.rds"))
saveRDS(disp_indirizzo_tab_ft, fs::path(dir_mod, "disp_indirizzo_tab_ft.rds"))
