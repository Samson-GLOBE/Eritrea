# =============================================================================
# 01_gbif_download.R — request the official, citable GBIF download for Eritrea
# Project: ERITREA_PUBLICATION_01
#
# BEFORE RUNNING (one-time setup):
#   1. Create a free account at https://www.gbif.org (top right: "Login" > register).
#   2. In RStudio run:  usethis::edit_r_environ()   and add these 3 lines:
#        GBIF_USER=your_username
#        GBIF_PWD=your_password
#        GBIF_EMAIL=your_email
#      Save the file and restart R (Session > Restart R).
#      Never put the password in this script or on GitHub.
#   3. Open the project's .Rproj file so relative paths work.
# =============================================================================

# ---- 0. Packages ------------------------------------------------------------
needed <- c("rgbif", "here")
missing <- needed[!needed %in% rownames(installed.packages())]
if (length(missing) > 0) install.packages(missing)
library(rgbif)
library(here)

# ---- 1. Check credentials ---------------------------------------------------
if (Sys.getenv("GBIF_USER") == "") {
  stop("GBIF credentials not found. Follow step 2 in the header, then restart R.")
}

# ---- 2. Request the download --------------------------------------------------
# All records for Eritrea; NO filters here. Filtering happens later in scripts,
# so the raw data stay complete and every exclusion is documented.
dl_request <- occ_download(
  pred("country", "ER"),
  format = "DWCA"
)
print(dl_request)

# ---- 3. Wait for GBIF to prepare it (usually minutes) -----------------------
occ_download_wait(dl_request)

# ---- 4. Fetch into the RAW folder (never edited afterwards) ------------------
raw_dir <- here("02_DATA", "raw")
dir.create(raw_dir, showWarnings = FALSE, recursive = TRUE)
zip_path <- occ_download_get(dl_request, path = raw_dir, overwrite = FALSE)

# ---- 5. Record metadata for reproducibility ----------------------------------
meta <- occ_download_meta(dl_request)
meta_lines <- c(
  paste("download_key:", meta$key),
  paste("doi:", meta$doi),
  paste("created:", meta$created),
  paste("total_records:", meta$totalRecords),
  paste("license:", meta$license),
  paste("file:", basename(zip_path)),
  paste("script: 03_SCRIPTS/data_download/01_gbif_download.R"),
  paste("R_session_date:", Sys.Date())
)
writeLines(meta_lines, here("02_DATA", "metadata", "gbif_download_metadata.txt"))
cat("\nDONE. Cite as:", gbif_citation(meta)$download, "\n")
cat("Upload 02_DATA/metadata/gbif_download_metadata.txt and the zip to Claude.\n")
