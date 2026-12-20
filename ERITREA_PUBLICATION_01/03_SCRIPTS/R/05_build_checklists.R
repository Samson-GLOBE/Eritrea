# =============================================================================
# 05_build_checklists.R — national reference checklists for RQ4
# Project: ERITREA_PUBLICATION_01
#
# WHY (plain language)
#   To say "GBIF knows X% of Eritrea's mammals", we need an independent list
#   of which mammals live in Eritrea. This script builds those lists from
#   published sources and translates every name into GBIF's taxonomy, so a
#   checklist name and a GBIF record name can be compared fairly
#   (e.g. "Acacia tortilis" in an old list = "Vachellia tortilis" in GBIF).
#
# SOURCES (all free; versions and dates recorded in checklist_sources.csv)
#   Mammals   : Mammal Diversity Database v2.5 (Zenodo doi:10.5281/zenodo.21654811)
#               countryDistribution "Eritrea" = certain, "Eritrea?" = uncertain
#   Reptiles  : The Reptile Database, advanced search Distribution = Eritrea
#               (saved HTML page, 2026-12-19, 94 species)
#   Plants    : World Checklist of Vascular Plants (WCVP, Kew), TDWG area ERI,
#               file dated 2026-06-04; native vs introduced vs doubtful kept
#   Birds     : Avibase checklist for Eritrea (Clements 2026 taxonomy), saved
#               manually in a browser on 2026-12-19 (588 species). "Rare/Accidental"
#               = vagrant (not in main denominator); "Introduced species" = introduced
#   Amphibians: AmphibiaWeb country query "Eritrea", saved manually 2026-12-19 (17 species)
#
# OUTPUT: 02_DATA/external_data/checklists/checklist_<group>.csv
#         02_DATA/external_data/checklists/checklists_harmonised.csv
#         02_DATA/external_data/checklists/gbif_name_match_cache.csv
# =============================================================================

needed <- c("data.table", "rgbif", "here")
missing <- needed[!needed %in% rownames(installed.packages())]
if (length(missing) > 0) install.packages(missing, type = "binary")
suppressPackageStartupMessages({ library(data.table); library(rgbif); library(here) })

cl_dir  <- here("02_DATA", "external_data", "checklists")
raw_dir <- file.path(cl_dir, "raw")
dir.create(raw_dir, showWarnings = FALSE, recursive = TRUE)
lists <- list()

# ---- 1. Mammals: MDD v2.5 ----------------------------------------------------------
mdd_file <- file.path(raw_dir, "MDD_v2.5_6904species.csv")
if (!file.exists(mdd_file)) {
  download.file("https://zenodo.org/records/21654811/files/MDD_v2.5_6904species.csv?download=1",
                mdd_file, mode = "wb")
}
mdd <- fread(mdd_file, encoding = "UTF-8")
mdd[, countries := strsplit(countryDistribution, "\\|")]
mdd[, er_status := vapply(countries, function(x) {
  x <- trimws(x)
  if ("Eritrea" %in% x) "certain" else if ("Eritrea?" %in% x) "uncertain" else NA_character_
}, character(1))]
lists$mammals <- mdd[!is.na(er_status) & extinct != 1 & domestic != 1,
  .(group = "Mammals", name_source = gsub("_", " ", sciName), status = er_status,
    kingdom_hint = "Animalia", source = "Mammal Diversity Database v2.5")]

# ---- 2. Reptiles: Reptile Database search page ---------------------------------------
# NOTE: the three saved web pages (Reptile Database, Avibase, AmphibiaWeb) are NOT
# redistributed in the public repository (third-party content). If a page is
# missing, the species list already extracted from it (checklist_<group>.csv,
# included in the repository) is reused, so the analysis still reproduces.
reuse_list <- function(group_file) {
  f <- file.path(cl_dir, group_file)
  if (!file.exists(f)) stop("Neither the saved page nor ", group_file, " is available.")
  message("Saved page not found - reusing ", group_file)
  fread(f)[, .(group, name_source, status, kingdom_hint, source)]
}
rdb_file <- file.path(raw_dir, "reptile_database_search_Eritrea_2026-12-19.html")
if (!file.exists(rdb_file)) { lists$reptiles <- reuse_list("checklist_reptiles.csv") } else {
rdb_txt  <- paste(readLines(rdb_file, encoding = "UTF-8", warn = FALSE), collapse = "\n")
rdb_names <- unique(regmatches(rdb_txt, gregexpr("<em>[A-Z][a-z]+ [a-z-]+</em>", rdb_txt))[[1]])
rdb_names <- gsub("</?em>", "", rdb_names)
n_expected <- as.integer(sub("(?s).*Species found: ([0-9]+).*", "\\1", rdb_txt, perl = TRUE))
if (length(rdb_names) != n_expected) warning("Reptile names parsed (", length(rdb_names),
                                             ") differ from page total (", n_expected, ")")
lists$reptiles <- data.table(group = "Reptiles", name_source = rdb_names, status = "certain",
                             kingdom_hint = "Animalia", source = "The Reptile Database (accessed 2026-12-19)")
}

# ---- 3. Vascular plants: WCVP, area ERI -----------------------------------------------
wcvp_zip <- file.path(raw_dir, "wcvp.zip")
if (!file.exists(wcvp_zip)) {
  message("Downloading WCVP (88 MB)...")
  options(timeout = 1200)
  download.file("https://sftp.kew.org/pub/data-repositories/WCVP/wcvp.zip", wcvp_zip, mode = "wb")
}
tmp <- file.path(tempdir(), "wcvp"); dir.create(tmp, showWarnings = FALSE)
unzip(wcvp_zip, files = c("wcvp_distribution.csv", "wcvp_names.csv"), exdir = tmp, overwrite = TRUE)
dist <- fread(file.path(tmp, "wcvp_distribution.csv"), sep = "|", quote = "",
              select = c("plant_name_id", "area_code_l3", "introduced", "extinct", "location_doubtful"))
dist <- dist[area_code_l3 == "ERI"]
nm <- fread(file.path(tmp, "wcvp_names.csv"), sep = "|", quote = "",
            select = c("plant_name_id", "taxon_rank", "taxon_status", "family", "taxon_name",
                       "parent_plant_name_id"))
eri <- merge(dist, nm, by = "plant_name_id")
eri <- eri[taxon_status == "Accepted"]
# infraspecific taxa -> their parent species
infra <- eri[taxon_rank != "Species"]
parents <- nm[plant_name_id %in% infra$parent_plant_name_id, .(parent_plant_name_id = plant_name_id, parent_name = taxon_name, parent_rank = taxon_rank)]
infra <- merge(infra, parents, by = "parent_plant_name_id")[parent_rank == "Species"]
plants <- rbind(eri[taxon_rank == "Species", .(taxon_name, family, introduced, extinct, location_doubtful)],
                infra[, .(taxon_name = parent_name, family, introduced, extinct, location_doubtful)])
plants <- plants[, .(family = family[1], introduced = min(introduced), extinct = min(extinct),
                     location_doubtful = min(location_doubtful)), by = taxon_name]
plants[, status := fcase(extinct == 1, "extinct", location_doubtful == 1, "uncertain",
                         introduced == 1, "introduced", default = "certain")]
lists$plants <- plants[, .(group = "Vascular plants", name_source = taxon_name, status,
                           kingdom_hint = "Plantae", source = "WCVP (Kew), file 2026-06-04, area ERI")]

# ---- 4. Birds: Avibase page saved in a browser ---------------------------------------
avi_file <- file.path(raw_dir, "avibase_Eritrea_2026-12-19.html")
if (file.exists(avi_file)) {
  avi <- paste(readLines(avi_file, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  rows <- regmatches(avi, gregexpr('<tr class="highlight1"><td>.*?</td><td><a [^>]*><i>.*?</i></a></td><td>.*?</td></tr>', avi, perl = TRUE))[[1]]
  sci  <- sub('.*<i>(.*?)</i>.*', "\\1", rows, perl = TRUE)
  stat <- trimws(gsub("<[^>]+>", " ", sub('.*</a></td><td>(.*?)</td></tr>$', "\\1", rows, perl = TRUE)))
  n_avi <- as.integer(sub("(?s).*Number of species: ([0-9]+).*", "\\1", avi, perl = TRUE))
  if (length(sci) != n_avi) warning("Bird names parsed (", length(sci), ") differ from page total (", n_avi, ")")
  lists$birds <- data.table(group = "Birds", name_source = sci,
    status = fifelse(grepl("Rare/Accidental", stat), "vagrant",
             fifelse(grepl("Introduced", stat), "introduced", "certain")),
    kingdom_hint = "Animalia", source = "Avibase, Clements 2026 (saved 2026-12-19)")
} else lists$birds <- reuse_list("checklist_birds.csv")

# ---- 5. Amphibians: AmphibiaWeb page saved in a browser ---------------------------------
aw_file <- file.path(raw_dir, "amphibiaweb_Eritrea_2026-12-19.html")
if (file.exists(aw_file)) {
  aw <- paste(readLines(aw_file, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  aw_names <- regmatches(aw, gregexpr('where-genus=[A-Za-z]+&amp;where-species=[a-z-]+">[A-Z][a-z]+ [a-z-]+</a>', aw))[[1]]
  aw_names <- unique(sub('.*">(.*)</a>$', "\\1", aw_names))
  n_aw <- as.integer(sub("(?s).*Number of matches(</b>)?\\s*:\\s*([0-9]+).*", "\\2", aw, perl = TRUE))
  if (length(aw_names) != n_aw) warning("Amphibian names parsed (", length(aw_names), ") differ from page total (", n_aw, ")")
  lists$amphibians <- data.table(group = "Amphibians", name_source = aw_names, status = "certain",
    kingdom_hint = "Animalia", source = "AmphibiaWeb (saved 2026-12-19)")
} else lists$amphibians <- reuse_list("checklist_amphibians.csv")

# ---- 6. Harmonise names with the GBIF backbone (cached) ------------------------------
cl <- rbindlist(lists)
cache_file <- file.path(cl_dir, "gbif_name_match_cache.csv")
cache <- if (file.exists(cache_file)) fread(cache_file, colClasses = "character") else
  data.table(name_source = character(), kingdom_hint = character())
todo <- unique(cl[!paste(name_source, kingdom_hint) %in% paste(cache$name_source, cache$kingdom_hint),
                  .(name = name_source, kingdom = kingdom_hint)])
if (nrow(todo) > 0) {
  message("Matching ", nrow(todo), " names against the GBIF backbone...")
  m <- as.data.table(name_backbone_checklist(as.data.frame(todo[, .(scientificName = name, kingdom)])))
  keep <- intersect(c("verbatim_name", "verbatim_scientificName", "verbatim_kingdom", "usageKey", "speciesKey", "canonicalName",
                      "species", "matchType", "status", "rank", "confidence"), names(m))
  m <- m[, ..keep]
  setnames(m, c("verbatim_name", "verbatim_scientificName", "verbatim_kingdom"),
           c("name_source", "name_source", "kingdom_hint"), skip_absent = TRUE)
  m[, match_date := as.character(Sys.Date())]
  m <- m[, lapply(.SD, as.character)]
  setnames(cache, c("gbif_status", "gbif_rank"), c("status", "rank"), skip_absent = TRUE)
  cache <- rbind(cache, m, fill = TRUE)
  fwrite(cache, cache_file)
}
setnames(cache, c("status", "rank"), c("gbif_status", "gbif_rank"), skip_absent = TRUE)
cl <- merge(cl, cache, by = c("name_source", "kingdom_hint"), all.x = TRUE)
# A checklist name counts as matched only if GBIF resolved it to a species-level key
# with an EXACT or FUZZY match (HIGHERRANK = genus only -> unmatched, reported).
cl[, gbif_matched := !is.na(speciesKey) & matchType %in% c("EXACT", "FUZZY") &
                     !is.na(gbif_rank) & gbif_rank %in% c("SPECIES", "SUBSPECIES", "VARIETY", "FORM")]
for (g in unique(cl$group)) {
  fwrite(cl[group == g], file.path(cl_dir, paste0("checklist_", tolower(gsub(" ", "_", g)), ".csv")))
}
fwrite(cl, file.path(cl_dir, "checklists_harmonised.csv"))

src <- data.table(
  group = c("Mammals", "Reptiles", "Vascular plants", "Birds", "Amphibians"),
  source = c("Mammal Diversity Database v2.5", "The Reptile Database", "World Checklist of Vascular Plants",
             "Avibase (Clements 2026 taxonomy)", "AmphibiaWeb"),
  identifier = c("doi:10.5281/zenodo.21654811", "reptile-database.reptarium.cz advanced search location=Eritrea",
                 "sftp.kew.org/pub/data-repositories/WCVP/wcvp.zip (2026-06-04), TDWG L3 = ERI",
                 "avibase.bsc-eoc.org/checklist.jsp?region=ER (page saved in browser)",
                 "amphibiaweb.org/cgi/amphib_query?rel-isocc=like&where-isocc=Eritrea (page saved in browser)"),
  accessed = rep("2026-12-19", 5),
  licence = c("CC BY 4.0", "check terms before redistribution", "CC BY 4.0", "check terms", "check terms"))
fwrite(src, file.path(cl_dir, "checklist_sources.csv"))

cat("\n================ CHECKLISTS ================\n")
print(cl[, .(species = .N, matched_to_gbif = sum(gbif_matched)), by = .(group, status)][order(group, status)])
cat("\nUnmatched names are listed in the checklist_<group>.csv files (gbif_matched = FALSE).\n")
