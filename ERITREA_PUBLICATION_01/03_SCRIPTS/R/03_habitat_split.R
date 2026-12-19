# =============================================================================
# 03_habitat_split.R — separate MARINE species from LAND/FRESHWATER species
# Project: ERITREA_PUBLICATION_01
#
# WHY (plain language)
#   Script 02 kept records within 2 km of the coast as "land". But a fish or a
#   coral recorded in Massawa harbour is not land biodiversity. If we leave it
#   in, the maps would call the coast a "land biodiversity hotspot".
#   So we ask WoRMS (World Register of Marine Species) for each species:
#   "do you live in the sea, in fresh water, on land?" and split the records.
#
# RULE (decision D-012)
#   realm = "marine"        WoRMS says marine, and NOT freshwater, and NOT terrestrial
#   realm = "marine_fresh"  WoRMS says marine AND freshwater, NOT terrestrial
#                           (e.g. euryhaline fish) -> kept in land set but flagged
#   realm = "land_fresh"    everything else, incl. species not in WoRMS
#                           (most insects, land plants, mammals, land birds)
#   Birds such as gulls are marine AND terrestrial in WoRMS -> "land_fresh".
#
# INPUT : 02_DATA/processed/occ_flagged_all.csv   (from script 02)
# CACHE : 02_DATA/external_data/worms_habitat_lookup.csv (created once; delete
#         it to re-query WoRMS - this takes about 1 hour sequentially.
#         Current cache: queried 2026-12-19, 5,604 species, 2,301 exact matches.)
# OUTPUT: 02_DATA/processed/occ_spatial_land.csv     -> RQ3 maps (land + freshwater)
#         02_DATA/processed/occ_spatial_marine.csv   -> future marine paper/section
#         02_DATA/processed/occ_species_core_realm.csv -> species pile + realm column
#         05_RESULTS/tables/table_S2_realm_split.csv
# =============================================================================

needed <- c("data.table", "jsonlite", "httr", "here")
missing <- needed[!needed %in% rownames(installed.packages())]
if (length(missing) > 0) install.packages(missing, type = "binary")
suppressPackageStartupMessages({ library(data.table); library(jsonlite); library(httr); library(here) })

proc_dir <- here("02_DATA", "processed")
ext_dir  <- here("02_DATA", "external_data")
tab_dir  <- here("05_RESULTS", "tables")
occ <- fread(file.path(proc_dir, "occ_flagged_all.csv"), colClasses = list(character = "gbifID"))

core_species <- sort(unique(occ[in_species_core == TRUE, species]))
message("Species to classify: ", length(core_species))

# ---- 1. WoRMS lookup (cached) ---------------------------------------------------
cache <- file.path(ext_dir, "worms_habitat_lookup.csv")
if (!file.exists(cache)) {
  message("Querying WoRMS in batches of 50 (a few minutes, needs internet)...")
  batches <- split(core_species, ceiling(seq_along(core_species) / 50))
  out <- vector("list", length(batches))
  for (i in seq_along(batches)) {
    q <- paste0("scientificnames%5B%5D=", vapply(batches[[i]], URLencode, "", reserved = TRUE), collapse = "&")
    url <- paste0("https://www.marinespecies.org/rest/AphiaRecordsByMatchNames?", q, "&marine_only=false")
    res <- NULL
    for (attempt in 1:4) {
      r <- tryCatch(GET(url, timeout(90)), error = function(e) NULL)
      if (!is.null(r) && status_code(r) %in% c(200, 204)) { res <- r; break }
      Sys.sleep(3 * attempt)
    }
    if (is.null(res)) stop("WoRMS did not answer for batch ", i, ". Re-run the script later.")
    parsed <- if (status_code(res) == 204) vector("list", length(batches[[i]])) else
      fromJSON(content(res, "text", encoding = "UTF-8"), simplifyVector = FALSE)
    out[[i]] <- rbindlist(lapply(seq_along(batches[[i]]), function(j) {
      hits <- parsed[[j]]
      # keep the first EXACT match only; fuzzy matches are not trusted
      exact <- Filter(function(h) identical(h$match_type, "exact"), hits)
      if (length(exact) == 0) {
        return(data.table(species = batches[[i]][j], worms_match = FALSE, AphiaID = NA_integer_,
                          isMarine = NA_integer_, isBrackish = NA_integer_,
                          isFreshwater = NA_integer_, isTerrestrial = NA_integer_))
      }
      h <- exact[[1]]
      g <- function(x) if (is.null(x)) NA_integer_ else as.integer(x)
      data.table(species = batches[[i]][j], worms_match = TRUE, AphiaID = g(h$AphiaID),
                 isMarine = g(h$isMarine), isBrackish = g(h$isBrackish),
                 isFreshwater = g(h$isFreshwater), isTerrestrial = g(h$isTerrestrial))
    }))
    if (i %% 10 == 0) message("  batch ", i, " of ", length(batches))
    Sys.sleep(0.5)
  }
  lookup <- rbindlist(out)
  lookup[, query_date := as.character(Sys.Date())]
  fwrite(lookup, cache)
}
lookup <- fread(cache)
missing_sp <- setdiff(core_species, lookup$species)
if (length(missing_sp) > 0) warning(length(missing_sp), " species are not in the cache. Delete the cache file and re-run.")

# ---- 2. Assign realm ------------------------------------------------------------
yes <- function(x) !is.na(x) & x == 1L
lookup[, realm := fifelse(yes(isMarine) & !yes(isFreshwater) & !yes(isTerrestrial), "marine",
                  fifelse(yes(isMarine) &  yes(isFreshwater) & !yes(isTerrestrial), "marine_fresh",
                          "land_fresh"))]
occ <- merge(occ, lookup[, .(species, realm)], by = "species", all.x = TRUE, sort = FALSE)
occ[in_species_core == TRUE & is.na(realm), realm := "land_fresh"]

# ---- 3. Rebuild the spatial sets ------------------------------------------------
# Land set: the old spatial set minus marine species.
occ[, in_spatial_land := in_spatial == TRUE & realm != "marine"]
# Marine set: marine species with good coordinates, on land buffer OR offshore,
# up to 200 km from Eritrean land (further away = georeferencing error).
occ[, in_spatial_marine := in_species_core == TRUE & realm == "marine" &
      (in_spatial == TRUE | (exclusion_reason == "not_on_land" & dist_land_km <= 200))]

out_cols <- setdiff(names(occ), character(0))
fwrite(occ[in_spatial_land == TRUE],   file.path(proc_dir, "occ_spatial_land.csv"))
fwrite(occ[in_spatial_marine == TRUE], file.path(proc_dir, "occ_spatial_marine.csv"))
fwrite(occ[in_species_core == TRUE],   file.path(proc_dir, "occ_species_core_realm.csv"))

# ---- 4. Summary table -------------------------------------------------------------
tab <- rbind(
  occ[in_species_core == TRUE, .(set = "species_core", records = .N, species = uniqueN(species)), by = realm],
  occ[in_spatial_land == TRUE, .(set = "spatial_land", records = .N, species = uniqueN(species)), by = realm],
  occ[in_spatial_marine == TRUE, .(set = "spatial_marine", records = .N, species = uniqueN(species)), by = realm]
)
setcolorder(tab, c("set", "realm", "records", "species"))
fwrite(tab, file.path(tab_dir, "table_S2_realm_split.csv"))

cat("\n================ HABITAT SPLIT ================\n")
cat("Species found in WoRMS (exact match):", lookup[worms_match == TRUE, .N], "of", nrow(lookup), "\n")
print(tab)
cat("\nLand set  :", occ[in_spatial_land == TRUE, .N], "records,", uniqueN(occ[in_spatial_land == TRUE, species]), "species\n")
cat("Marine set:", occ[in_spatial_marine == TRUE, .N], "records,", uniqueN(occ[in_spatial_marine == TRUE, species]), "species\n")
cat("Classes moved out of the land set (top 8):\n")
print(occ[in_spatial == TRUE & realm == "marine", .N, by = class][order(-N)][1:8])
