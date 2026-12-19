# =============================================================================
# 02_clean_data.R — clean the GBIF download for Eritrea, logging every step
# Project: ERITREA_PUBLICATION_01
#
# WHAT THIS SCRIPT DOES (plain language)
#   It reads the raw GBIF zip WITHOUT changing it, gives every record a set of
#   yes/no "flags" (e.g. "no coordinates", "seed-bank accession"), and writes
#   three clean datasets for different questions:
#     1. occ_species_core.csv      -> wild, species-level records (with or
#                                     without coordinates). Used for RQ1, RQ2, RQ4.
#     2. occ_spatial_terrestrial.csv -> the core records that also have good
#                                     coordinates on Eritrean land. Used for RQ3.
#     3. occ_offshore.csv          -> core records with good coordinates that
#                                     fall off land (sea, or far away). Kept for
#                                     a later marine check; NOT deleted.
#   It also writes a cleaning log (how many records each rule removed), which
#   becomes a supplementary table in the paper.
#
# HOW TO RUN
#   1. Open ERITREA_PUBLICATION_01.Rproj in RStudio.
#   2. Open this file and click "Source".
#   3. First run needs internet once (to download the Eritrea boundary).
#      After that it works offline.
#
# INPUT : 02_DATA/raw/<download key>.zip  (never modified)
# OUTPUT: 02_DATA/processed/*.csv, 02_DATA/external_data/eritrea_adm0.gpkg,
#         05_RESULTS/tables/table_S1_cleaning_log.csv
# =============================================================================

# ---- 0. Packages --------------------------------------------------------------
needed <- c("data.table", "sf", "CoordinateCleaner", "here")
missing <- needed[!needed %in% rownames(installed.packages())]
if (length(missing) > 0) install.packages(missing, type = "binary")
suppressPackageStartupMessages({
  library(data.table); library(sf); library(CoordinateCleaner); library(here)
})
sf_use_s2(FALSE)  # planar geometry is fine for point-in-polygon at this scale

# ---- 1. Settings (every number here is a methods decision; see decision_log) --
KINGDOMS_KEPT      <- c("Animalia", "Plantae", "Fungi")
BASIS_EXCLUDED     <- c("LIVING_SPECIMEN", "FOSSIL_SPECIMEN")
RANKS_KEPT         <- c("SPECIES", "SUBSPECIES", "VARIETY", "FORM")
TRACKING_PATTERN   <- "track|gps|telemetr|satellite|turtle project|turtles of"
MAX_UNCERTAINTY_M  <- 10000   # sensitivity runs later: 5000 and 25000
LAND_BUFFER_M      <- 2000    # points within 2 km of the coastline count as land
CAPITAL_BUFFER_M   <- 1000    # default is 10 km; reduced because Asmara is a
                              # genuine sampling hotspot, not just an error point
CENTROID_BUFFER_M  <- 1000
INSTITUTION_BUFFER_M <- 100
ERITREA_CRS        <- 32637   # WGS 84 / UTM zone 37N (metres)
THIS_YEAR          <- as.integer(format(Sys.Date(), "%Y"))

raw_dir  <- here("02_DATA", "raw")
proc_dir <- here("02_DATA", "processed")
ext_dir  <- here("02_DATA", "external_data")
tab_dir  <- here("05_RESULTS", "tables")
for (d in c(proc_dir, ext_dir, tab_dir)) dir.create(d, showWarnings = FALSE, recursive = TRUE)

# ---- 2. Find the raw zip and read it (raw file stays untouched) --------------
zips <- list.files(raw_dir, pattern = "\\.zip$", full.names = TRUE)
if (length(zips) != 1) stop("Expected exactly ONE zip in 02_DATA/raw, found ", length(zips))
zip_file <- zips[1]
message("Reading ", basename(zip_file))

tmp <- file.path(tempdir(), "gbif_unzipped")
dir.create(tmp, showWarnings = FALSE)
unzip(zip_file, files = "occurrence.txt", exdir = tmp, overwrite = TRUE)
unzip(zip_file, exdir = tmp, overwrite = TRUE,
      files = grep("^dataset/", unzip(zip_file, list = TRUE)$Name, value = TRUE))

keep_cols <- c("gbifID", "datasetKey", "publishingCountry", "institutionCode",
               "basisOfRecord", "kingdom", "phylum", "class", "order", "family",
               "genus", "species", "speciesKey", "taxonRank", "scientificName",
               "decimalLatitude", "decimalLongitude", "coordinateUncertaintyInMeters",
               "eventDate", "year", "month", "day", "issue", "stateProvince",
               "locality", "license", "iucnRedListCategory")
occ <- fread(file.path(tmp, "occurrence.txt"), sep = "\t", quote = "",
             na.strings = "", encoding = "UTF-8", select = keep_cols,
             colClasses = list(character = c("gbifID", "speciesKey")),
             showProgress = FALSE)
n_raw <- nrow(occ)
message("Raw records: ", n_raw)

# Dataset titles (from the metadata files inside the zip)
xml_files <- list.files(file.path(tmp, "dataset"), pattern = "\\.xml$", full.names = TRUE)
ds_titles <- data.table(
  datasetKey = sub("\\.xml$", "", basename(xml_files)),
  datasetTitle = vapply(xml_files, function(f) {
    txt <- paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = " ")
    m <- regmatches(txt, regexpr("<title[^>]*>[^<]*</title>", txt))
    if (length(m) == 0) NA_character_ else trimws(gsub("<[^>]+>", "", m))
  }, character(1))
)
occ <- merge(occ, ds_titles, by = "datasetKey", all.x = TRUE, sort = FALSE)

# ---- 3. Eritrea boundary (download once, then reuse) -------------------------
boundary_file <- file.path(ext_dir, "eritrea_adm0.gpkg")
if (!file.exists(boundary_file)) {
  message("Downloading Eritrea boundary (geoBoundaries, ODbL)...")
  ok <- tryCatch({
    api <- jsonlite::fromJSON("https://www.geoboundaries.org/api/current/gbOpen/ERI/ADM0/")
    b <- st_read(api$gjDownloadURL, quiet = TRUE)
    b$source <- paste0("geoBoundaries gbOpen ", api$boundaryID, " (", api$boundaryLicense, ")")
    st_write(b[, "source"], boundary_file, quiet = TRUE)
    TRUE
  }, error = function(e) { message("geoBoundaries failed: ", conditionMessage(e)); FALSE })
  if (!ok) {
    message("Falling back to Natural Earth 1:50m (coarser). Note this in the methods.")
    b <- rnaturalearth::ne_countries(scale = 50, country = "Eritrea", returnclass = "sf")
    b$source <- "Natural Earth 1:50m (fallback)"
    st_write(b[, "source"], boundary_file, quiet = TRUE)
  }
}
eritrea <- st_read(boundary_file, quiet = TRUE)
message("Boundary source: ", eritrea$source[1])
eritrea_utm <- st_union(st_transform(eritrea, ERITREA_CRS))

# ---- 4. Flags, part A: what counts as a usable WILD SPECIES record -----------
occ[, year := as.integer(year)]
occ[!is.na(year) & (year < 1700 | year > THIS_YEAR), year := NA_integer_]

tracking_keys <- ds_titles[grepl(TRACKING_PATTERN, datasetTitle, ignore.case = TRUE), datasetKey]

occ[, f_kingdom  := is.na(kingdom) | !kingdom %in% KINGDOMS_KEPT]
occ[, f_basis    := basisOfRecord %in% BASIS_EXCLUDED]
occ[, f_tracking := datasetKey %in% tracking_keys]
occ[, f_rank     := is.na(species) | !taxonRank %in% RANKS_KEPT]

# ---- 5. Flags, part B: coordinate quality (only meaningful for core records) -
occ[, has_coords := !is.na(decimalLatitude) & !is.na(decimalLongitude)]
occ[, f_no_coords := !has_coords]
occ[, f_uncertainty := !is.na(coordinateUncertaintyInMeters) &
                        coordinateUncertaintyInMeters > MAX_UNCERTAINTY_M]

# CoordinateCleaner tests (TRUE = passed). Run only on rows with coordinates.
cc_rows <- which(occ$has_coords)
cc_in <- data.frame(decimalLongitude = occ$decimalLongitude[cc_rows],
                    decimalLatitude  = occ$decimalLatitude[cc_rows],
                    species = ifelse(is.na(occ$species[cc_rows]), "unknown", occ$species[cc_rows]))
run_cc <- function(fun, ...) {
  fun(cc_in, lon = "decimalLongitude", lat = "decimalLatitude",
      value = "flagged", verbose = FALSE, ...)
}
pass <- data.table(
  val  = run_cc(cc_val),
  equ  = run_cc(cc_equ),
  zero = run_cc(cc_zero),
  cap  = run_cc(cc_cap,  buffer = CAPITAL_BUFFER_M),
  cen  = run_cc(cc_cen,  buffer = CENTROID_BUFFER_M),
  inst = run_cc(cc_inst, buffer = INSTITUTION_BUFFER_M),
  gbif = run_cc(cc_gbif)
)
occ[, f_cc_invalid := FALSE]
occ[cc_rows, f_cc_invalid := !(pass$val & pass$equ & pass$zero)]
occ[, f_cc_centroid := FALSE]
occ[cc_rows, f_cc_centroid := !(pass$cap & pass$cen & pass$inst & pass$gbif)]

# Land / offshore position (distance in km from the Eritrean land polygon)
occ[, dist_land_km := NA_real_]
pts <- st_as_sf(occ[cc_rows][pass$val, .(gbifID, decimalLongitude, decimalLatitude)],
                coords = c("decimalLongitude", "decimalLatitude"), crs = 4326)
pts_utm <- st_transform(pts, ERITREA_CRS)
d_m <- as.numeric(st_distance(pts_utm, eritrea_utm))
occ[match(pts$gbifID, gbifID), dist_land_km := round(d_m / 1000, 2)]
occ[, on_land := !is.na(dist_land_km) & dist_land_km <= LAND_BUFFER_M / 1000]
occ[, position := fifelse(is.na(dist_land_km), NA_character_,
                  fifelse(on_land, "land",
                  fifelse(dist_land_km <= 200, "offshore_or_near_border_<=200km",
                          "far_away_>200km_georef_error")))]

# Low-precision coordinates: both values whole degrees (e.g. 15, 39).
# FLAGGED ONLY, not removed: used in a sensitivity analysis.
occ[, flag_low_precision := has_coords &
      decimalLatitude == round(decimalLatitude) & decimalLongitude == round(decimalLongitude)]

# ---- 6. Apply rules in order; each record gets its FIRST failing reason ------
rules_core <- list(
  list("kingdom_out_of_scope",   "f_kingdom",  "Not Animalia, Plantae or Fungi (or kingdom missing)"),
  list("living_or_fossil",       "f_basis",    "LIVING_SPECIMEN (gardens, seed banks) or FOSSIL_SPECIMEN"),
  list("tracking_dataset",       "f_tracking", "Animal-tracking dataset (repeated positions of few individuals)"),
  list("not_species_level",      "f_rank",     "Identified above species level or species name missing")
)
rules_spatial <- list(
  list("no_coordinates",         "f_no_coords",    "Coordinates missing"),
  list("invalid_coordinates",    "f_cc_invalid",   "CoordinateCleaner: invalid, zero or equal lat/lon"),
  list("centroid_or_institution","f_cc_centroid",  "Within buffer of capital/country centroid/institution/GBIF HQ"),
  list("uncertainty_gt_10km",    "f_uncertainty",  "coordinateUncertaintyInMeters > 10 km"),
  list("not_on_land",            "not_land_tmp",   "More than 2 km from Eritrean land (kept in occ_offshore.csv)")
)
occ[, not_land_tmp := !on_land]

occ[, exclusion_reason := NA_character_]
log <- list(data.table(step = 0, rule = "raw_download", description = "All records in the GBIF download",
                       removed = NA_integer_, remaining = n_raw, dataset = "all"))
apply_rules <- function(rules, start_step, set_name) {
  for (i in seq_along(rules)) {
    r <- rules[[i]]
    hit <- occ[[r[[2]]]] & is.na(occ$exclusion_reason)
    occ[hit, exclusion_reason := r[[1]]]
    log[[length(log) + 1]] <<- data.table(step = start_step + i, rule = r[[1]], description = r[[3]],
                                          removed = sum(hit), remaining = sum(is.na(occ$exclusion_reason)),
                                          dataset = set_name)
  }
}
apply_rules(rules_core, 0, "species_core")
occ[, in_species_core := is.na(exclusion_reason)]
apply_rules(rules_spatial, length(rules_core), "spatial_terrestrial")
occ[, in_spatial := is.na(exclusion_reason)]

# Duplicates inside the spatial set: same species + coordinates (4 dp) + date.
# Preserved specimens are kept in preference to other record types.
occ[, basis_rank := fifelse(basisOfRecord == "PRESERVED_SPECIMEN", 1L, 2L)]
setorder(occ, basis_rank, gbifID)
occ[, dup_key := paste(species, round(decimalLatitude, 4), round(decimalLongitude, 4),
                       substr(eventDate, 1, 10))]
occ[, is_dup := FALSE]
occ[in_spatial == TRUE, is_dup := duplicated(dup_key)]
n_dup <- occ[in_spatial == TRUE & is_dup == TRUE, .N]
occ[in_spatial == TRUE & is_dup == TRUE, `:=`(exclusion_reason = "duplicate", in_spatial = FALSE)]
log[[length(log) + 1]] <- data.table(step = length(rules_core) + length(rules_spatial) + 1,
  rule = "duplicate", description = "Same species, coordinates (4 dp) and date; specimen kept",
  removed = n_dup, remaining = occ[in_spatial == TRUE, .N], dataset = "spatial_terrestrial")
cleaning_log <- rbindlist(log)

# ---- 7. Derived variables -----------------------------------------------------
occ[, era := fcase(year <= 1949, "pre-1950",
                   year <= 1990, "1950-1990",
                   year <= 2009, "1991-2009",
                   year >= 2010, "2010-present",
                   default = "no year")]

# ---- 8. Write outputs ---------------------------------------------------------
out_cols <- c("gbifID", "datasetKey", "datasetTitle", "publishingCountry", "institutionCode",
              "basisOfRecord", "kingdom", "phylum", "class", "order", "family", "genus",
              "species", "speciesKey", "taxonRank", "decimalLatitude", "decimalLongitude",
              "coordinateUncertaintyInMeters", "eventDate", "year", "era", "stateProvince",
              "license", "iucnRedListCategory", "dist_land_km", "position",
              "flag_low_precision", "in_species_core", "in_spatial", "exclusion_reason")
setorder(occ, gbifID)
fwrite(occ[, ..out_cols], file.path(proc_dir, "occ_flagged_all.csv"))
fwrite(occ[in_species_core == TRUE, ..out_cols], file.path(proc_dir, "occ_species_core.csv"))
fwrite(occ[in_spatial == TRUE, ..out_cols], file.path(proc_dir, "occ_spatial_terrestrial.csv"))
fwrite(occ[in_species_core == TRUE & exclusion_reason %in% "not_on_land", ..out_cols],
       file.path(proc_dir, "occ_offshore.csv"))
fwrite(cleaning_log, file.path(tab_dir, "table_S1_cleaning_log.csv"))
fwrite(occ[, .N, by = .(position)][order(-N)], file.path(tab_dir, "position_of_georeferenced_records.csv"))
writeLines(capture.output(sessionInfo()), file.path(proc_dir, "sessionInfo_02_clean_data.txt"))

# ---- 9. Summary on screen -----------------------------------------------------
cat("\n================ CLEANING SUMMARY ================\n")
print(cleaning_log[, .(step, rule, removed, remaining)])
cat("\nSpecies-core set :", occ[in_species_core == TRUE, .N], "records,",
    uniqueN(occ[in_species_core == TRUE, species]), "species\n")
cat("Spatial set      :", occ[in_spatial == TRUE, .N], "records,",
    uniqueN(occ[in_spatial == TRUE, species]), "species\n")
cat("Low-precision coordinates kept but flagged in spatial set:",
    occ[in_spatial == TRUE & flag_low_precision == TRUE, .N], "\n")
cat("Tracking datasets excluded:\n"); print(ds_titles[datasetKey %in% tracking_keys, datasetTitle])
cat("\nFiles written to 02_DATA/processed and 05_RESULTS/tables\n")
