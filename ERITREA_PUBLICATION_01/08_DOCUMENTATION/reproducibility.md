# Reproducibility

## Run order (open ERITREA_PUBLICATION_01.Rproj first; click Source on each)
| Script | Purpose | Internet? | Time |
|---|---|---|---|
| data_download/01_gbif_download.R | Official GBIF download (doi:10.15468/dl.w85pdy) | yes | minutes |
| R/02_clean_data.R | Cleaning + cleaning log (Table S1) | first run (boundary) | <1 min |
| R/03_habitat_split.R | Marine vs land (WoRMS; cached lookup) | only if cache deleted | seconds |
| R/04_figures_time_space.R | Fig. 1, Fig. 2, Table 1 | no | seconds |
| R/05_build_checklists.R | National checklists (MDD, Reptile DB, WCVP, Avibase, AmphibiaWeb) | first run (MDD, WCVP) | 3–8 min |
| R/06_reconcile_names.R | Name crosswalk (Table S4) | no | ~1 min |
| R/07_completeness.R | Table 3 | no | seconds |
| R/08_environmental_coverage.R | Table 2, Fig. 3, Fig. 4 (sampbias) | first run (elevation, WorldClim) | ~2 min |
| R/09_provenance.R | Provenance tables, Table S5 | only if cache deleted | seconds (8 min uncached) |
| R/10_sensitivity.R | Table S2 | no | ~1 min |
| 06_MANUSCRIPT/build_manuscript.py | Assembles manuscript_draft.md/.docx from text + result tables | no | seconds |

## Cached external lookups (kept in the repository, dated)
- 02_DATA/external_data/worms_habitat_lookup.csv (WoRMS, 2026-12-19)
- 02_DATA/external_data/checklists/gbif_name_match_cache.csv (GBIF backbone, 2026-12-19)
- 02_DATA/external_data/gbif_dataset_publishers.csv (GBIF registry, 2026-12-19)
- 02_DATA/external_data/checklists/raw/*.html (Reptile Database, Avibase, AmphibiaWeb pages saved 2026-12-19)

## Verified
- Scripts 02–07 gave identical results on Windows / R 4.6.1 (Samson) and Linux / R 4.3.3 (independent run).
- Scripts 08–10 run on Linux / R 4.3.3; **to do: run once on Samson's PC and paste sessionInfo() below.**

## Package versions on Samson's PC
(paste the output of sessionInfo() after running script 10)
