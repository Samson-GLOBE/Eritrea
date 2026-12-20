# =============================================================================
# 10_sensitivity.R — do the main results survive different reasonable choices?
# Project: ERITREA_PUBLICATION_01
#
# WHY (plain language)
#   Every cleaning rule is a choice (e.g. "drop records with location
#   uncertainty above 10 km"). A reviewer will ask: would the conclusions
#   change with a different choice? We re-run the key numbers under
#   alternatives. If they barely move, the result is robust.
#
# CHECKS
#   S1. Coordinate-uncertainty threshold: 5 km / 10 km (main) / 25 km / none
#   S2. Whole-degree (low-precision) coordinates removed
#   S3. Specimens only vs. human observations only (does the highland bias
#       come from one kind of data?)
#   S4. Grid size 1 degree instead of 0.5 degree (concentration of records)
#   S5. Historical-only cut-off year 1980 / 1990 (main) / 2000
#   S6. Historical-only among well-recorded species only (>= 5 records up to 1990)
#
# INPUT : occ_species_core_realm.csv, env rasters (script 08), boundary
# OUTPUT: 05_RESULTS/tables/tableS3_sensitivity.csv
# =============================================================================

suppressPackageStartupMessages({ library(data.table); library(sf); library(terra); library(geodata); library(here) })
source(here("03_SCRIPTS", "R", "helpers.R"))
sf_use_s2(FALSE)

core <- assign_group(fread(here("02_DATA", "processed", "occ_species_core_realm.csv"),
                           colClasses = list(character = c("gbifID", "speciesKey"))))
eritrea <- vect(st_read(here("02_DATA", "external_data", "eritrea_adm0.gpkg"), quiet = TRUE))
env_dir <- here("02_DATA", "external_data", "env")
elev <- elevation_30s(country = "ERI", path = env_dir)
bio  <- crop(worldclim_country(country = "ERI", var = "bio", path = env_dir), elev)
env  <- mask(crop(c(elev, bio[[1]], bio[[12]]), eritrea), eritrea)
names(env) <- c("elevation_m", "mean_temp_C", "annual_precip_mm")
allv <- as.data.table(as.data.frame(env, cells = TRUE, na.rm = TRUE))
pct_area_below1000 <- round(100 * mean(allv$elevation_m < 1000), 1)

# Pool of land records with usable coordinates BEFORE the uncertainty rule
pool <- core[!exclusion_reason %in% c("no_coordinates", "invalid_coordinates", "centroid_or_institution", "duplicate") &
             !is.na(dist_land_km) & dist_land_km <= 2 & realm != "marine"]

cell_metrics <- function(d, label) {
  pts <- vect(d[, .(decimalLongitude, decimalLatitude)], geom = c("decimalLongitude", "decimalLatitude"), crs = "EPSG:4326")
  cl <- intersect(unique(na.omit(cells(env, pts)[, "cell"])), allv$cell)   # only cells with env data
  s <- allv[cell %in% cl]
  ksd <- function(v) round(unname(suppressWarnings(ks.test(s[[v]], allv[[v]]))$statistic), 3)
  data.table(scenario = label, records = nrow(d), sampled_cells = length(cl),
             pct_sampled_cells_below_1000m = round(100 * mean(s$elevation_m < 1000), 1),
             pct_area_below_1000m = pct_area_below1000,
             KS_D_elevation = ksd("elevation_m"), KS_D_rainfall = ksd("annual_precip_mm"),
             KS_D_temperature = ksd("mean_temp_C"))
}
u <- pool$coordinateUncertaintyInMeters
lowprec <- pool$decimalLatitude == round(pool$decimalLatitude) & pool$decimalLongitude == round(pool$decimalLongitude)
s_env <- rbindlist(list(
  cell_metrics(pool[is.na(u) | u <= 5000],  "S1 uncertainty <= 5 km"),
  cell_metrics(pool[is.na(u) | u <= 10000], "S1 uncertainty <= 10 km (MAIN)"),
  cell_metrics(pool[is.na(u) | u <= 25000], "S1 uncertainty <= 25 km"),
  cell_metrics(pool,                         "S1 no uncertainty filter"),
  cell_metrics(pool[(is.na(u) | u <= 10000) & !lowprec], "S2 whole-degree coordinates removed"),
  cell_metrics(pool[(is.na(u) | u <= 10000) & basisOfRecord == "PRESERVED_SPECIMEN"], "S3 preserved specimens only"),
  cell_metrics(pool[(is.na(u) | u <= 10000) & basisOfRecord == "HUMAN_OBSERVATION"],  "S3 human observations only")
))

# S4: grid size and concentration (main land set)
land <- core[in_spatial_land == TRUE]
grid_metrics <- function(size) {
  g <- st_make_grid(st_as_sf(eritrea), cellsize = size, offset = c(36, 12))
  g <- st_sf(id = seq_along(g), geometry = g)
  g <- g[lengths(st_intersects(g, st_as_sf(eritrea))) > 0, ]
  p <- st_as_sf(land, coords = c("decimalLongitude", "decimalLatitude"), crs = 4326)
  idx <- sapply(st_intersects(p, g), function(i) if (length(i)) i[1] else NA)
  cnt <- tabulate(na.omit(idx), nbins = nrow(g))
  cnt <- sort(cnt, decreasing = TRUE); top <- ceiling(0.05 * length(cnt))
  data.table(scenario = paste0("S4 grid ", size, " degree"), cells = length(cnt),
             pct_cells_empty = round(100 * mean(cnt == 0), 1),
             pct_records_top5pct_cells = round(100 * sum(cnt[1:top]) / sum(cnt), 1))
}
s_grid <- rbindlist(lapply(c(0.5, 1), grid_metrics))

# S5: historical-only cut-off
hist_cut <- function(yr) {
  h <- core[!is.na(year), .(old = any(year <= yr), recent = any(year > yr)), by = species]
  data.table(scenario = paste0("S5 cut-off year ", yr), species_old = sum(h$old),
             historical_only = sum(h$old & !h$recent),
             pct_historical_only = round(100 * sum(h$old & !h$recent) / sum(h$old), 1))
}
s_hist <- rbindlist(lapply(c(1980, 1990, 2000), hist_cut))
# S6: are "historical-only" species just rare species with one record?
#     Repeat using only species with >= 5 dated records up to 1990.
h5 <- core[!is.na(year), .(n_old = sum(year <= 1990), recent = any(year > 1990)), by = .(species, group)]
s_hist <- rbind(s_hist, data.table(scenario = "S6 species with >= 5 records up to 1990",
  species_old = h5[n_old >= 5, .N], historical_only = h5[n_old >= 5 & !recent, .N],
  pct_historical_only = round(100 * h5[n_old >= 5 & !recent, .N] / h5[n_old >= 5, .N], 1)))
s6g <- h5[n_old >= 5, .(species_old = .N, historical_only = sum(!recent)), by = group]
s6g[, pct_historical_only := round(100 * historical_only / species_old, 1)]
fwrite(s6g[order(-species_old)], here("05_RESULTS", "tables", "tableS3b_historical_only_min5records.csv"))

out <- rbindlist(list(s_env, s_grid, s_hist), fill = TRUE)
fwrite(out, here("05_RESULTS", "tables", "tableS3_sensitivity.csv"))
cat("\n================ SENSITIVITY ================\n"); print(out)
