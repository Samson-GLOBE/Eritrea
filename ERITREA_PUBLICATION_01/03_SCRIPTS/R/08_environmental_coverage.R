# =============================================================================
# 08_environmental_coverage.R — RQ3: which environments have been sampled?
# Project: ERITREA_PUBLICATION_01
#
# WHY (plain language)
#   The map (Figure 2) shows WHERE records are. This script asks WHAT KIND OF
#   PLACES those are. Example: if 30% of Eritrea lies below 500 m but only 5%
#   of records come from there, the hot lowlands are under-sampled, whatever
#   the map looks like.
#
# PART A — environmental coverage
#   For every ~1 km cell of Eritrea we read elevation and climate. We then
#   compare (i) the share of Eritrea's AREA in each elevation/rainfall band
#   with (ii) the share of SAMPLED cells (cells with >= 1 land record) in that
#   band. Sampling ratio = sampled share / area share:
#       1 = sampled in proportion to its area, > 1 over-sampled, < 1 under-sampled
#   We count sampled CELLS, not records, so one very busy site (e.g. a garden
#   in Asmara with 500 bird records) cannot dominate the result.
#   A Kolmogorov-Smirnov test asks whether sampled cells differ from the whole
#   country in elevation, temperature and rainfall (D = 0 no difference, 1 maximal).
#
# PART B — accessibility bias (sampbias; Zizka et al. 2021, Ecography)
#   Estimates how fast sampling rate drops with distance from roads, cities,
#   airports and rivers (Natural Earth layers). Bayesian model; takes a few minutes.
#
# INPUT : 02_DATA/processed/occ_spatial_land.csv, eritrea_adm0.gpkg
# DATA  : WorldClim 2.1 bioclim (30 arc-seconds) and SRTM-based elevation via
#         the geodata package (downloaded once to 02_DATA/external_data/env)
# OUTPUT: 05_RESULTS/tables/table3_environmental_coverage.csv
#         05_RESULTS/tables/table3b_ks_tests.csv
#         05_RESULTS/tables/table4_sampbias_summary.csv
#         05_RESULTS/figures/fig3_environmental_coverage.(png|pdf)
#         05_RESULTS/figures/fig4_accessibility_bias.(png|pdf)
# =============================================================================

needed <- c("data.table", "sf", "terra", "geodata", "sampbias", "ggplot2", "scales", "patchwork", "here")
missing <- needed[!needed %in% rownames(installed.packages())]
if (length(missing) > 0) install.packages(missing, type = "binary")
suppressPackageStartupMessages({
  library(data.table); library(sf); library(terra); library(geodata); library(sampbias)
  library(ggplot2); library(scales); library(patchwork); library(here)
})
sf_use_s2(FALSE)
set.seed(2026)   # sampbias is a stochastic (MCMC) model: fixed seed = same result each run

env_dir <- here("02_DATA", "external_data", "env")
tab_dir <- here("05_RESULTS", "tables")
fig_dir <- here("05_RESULTS", "figures")
dir.create(env_dir, showWarnings = FALSE, recursive = TRUE)

eritrea <- vect(st_read(here("02_DATA", "external_data", "eritrea_adm0.gpkg"), quiet = TRUE))
land <- fread(here("02_DATA", "processed", "occ_spatial_land.csv"))

# ---- 1. Environmental layers (downloaded once) ---------------------------------
elev <- elevation_30s(country = "ERI", path = env_dir)                 # metres
bio  <- worldclim_country(country = "ERI", var = "bio", path = env_dir) # 19 layers
bio  <- crop(bio, elev)
env  <- c(elev, bio[[1]], bio[[12]])
names(env) <- c("elevation_m", "mean_temp_C", "annual_precip_mm")
env  <- mask(crop(env, eritrea), eritrea)

# ---- 2. Landscape vs sampled cells ---------------------------------------------
all_cells <- as.data.table(as.data.frame(env, cells = TRUE, na.rm = TRUE))
pts <- vect(land[, .(decimalLongitude, decimalLatitude)], geom = c("decimalLongitude", "decimalLatitude"), crs = "EPSG:4326")
rec_cells <- cells(env, pts)[, "cell"]
rec_cells <- rec_cells[!is.na(rec_cells)]
cell_n <- data.table(cell = rec_cells)[, .(n_records = .N), by = cell]
all_cells <- merge(all_cells, cell_n, by = "cell", all.x = TRUE)
all_cells[is.na(n_records), n_records := 0L]
all_cells[, sampled := n_records > 0]
message("Land cells: ", nrow(all_cells), "; sampled: ", sum(all_cells$sampled),
        " (", round(100 * mean(all_cells$sampled), 2), "%)")

bands <- list(
  elevation_m      = list(breaks = c(-Inf, 500, 1000, 1500, 2000, 2500, Inf),
                          labels = c("<500", "500-1000", "1000-1500", "1500-2000", "2000-2500", ">2500"),
                          title = "Elevation (m)"),
  annual_precip_mm = list(breaks = c(-Inf, 100, 200, 400, 600, Inf),
                          labels = c("<100", "100-200", "200-400", "400-600", ">600"),
                          title = "Annual rainfall (mm)"),
  mean_temp_C      = list(breaks = c(-Inf, 18, 22, 26, 30, Inf),
                          labels = c("<18", "18-22", "22-26", "26-30", ">30"),
                          title = "Mean annual temperature (\u00b0C)"))

tab3 <- rbindlist(lapply(names(bands), function(v) {
  b <- bands[[v]]
  all_cells[, band := cut(get(v), b$breaks, b$labels, right = FALSE)]
  out <- all_cells[, .(area_cells = .N, sampled_cells = sum(sampled), records = sum(n_records)), by = band]
  out[, `:=`(variable = b$title,
             pct_area = round(100 * area_cells / sum(area_cells), 1),
             pct_sampled_cells = round(100 * sampled_cells / sum(sampled_cells), 1),
             pct_records = round(100 * records / sum(records), 1))]
  out[, sampling_ratio := round(pct_sampled_cells / pct_area, 2)]
  setorder(out, band)
  out[, .(variable, band, area_cells, pct_area, sampled_cells, pct_sampled_cells, records, pct_records, sampling_ratio)]
}))
fwrite(tab3, file.path(tab_dir, "table3_environmental_coverage.csv"))

ks <- rbindlist(lapply(names(bands), function(v) {
  t <- suppressWarnings(ks.test(all_cells[sampled == TRUE, get(v)], all_cells[, get(v)]))
  data.table(variable = bands[[v]]$title,
             median_all = round(median(all_cells[, get(v)]), 1),
             median_sampled = round(median(all_cells[sampled == TRUE, get(v)]), 1),
             KS_D = round(unname(t$statistic), 3), p_value = signif(t$p.value, 3))
}))
fwrite(ks, file.path(tab_dir, "table3b_ks_tests.csv"))

# ---- 3. Figure 3: area share vs sampled share per band --------------------------
INK <- "#191919"; INK2 <- "#666666"; GRID <- "#e6e6e6"
COLS <- c("Share of Eritrea's area" = "#257de0", "Share of sampled cells" = "#f47230")
long <- melt(tab3, id.vars = c("variable", "band"), measure.vars = c("pct_area", "pct_sampled_cells"),
             variable.name = "what", value.name = "pct")
long[, what := factor(fifelse(what == "pct_area", "Share of Eritrea's area", "Share of sampled cells"),
                      levels = names(COLS))]
panel <- function(vtitle, lab) {
  d <- long[variable == vtitle]
  d[, band := factor(band, levels = levels(tab3[variable == vtitle, band]))]
  r <- tab3[variable == vtitle]
  ggplot(d, aes(band, pct, fill = what)) +
    geom_col(position = position_dodge(width = 0.8), width = 0.75) +
    geom_text(data = r, aes(band, pmax(pct_area, pct_sampled_cells) + 2.5,
                            label = paste0("\u00d7", sampling_ratio)), inherit.aes = FALSE,
              size = 2.6, colour = INK2) +
    scale_fill_manual(values = COLS, name = NULL) +
    scale_y_continuous(labels = function(x) paste0(x, "%"), expand = expansion(mult = c(0, 0.12))) +
    labs(x = vtitle, y = NULL, title = lab) +
    theme_minimal(base_size = 9) +
    theme(text = element_text(colour = INK), axis.text = element_text(colour = INK2),
          panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(),
          panel.grid.major.y = element_line(colour = GRID, linewidth = 0.3),
          plot.title = element_text(face = "bold", size = 10), legend.position = "top")
}
fig3 <- (panel(bands$elevation_m$title, "a") / panel(bands$annual_precip_mm$title, "b") /
           panel(bands$mean_temp_C$title, "c")) +
  plot_layout(guides = "collect") &
  theme(legend.position = "top")
fig3 <- fig3 + plot_annotation(caption = paste0(
  "~1 km cells (30 arc-seconds); sampled = at least one cleaned land record (n = ",
  format(sum(all_cells$sampled), big.mark = ","), " of ", format(nrow(all_cells), big.mark = ","),
  " cells).\nNumbers above bars: sampling ratio (sampled share / area share; 1 = proportional).\n",
  "Elevation: SRTM via WorldClim/geodata; climate: WorldClim 2.1 (1970-2000)."),
  theme = theme(plot.caption = element_text(colour = INK2, hjust = 0, size = 7)))
ggsave(file.path(fig_dir, "fig3_environmental_coverage.png"), fig3, width = 16, height = 20, units = "cm", dpi = 300, bg = "white")
ggsave(file.path(fig_dir, "fig3_environmental_coverage.pdf"), fig3, width = 16, height = 20, units = "cm", bg = "white")

# ---- 4. PART B: sampbias ----------------------------------------------------------
message("Running sampbias (Bayesian model, a few minutes)...")
sb_in <- as.data.frame(land[, .(species, decimalLongitude, decimalLatitude)])
sb <- calculate_bias(x = sb_in, res = 0.05, restrict_sample = st_as_sf(eritrea), terrestrial = TRUE,
                     mcmc_iterations = 1e5, mcmc_burnin = 2e4, verbose = FALSE)
sb_sum <- summary(sb)
capture.output(print(sb_sum), file = file.path(tab_dir, "table4_sampbias_summary.txt"))
post <- as.data.table(sb$bias_estimate)
w_cols <- grep("^w_", names(post), value = TRUE)
tab4 <- rbindlist(lapply(w_cols, function(w) data.table(
  bias_factor = sub("^w_", "", w), posterior_mean_w = round(mean(post[[w]]), 4),
  ci95_low = round(quantile(post[[w]], 0.025), 4), ci95_high = round(quantile(post[[w]], 0.975), 4))))
fwrite(tab4, file.path(tab_dir, "table4_sampbias_summary.csv"))
# Publication figure: (a) posterior weights with 95% intervals; (b) predicted
# relative sampling rate vs distance, rate(d) = exp(-w * d), d in km
# (sampbias rescales distances by 1000, i.e. metres -> km).
FAC_COL <- c(roads = "#257de0", cities = "#f47230", airports = "#00b894", waterbodies = "#f2a600")
tab4[, bias_factor := factor(bias_factor, levels = tab4[order(posterior_mean_w), bias_factor])]
tab4[, halving_km := round(log(2) / posterior_mean_w, 1)]
pa <- ggplot(tab4, aes(posterior_mean_w, bias_factor, colour = bias_factor)) +
  geom_errorbarh(aes(xmin = ci95_low, xmax = ci95_high), height = 0.25, linewidth = 0.6) +
  geom_point(size = 2.4) +
  scale_colour_manual(values = FAC_COL, guide = "none") +
  labs(x = "Posterior weight w (per km)", y = NULL, title = "a") +
  theme_minimal(base_size = 9) +
  theme(text = element_text(colour = INK), axis.text = element_text(colour = INK2),
        panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 10))
curves <- tab4[, .(d = seq(0, 60, by = 0.5)), by = .(bias_factor, posterior_mean_w)]
curves[, rel_rate := exp(-posterior_mean_w * d)]
pb <- ggplot(curves, aes(d, rel_rate, colour = bias_factor)) +
  geom_line(linewidth = 0.8) +
  geom_text(data = curves[d == 60], aes(x = 61.5, label = bias_factor), hjust = 0, size = 2.8,
            colour = INK2, show.legend = FALSE) +
  scale_x_continuous(limits = c(0, 82), breaks = seq(0, 60, 20)) +
  scale_colour_manual(values = FAC_COL, guide = "none") +
  scale_y_continuous(labels = percent, limits = c(0, 1.05)) +
  labs(x = "Distance from feature (km)", y = "Relative sampling rate", title = "b") +
  theme_minimal(base_size = 9) +
  theme(text = element_text(colour = INK), axis.text = element_text(colour = INK2),
        panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 10))
figS <- (pa | pb) + plot_annotation(caption = paste0(
  "sampbias model (0.05-degree grid; Natural Earth roads, cities, airports, waterbodies).\n",
  "Relative rate = exp(-w d); distance at which the rate halves: roads ",
  tab4[bias_factor == "roads", halving_km], " km, cities ", tab4[bias_factor == "cities", halving_km], " km."),
  theme = theme(plot.caption = element_text(colour = INK2, hjust = 0, size = 7)))
ggsave(file.path(fig_dir, "fig4_accessibility_bias.png"), figS, width = 17, height = 8, units = "cm", dpi = 300, bg = "white")
ggsave(file.path(fig_dir, "fig4_accessibility_bias.pdf"), figS, width = 17, height = 8, units = "cm", bg = "white")
fwrite(tab4, file.path(tab_dir, "table4_sampbias_summary.csv"))

cat("\n================ ENVIRONMENTAL COVERAGE (RQ3) ================\n")
print(tab3[, .(variable, band, pct_area, pct_sampled_cells, pct_records, sampling_ratio)])
cat("\nKolmogorov-Smirnov: sampled cells vs all of Eritrea\n"); print(ks)
cat("\nsampbias: larger w = sampling drops faster with distance from that feature\n"); print(tab4)
