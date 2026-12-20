# =============================================================================
# 09_provenance.R — RQ1: what kinds of records are they, and who holds them?
# Project: ERITREA_PUBLICATION_01
#
# WHY (plain language)
#   Knowing WHO holds Eritrea's biodiversity data matters: if almost all
#   records sit in museums abroad, improving knowledge in Eritrea depends on
#   those institutions sharing (and digitising) their collections.
#
# WHAT IT DOES
#   1. Looks up, for every dataset in the download, the publishing
#      organisation and its country (GBIF API; cached so it runs offline later).
#      Note: the record field "publishingCountry" is NOT used, because for
#      eBird it reports the country of observation, not of the publisher.
#   2. Summarises the species-core records by basis of record, publisher
#      country, top datasets, licence, and era.
#
# INPUT : 02_DATA/processed/occ_species_core_realm.csv
# CACHE : 02_DATA/external_data/gbif_dataset_publishers.csv
# OUTPUT: 05_RESULTS/tables/table5_provenance_*.csv
# =============================================================================

suppressPackageStartupMessages({ library(data.table); library(jsonlite); library(here) })
source(here("03_SCRIPTS", "R", "helpers.R"))
tab_dir <- here("05_RESULTS", "tables")
`%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a   # (built into R >= 4.4)

core <- assign_group(fread(here("02_DATA", "processed", "occ_species_core_realm.csv"),
                           colClasses = list(character = c("gbifID", "speciesKey"))))

# ---- 1. Publisher lookup (cached) ---------------------------------------------
cache <- here("02_DATA", "external_data", "gbif_dataset_publishers.csv")
keys <- unique(core$datasetKey)
pub <- if (file.exists(cache)) fread(cache) else data.table(datasetKey = character())
todo <- setdiff(keys, pub$datasetKey)
if (length(todo) > 0) {
  message("Looking up ", length(todo), " datasets in the GBIF API...")
  get_json <- function(url) {
    for (i in 1:4) {
      x <- tryCatch(fromJSON(url), error = function(e) NULL)
      if (!is.null(x)) return(x)
      Sys.sleep(2 * i)
    }
    NULL
  }
  new <- rbindlist(lapply(todo, function(k) {
    d <- get_json(paste0("https://api.gbif.org/v1/dataset/", k))
    if (is.null(d)) return(data.table(datasetKey = k))
    o <- get_json(paste0("https://api.gbif.org/v1/organization/", d$publishingOrganizationKey))
    data.table(datasetKey = k, dataset_type = d$type %||% NA_character_,
               publisher = o$title %||% NA_character_, publisher_country = o$country %||% NA_character_)
  }), fill = TRUE)
  new[, lookup_date := as.character(Sys.Date())]
  pub <- rbind(pub, new, fill = TRUE)
  fwrite(pub, cache)
}
core <- merge(core, pub[, .(datasetKey, publisher, publisher_country)], by = "datasetKey", all.x = TRUE)

# ---- 2. Summaries ------------------------------------------------------------------
n <- nrow(core)
share <- function(dt, by) {
  out <- dt[, .(records = .N, species = uniqueN(species)), by = by][order(-records)]
  out[, pct_records := round(100 * records / n, 1)]
  out
}
t_basis   <- share(core, "basisOfRecord")
t_country <- share(core, "publisher_country")
AFRICA <- c("DZ","AO","BJ","BW","BF","BI","CV","CM","CF","TD","KM","CD","CG","CI","DJ","EG","GQ","ER","SZ","ET",
            "GA","GM","GH","GN","GW","KE","LS","LR","LY","MG","MW","ML","MR","MU","MA","MZ","NA","NE","NG","RW",
            "ST","SN","SC","SL","SO","ZA","SS","SD","TZ","TG","TN","UG","EH","ZM","ZW","RE","YT","SH")
t_country[, region := fcase(publisher_country == "ER", "Eritrea",
                            publisher_country %in% AFRICA, "Other African",
                            is.na(publisher_country) | publisher_country == "ZZ", "Unknown/international",
                            default = "Outside Africa")]
t_region  <- t_country[, .(records = sum(records), pct_records = sum(pct_records)), by = region][order(-records)]
t_data    <- share(core, c("datasetTitle", "publisher", "publisher_country"))[1:15]
t_licence <- share(core, "license")
t_era_basis <- dcast(core[, .N, by = .(era, basisOfRecord)], era ~ basisOfRecord, value.var = "N", fill = 0)
t_group   <- core[, .(records = .N, species = uniqueN(species)), by = group][order(-records)]
t_group[, pct_records := round(100 * records / n, 1)]

fwrite(t_basis,     file.path(tab_dir, "table5_provenance_basis_of_record.csv"))
fwrite(t_country,   file.path(tab_dir, "table5_provenance_publisher_country.csv"))
fwrite(t_region,    file.path(tab_dir, "table5_provenance_publisher_region.csv"))
fwrite(t_data,      file.path(tab_dir, "table5_provenance_top15_datasets.csv"))
fwrite(t_licence,   file.path(tab_dir, "table5_provenance_licence.csv"))
fwrite(t_era_basis, file.path(tab_dir, "table5_provenance_era_by_basis.csv"))
fwrite(t_group,     file.path(tab_dir, "table5_records_by_group.csv"))

cat("\n================ PROVENANCE (RQ1) ================\n")
cat("Species-core records:", n, " datasets:", uniqueN(core$datasetKey),
    " publishers:", uniqueN(core$publisher), "\n\n")
print(t_basis); cat("\n"); print(t_region); cat("\n"); print(t_country[1:10]); cat("\n")
print(t_data[, .(records, pct_records, datasetTitle = substr(datasetTitle, 1, 60), publisher_country)])
cat("\n"); print(t_licence); cat("\n"); print(t_group)
