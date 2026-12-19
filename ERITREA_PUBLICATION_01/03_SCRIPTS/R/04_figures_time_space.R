# =============================================================================
# 04_figures_time_space.R — first two figures + the "historical-only" table
# Project: ERITREA_PUBLICATION_01
#
# FIGURE 1 (RQ2): How many records were made in each decade, per taxonomic group?
#   One small panel per group, same colour everywhere. "Free y-axis" because
#   birds have far more records than reptiles; compare SHAPES, not heights.
# FIGURE 2 (RQ3): Where are the land records? Eritrea cut into 0.5-degree grid
#   squares (about 55 x 55 km). Colour = number of records (left) and number of
#   species (right). Grey squares = nobody has recorded anything there in GBIF.
#   Colour uses a LOG scale: 1, 10, 100, 1000 are equally spaced, otherwise the
#   Asmara square would make every other square look empty.
# TABLE 1 (RQ2): For each group, how many species were recorded before 1991,
#   and how many of those have NOT been recorded since ("historical-only").
#
# INPUT : 02_DATA/processed/occ_species_core_realm.csv, occ_spatial_land.csv
#         02_DATA/external_data/eritrea_adm0.gpkg
# OUTPUT: 05_RESULTS/figures/fig1_records_per_decade.(png|pdf)
#         05_RESULTS/figures/fig2_grid_records_species.(png|pdf)
#         05_RESULTS/tables/table1_historical_only_by_group.csv
#         05_RESULTS/tables/grid_cells_0.5deg.csv
# =============================================================================

needed <- c("data.table", "sf", "ggplot2", "scales", "patchwork", "here")
missing <- needed[!needed %in% rownames(installed.packages())]
if (length(missing) > 0) install.packages(missing, type = "binary")
suppressPackageStartupMessages({
  library(data.table); library(sf); library(ggplot2); library(scales); library(patchwork); library(here)
})
sf_use_s2(FALSE)

proc_dir <- here("02_DATA", "processed")
fig_dir  <- here("05_RESULTS", "figures")
tab_dir  <- here("05_RESULTS", "tables")
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

# Colours (validated reference palette; see 08_DOCUMENTATION) -------------------
INK <- "#191919"; INK2 <- "#666666"; GRID <- "#e6e6e6"; EMPTY <- "#e5e5e5"
BAR <- "#257de0"
SEQ <- c("#cce3fd", "#84b9f3", "#338ced", "#1b64be", "#0e3d7e")  # blue, light -> dark

theme_pub <- theme_minimal(base_size = 9) +
  theme(text = element_text(colour = INK), axis.text = element_text(colour = INK2),
        panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(),
        panel.grid.major.y = element_line(colour = GRID, linewidth = 0.3),
        strip.text = element_text(face = "bold", hjust = 0, colour = INK),
        plot.title = element_text(face = "bold", size = 10),
        plot.caption = element_text(colour = INK2, hjust = 0, size = 7))

# ---- Taxonomic groups used throughout the paper ---------------------------------
assign_group <- function(dt) {
  dt[, group := fcase(
    class == "Aves", "Birds",
    class == "Mammalia", "Mammals",
    class %in% c("Reptilia", "Squamata", "Testudines", "Crocodylia"), "Reptiles",
    class == "Amphibia", "Amphibians",
    class %in% c("Actinopterygii", "Teleostei", "Elasmobranchii", "Chondrichthyes", "Holocephali"), "Fishes",
    class == "Insecta", "Insects",
    phylum == "Arthropoda", "Other arthropods",
    phylum == "Mollusca", "Molluscs",
    phylum == "Tracheophyta", "Vascular plants",
    kingdom == "Plantae", "Algae & bryophytes",
    kingdom == "Fungi", "Fungi",
    default = "Other animals")]
  dt
}
group_order <- c("Birds", "Vascular plants", "Insects", "Molluscs", "Fishes", "Mammals",
                 "Reptiles", "Amphibians", "Other arthropods", "Other animals",
                 "Algae & bryophytes", "Fungi")

core <- assign_group(fread(file.path(proc_dir, "occ_species_core_realm.csv")))
land <- assign_group(fread(file.path(proc_dir, "occ_spatial_land.csv")))

# ---- TABLE 1: historical-only species by group ---------------------------------
hist_sp <- core[!is.na(year), .(old = any(year <= 1990), recent = any(year >= 1991)),
                by = .(group, species)]
table1 <- hist_sp[, .(species_with_dated_records = .N,
                      species_recorded_before_1991 = sum(old),
                      historical_only = sum(old & !recent)), by = group]
table1[, pct_historical_only := round(100 * historical_only / species_recorded_before_1991, 1)]
table1 <- rbind(table1, hist_sp[, .(group = "ALL GROUPS", species_with_dated_records = .N,
                      species_recorded_before_1991 = sum(old), historical_only = sum(old & !recent),
                      pct_historical_only = round(100 * sum(old & !recent) / sum(old), 1))])
table1[, group := factor(group, levels = c(group_order, "ALL GROUPS"))]
setorder(table1, group)
fwrite(table1, file.path(tab_dir, "table1_historical_only_by_group.csv"))

# ---- FIGURE 1: records per decade, small multiples -----------------------------
dec <- core[!is.na(year), .(records = .N), by = .(group, decade = 10L * (year %/% 10L))]
top_groups <- c("Birds", "Vascular plants", "Insects", "Molluscs",
                "Fishes", "Mammals", "Reptiles", "Amphibians")   # the 8 groups of the paper
dec <- dec[group %in% top_groups]
dec[, group := factor(group, levels = intersect(group_order, top_groups))]
n_noyear <- core[is.na(year), .N]

fig1 <- ggplot(dec, aes(decade, records)) +
  geom_col(fill = BAR, width = 7) +
  geom_vline(xintercept = 1990, colour = INK2, linewidth = 0.3, linetype = "dashed") +
  facet_wrap(~ group, ncol = 2, scales = "free_y") +
  scale_x_continuous(breaks = seq(1800, 2020, 40), limits = c(1795, 2030)) +
  scale_y_continuous(labels = label_comma(), expand = expansion(mult = c(0, 0.08))) +
  labs(x = "Decade of collection or observation", y = "Records",
       caption = paste0("Wild, species-level GBIF records (doi:10.15468/dl.w85pdy). ",
                        format(n_noyear, big.mark = ","), " records without a year are not shown.\n",
                        "Dashed line: 1990. Y-axes differ between panels.")) +
  theme_pub
ggsave(file.path(fig_dir, "fig1_records_per_decade.png"), fig1, width = 16, height = 18, units = "cm", dpi = 300, bg = "white")
ggsave(file.path(fig_dir, "fig1_records_per_decade.pdf"), fig1, width = 16, height = 18, units = "cm", bg = "white")

# ---- FIGURE 2: 0.5-degree grid ---------------------------------------------------
eritrea <- st_read(here("02_DATA", "external_data", "eritrea_adm0.gpkg"), quiet = TRUE)
grid <- st_make_grid(eritrea, cellsize = 0.5, offset = c(36, 12), what = "polygons")
grid <- st_sf(cell_id = seq_along(grid), geometry = grid)
grid <- grid[lengths(st_intersects(grid, eritrea)) > 0, ]          # cells touching Eritrea

pts <- st_as_sf(land, coords = c("decimalLongitude", "decimalLatitude"), crs = 4326)
pts$cell_id <- grid$cell_id[as.integer(sapply(st_intersects(pts, grid), function(i) if (length(i)) i[1] else NA))]
cell_stats <- as.data.table(st_drop_geometry(pts))[!is.na(cell_id),
                .(records = .N, species = uniqueN(species)), by = cell_id]
grid <- merge(grid, cell_stats, by = "cell_id", all.x = TRUE)
grid$records[is.na(grid$records)] <- 0
grid$species[is.na(grid$species)] <- 0
grid_c <- st_intersection(grid, st_union(eritrea))                # clip display to land

cs <- as.data.table(st_drop_geometry(grid))
setorder(cs, -records)
n_cells <- nrow(cs)
top5pct <- ceiling(0.05 * n_cells)
summary_txt <- sprintf("%d cells touch Eritrea; %d (%.0f%%) have no land records; the top %d cells (5%%) hold %.0f%% of records.",
                       n_cells, sum(cs$records == 0), 100 * mean(cs$records == 0), top5pct,
                       100 * sum(cs$records[1:top5pct]) / sum(cs$records))
fwrite(cs, file.path(tab_dir, "grid_cells_0.5deg.csv"))

map_panel <- function(var, title) {
  ggplot() +
    geom_sf(data = grid_c[grid_c[[var]] == 0, ], fill = EMPTY, colour = "white", linewidth = 0.25) +
    geom_sf(data = grid_c[grid_c[[var]] > 0, ], aes(fill = .data[[var]]), colour = "white", linewidth = 0.25) +
    geom_sf(data = eritrea, fill = NA, colour = INK2, linewidth = 0.3) +
    scale_fill_gradientn(colours = SEQ, trans = "log10", labels = label_comma(), name = NULL) +
    labs(title = title) +
    theme_void(base_size = 9) +
    theme(plot.title = element_text(face = "bold", size = 10, colour = INK),
          legend.position = "bottom", legend.key.width = unit(1.2, "cm"), legend.key.height = unit(0.25, "cm"),
          legend.text = element_text(colour = INK2))
}
fig2 <- (map_panel("records", "a  Records per cell") | map_panel("species", "b  Species per cell")) +
  plot_annotation(caption = paste0("Land and freshwater records after cleaning (",
                                   format(nrow(land), big.mark = ","), " records). 0.5-degree cells; grey = no records; log colour scale.\n",
                                   summary_txt),
                  theme = theme(plot.caption = element_text(colour = INK2, hjust = 0, size = 7)))
ggsave(file.path(fig_dir, "fig2_grid_records_species.png"), fig2, width = 17, height = 11, units = "cm", dpi = 300, bg = "white")
ggsave(file.path(fig_dir, "fig2_grid_records_species.pdf"), fig2, width = 17, height = 11, units = "cm", bg = "white")

cat("\n================ FIGURES & TABLE 1 ================\n")
print(table1)
cat("\n", summary_txt, "\n")
cat("Figures saved in 05_RESULTS/figures\n")
