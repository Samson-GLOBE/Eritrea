# =============================================================================
# 06_reconcile_names.R — fix "same species, different name" between sources
# Project: ERITREA_PUBLICATION_01
#
# WHY (plain language)
#   Two sources can call the same animal by different names: an older name
#   (Canis aureus vs Canis lupaster), a spelling variant (annectens/annectans)
#   or a split. If we ignore this, a species looks "missing from GBIF" while
#   GBIF actually has it under its other name. This script builds a
#   crosswalk: GBIF name -> checklist name, recording HOW each link was made.
#
# METHODS (each row of the crosswalk says which one was used)
#   1. plants_wcvp_synonym : GBIF plant name looked up in Kew's WCVP synonymy;
#                            if its accepted WCVP species is on the Eritrea list,
#                            they are linked (automatic, applied)
#   2. mammals_mdd_oldname : GBIF mammal name equals the name a checklist
#                            species had in Mammal Species of the World (MSW3)
#                            or the Checklist of Mammals of the World (CMW)
#                            (automatic, applied)
#      mammals_mdd_nominal : GBIF species epithet is listed by MDD as a nominal
#                            name (synonym) of a missing checklist species of
#                            the SAME FAMILY, one-to-one (automatic, applied)
#   3. spelling_variant    : same genus, species epithet differs by <= 2
#                            letters (automatic, applied, listed for checking)
#   4. manual              : decisions in taxon_crosswalk_manual.csv (applied;
#                            each row needs a reason and a published source).
#                            A row with checklist_name = REJECT blocks any
#                            automatic link for that GBIF species.
#   (A pure "same epithet, different genus" rule was tested and rejected: it
#    mostly paired unrelated species, e.g. Chamaeleo africanus / Eirenis africanus.)
#
# INPUT : occ_species_core_realm.csv, checklists_harmonised.csv, MDD csv, wcvp.zip
# OUTPUT: 02_DATA/external_data/checklists/taxon_crosswalk.csv  (applied links)
#         05_RESULTS/tables/taxon_crosswalk_review.csv           (to check by hand)
# =============================================================================

suppressPackageStartupMessages({ library(data.table); library(here) })
source(here("03_SCRIPTS", "R", "helpers.R"))
cl_dir  <- here("02_DATA", "external_data", "checklists")
raw_dir <- file.path(cl_dir, "raw")

core <- assign_group(fread(here("02_DATA", "processed", "occ_species_core_realm.csv"),
                           colClasses = list(character = c("gbifID", "speciesKey"))))
gbif_sp <- unique(core[, .(group, gbif_species = species, gbif_speciesKey = speciesKey)])
cl <- fread(file.path(cl_dir, "checklists_harmonised.csv"), colClasses = list(character = c("usageKey", "speciesKey")))
cl[, cl_id := fifelse(gbif_matched, speciesKey, paste0("NAME:", name_source))]

# Only unresolved pairs need reconciling
gbif_unlinked <- gbif_sp[!paste(group, gbif_speciesKey) %in% paste(cl$group, cl$speciesKey)]
cl_missing    <- cl[!(gbif_matched & paste(group, speciesKey) %in% paste(gbif_sp$group, gbif_sp$gbif_speciesKey))]
links <- list()

# ---- 1. Plants via WCVP synonymy ---------------------------------------------------
tmp <- file.path(tempdir(), "wcvp"); dir.create(tmp, showWarnings = FALSE)
unzip(file.path(raw_dir, "wcvp.zip"), files = "wcvp_names.csv", exdir = tmp, overwrite = TRUE)
nm <- fread(file.path(tmp, "wcvp_names.csv"), sep = "|", quote = "",
            select = c("plant_name_id", "taxon_rank", "taxon_status", "taxon_name",
                       "accepted_plant_name_id", "parent_plant_name_id"))
acc <- nm[taxon_status == "Accepted", .(plant_name_id, acc_name = taxon_name, acc_rank = taxon_rank, parent_plant_name_id)]
acc <- merge(acc, nm[, .(parent_plant_name_id = plant_name_id, parent_name = taxon_name)],
             by = "parent_plant_name_id", all.x = TRUE)
acc[, acc_species := fifelse(acc_rank == "Species", acc_name, parent_name)]
g_pl <- gbif_unlinked[group == "Vascular plants"]
hits <- nm[taxon_name %in% g_pl$gbif_species & !is.na(accepted_plant_name_id),
           .(gbif_species = taxon_name, taxon_status, accepted_plant_name_id)]
hits <- merge(hits, acc[, .(accepted_plant_name_id = plant_name_id, acc_species)], by = "accepted_plant_name_id")
hits <- unique(hits[, .(gbif_species, acc_species)])
hits <- hits[acc_species %in% cl_missing[group == "Vascular plants", name_source]]
hits <- hits[, if (uniqueN(acc_species) == 1) .SD[1] , by = gbif_species]  # drop ambiguous (homonyms)
if (nrow(hits) > 0) links$plants <- merge(hits, g_pl, by = "gbif_species")[,
  .(group, gbif_species, gbif_speciesKey, checklist_name = acc_species, method = "plants_wcvp_synonym")]

# ---- 2. Mammals via MSW3 / CMW names in MDD ---------------------------------------
mdd <- fread(file.path(raw_dir, "MDD_v2.5_6904species.csv"), encoding = "UTF-8",
             select = c("sciName", "MSW3_sciName", "CMW_sciName", "nominalNames", "family"))
mdd[, `:=`(sciName = gsub("_", " ", sciName), MSW3_sciName = gsub("_", " ", MSW3_sciName),
           CMW_sciName = gsub("_", " ", CMW_sciName))]
old <- unique(rbind(mdd[, .(checklist_name = sciName, old_name = MSW3_sciName)],
                    mdd[, .(checklist_name = sciName, old_name = CMW_sciName)])[!is.na(old_name) & old_name != ""])
old <- old[checklist_name %in% cl_missing[group == "Mammals", name_source] & old_name != checklist_name]
g_ma <- gbif_unlinked[group == "Mammals"]
m2 <- merge(g_ma, old, by.x = "gbif_species", by.y = "old_name")
if (nrow(m2) > 0) links$mammals <- m2[, .(group, gbif_species, gbif_speciesKey, checklist_name, method = "mammals_mdd_oldname")]

# nominal names (synonym epithets) of missing checklist mammals
nom <- mdd[sciName %in% cl_missing[group == "Mammals", name_source]]
nom <- nom[, .(nominal = trimws(unlist(strsplit(nominalNames, "\\|")))), by = .(checklist_name = sciName, mdd_family = toupper(family))]
nom[, epithet := sub(" .*", "", nominal)]
g_ma2 <- gbif_unlinked[group == "Mammals" & !gbif_species %in% m2$gbif_species]
g_ma2[, epithet := sub("^[A-Z][a-z]+ ", "", gbif_species)]
g_ma2 <- merge(g_ma2, unique(core[group == "Mammals", .(gbif_species = species, gbif_family = toupper(family))]),
               by = "gbif_species")
# same epithet AND same family (epithet alone pairs unrelated species)
m3 <- unique(merge(g_ma2, nom[, .(checklist_name, epithet, mdd_family)], by = "epithet")[gbif_family == mdd_family])
m3 <- m3[, if (.N == 1) .SD, by = gbif_species][, if (.N == 1) .SD, by = checklist_name]  # one-to-one only
if (nrow(m3) > 0) links$mammals_nominal <- m3[, .(group, gbif_species, gbif_speciesKey, checklist_name,
                                                  method = "mammals_mdd_nominal")]

# ---- 3. Spelling variants (all groups) --------------------
split_name <- function(x) tstrsplit(x, " ", keep = 1:2)
for (g in unique(cl$group)) {
  gu <- gbif_unlinked[group == g]; cm <- cl_missing[group == g]
  if (nrow(gu) == 0 || nrow(cm) == 0) next
  gu[, c("genus", "epithet") := split_name(gbif_species)]
  cm[, c("genus", "epithet") := split_name(name_source)]
  pairs <- merge(gu[, .(gbif_species, gbif_speciesKey, genus, epithet)],
                 cm[, .(checklist_name = name_source, genus, epithet)],
                 by = "genus", allow.cartesian = TRUE, suffixes = c("_g", "_c"))
  if (nrow(pairs) > 0) {
    pairs[, d := mapply(function(a, b) adist(a, b), epithet_g, epithet_c)]
    sp <- pairs[d > 0 & d <= 2 & substr(epithet_g, 1, 3) == substr(epithet_c, 1, 3)]
    if (nrow(sp) > 0) links[[paste0("spell_", g)]] <- sp[, .(group = g, gbif_species, gbif_speciesKey,
                                                           checklist_name, method = "spelling_variant")]
  }
}

# ---- 4. Manual decisions -----------------------------------------------------------
manual_file <- file.path(cl_dir, "taxon_crosswalk_manual.csv")
if (!file.exists(manual_file)) {
  fwrite(data.table(group = character(), gbif_species = character(), checklist_name = character(),
                    reason = character(), source = character(), decided_by = character(), date = character()),
         manual_file)
}
man <- fread(manual_file)
rejects <- man[checklist_name == "REJECT"]          # rows that BLOCK an automatic link
man <- man[checklist_name != "REJECT"]
if (nrow(man) > 0) {
  man <- merge(man, gbif_sp, by = c("group", "gbif_species"))
  links$manual <- man[, .(group, gbif_species, gbif_speciesKey, checklist_name, method = "manual")]
}

crosswalk <- unique(rbindlist(links, fill = TRUE))
if (nrow(rejects) > 0) {
  crosswalk <- crosswalk[!(paste(group, gbif_species) %in% paste(rejects$group, rejects$gbif_species) & method != "manual")]
  message("Rejected automatic links: ", paste(rejects$gbif_species, collapse = ", "))
}
crosswalk <- merge(crosswalk, unique(cl[, .(group, checklist_name = name_source, checklist_id = cl_id)]),
                   by = c("group", "checklist_name"), all.x = TRUE)
if (crosswalk[is.na(checklist_id), .N] > 0) warning("Some crosswalk targets are not on any checklist: ",
                                                    paste(crosswalk[is.na(checklist_id), checklist_name], collapse = ", "))
fwrite(crosswalk, file.path(cl_dir, "taxon_crosswalk.csv"))
rev_tab <- crosswalk[method != "plants_wcvp_synonym", .(group, gbif_species, checklist_name, method)]
fwrite(rev_tab, here("05_RESULTS", "tables", "taxon_crosswalk_review.csv"))

cat("\n================ NAME RECONCILIATION ================\n")
print(crosswalk[, .N, by = .(group, method)][order(group, method)])
cat("\nAnimal links to check by eye:", nrow(rev_tab), "rows\n")
cat("-> 05_RESULTS/tables/taxon_crosswalk_review.csv\n")
