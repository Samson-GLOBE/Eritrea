# =============================================================================
# 07_completeness.R — RQ4: how much of each national checklist does GBIF know?
# Project: ERITREA_PUBLICATION_01
#
# FOR EACH GROUP we count checklist species that have, in the cleaned GBIF data:
#   (a) at least one record of any kind                 -> "known at all"
#   (b) at least one record with a usable coordinate    -> "mappable"
#   (c) at least one record from 1991 onwards           -> "recently confirmed"
# and the GBIF species of that group that are NOT on the checklist (these are
# either new national records, misidentifications, or name problems; they are
# listed for checking, never assumed to be either).
#
# Comparison is by GBIF speciesKey, after both sides were matched to the same
# GBIF backbone (script 05), PLUS the name crosswalk from script 06 (synonyms,
# old names, spelling variants, manual decisions). Only checklist species with status "certain"
# (native, confirmed) form the main denominator; introduced and uncertain
# species are reported separately.
#
# INPUT : 02_DATA/processed/occ_species_core_realm.csv (script 03)
#         02_DATA/external_data/checklists/checklists_harmonised.csv (script 05)
# OUTPUT: 05_RESULTS/tables/table2_checklist_completeness.csv
#         05_RESULTS/tables/gbif_species_not_on_checklist_<group>.csv
#         05_RESULTS/tables/checklist_species_missing_from_gbif_<group>.csv
# =============================================================================

suppressPackageStartupMessages({ library(data.table); library(here) })
source(here("03_SCRIPTS", "R", "helpers.R"))
tab_dir <- here("05_RESULTS", "tables")

core <- fread(here("02_DATA", "processed", "occ_species_core_realm.csv"),
              colClasses = list(character = c("gbifID", "speciesKey")))
core <- assign_group(core)
cl <- fread(here("02_DATA", "external_data", "checklists", "checklists_harmonised.csv"),
            colClasses = list(character = c("usageKey", "speciesKey")))

# Map each GBIF species to a checklist speciesKey: identity first, then crosswalk
# Checklist species unmatched in GBIF (genus-level match only) keep a name-based id,
# so they stay in the denominator.
cl[, cl_id := fifelse(gbif_matched, speciesKey, paste0("NAME:", name_source))]
cw <- fread(here("02_DATA", "external_data", "checklists", "taxon_crosswalk.csv"),
            colClasses = list(character = c("gbif_speciesKey", "checklist_id")))
core <- merge(core, cw[, .(group, speciesKey = gbif_speciesKey, checklist_id, link_method = method)],
              by = c("group", "speciesKey"), all.x = TRUE)
core[, cl_key := fifelse(is.na(checklist_id), speciesKey, checklist_id)]

# Per GBIF species: what kinds of evidence exist?
gb <- core[, .(any_record = TRUE,
               georeferenced = any(in_spatial_land | in_spatial_marine),
               recent = any(!is.na(year) & year >= 1991),
               last_year = if (all(is.na(year))) NA_integer_ else as.integer(max(year, na.rm = TRUE)),
               n_records = .N),
           by = .(group, speciesKey, species, cl_key, link_method)]

rows <- list()
for (g in unique(cl$group)) {
  c_g <- cl[group == g]
  c_g <- c_g[, .(status = status[1], name_source = name_source[1]), by = .(speciesKey = cl_id)]  # one row per species
  ev <- gb[group == g, .(any_record = any(any_record), georeferenced = any(georeferenced),
                         recent = any(recent), last_year = if (all(is.na(last_year))) NA_integer_ else as.integer(max(last_year, na.rm = TRUE)),
                         n_records = sum(n_records), via = paste(unique(na.omit(link_method)), collapse = ";")),
            by = .(speciesKey = cl_key)]
  m <- merge(c_g, ev, by = "speciesKey", all.x = TRUE)
  for (col in c("any_record", "georeferenced", "recent")) m[is.na(get(col)), (col) := FALSE]
  for (st in c("certain", "introduced", "uncertain", "vagrant")) {
    x <- m[status == st]
    if (nrow(x) == 0) next
    rows[[length(rows) + 1]] <- data.table(
      group = g, checklist_status = st, checklist_species = nrow(x),
      known_in_gbif = sum(x$any_record), pct_known = round(100 * mean(x$any_record), 1),
      georeferenced = sum(x$georeferenced), pct_georeferenced = round(100 * mean(x$georeferenced), 1),
      recorded_since_1991 = sum(x$recent), pct_since_1991 = round(100 * mean(x$recent), 1))
  }
  fwrite(m[status == "certain" & any_record == FALSE, .(name_source, speciesKey)][order(name_source)],
         file.path(tab_dir, paste0("checklist_species_missing_from_gbif_", tolower(gsub(" ", "_", g)), ".csv")))
  extra <- gb[group == g & !cl_key %in% cl[group == g, cl_id]][order(-n_records)]
  fwrite(extra, file.path(tab_dir, paste0("gbif_species_not_on_checklist_", tolower(gsub(" ", "_", g)), ".csv")))
  rows[[length(rows) + 1]] <- data.table(group = g, checklist_status = "GBIF species NOT on checklist",
                                         checklist_species = NA, known_in_gbif = nrow(extra))
}
table2 <- rbindlist(rows, fill = TRUE)
fwrite(table2, file.path(tab_dir, "table2_checklist_completeness.csv"))

cat("\n================ CHECKLIST COMPLETENESS (RQ4) ================\n")
print(table2)
cat("\nReview lists written to 05_RESULTS/tables/ (missing_from_gbif / not_on_checklist).\n")
