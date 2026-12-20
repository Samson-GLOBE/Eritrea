# ERITREA_PUBLICATION_01

Part of the **Eritrea Eco-Intelligence** research programme (Samson; GLOBE Erasmus Mundus MSc).

**Working title (revised 2026-11-21):**
*What do open biodiversity data know about Eritrea? Spatial, temporal, taxonomic and environmental gaps in GBIF-mediated occurrence records*

**Status (2026-12-20):** Analyses complete; manuscript draft and submission package ready; waiting for author details, code DOI and final author read (see `07_PUBLICATION/submission_checklist.md`).

## Folder map
| Folder | Contents |
|---|---|
| 00_PROJECT_MANAGEMENT | charter, research questions, decision log, task tracker, timeline |
| 01_LITERATURE | search strategy, literature database (CSV), reading notes |
| 02_DATA/raw | **Never edited.** Official GBIF download (DwC-A zip) + checklists as received |
| 02_DATA/metadata | download DOI, query, date, licence, record counts |
| 02_DATA/processed | cleaned outputs written only by scripts |
| 02_DATA/external_data | boundaries, elevation, climate, roads |
| 03_SCRIPTS | R scripts, numbered in run order |
| 04_ANALYSIS | intermediate analysis outputs (incl. triage API snapshots) |
| 05_RESULTS | final tables and figures |
| 06_MANUSCRIPT | drafts (written only after analysis) |
| 07_PUBLICATION | journal notes, submission checklist |
| 08_DOCUMENTATION | this README, reproducibility notes, data dictionary |

## Rules
1. Raw data are never overwritten. Every exclusion is done in a script and logged.
2. All paths are relative to the project root (use an RStudio Project `.Rproj` at the root).
3. Triage numbers in `04_ANALYSIS/` come from the live GBIF API on 2026-11-21. They are **preliminary** and will be replaced by numbers from the official, DOI-citable download.
4. Labels used throughout: VERIFIED / PRELIMINARY / HYPOTHESIS / AI-SUGGESTION / RESULT.

## How to run (once the data are downloaded)
1. Open `ERITREA_PUBLICATION_01.Rproj` in RStudio.
2. Run `03_SCRIPTS/data_download/01_gbif_download.R` (needs GBIF credentials in `.Renviron`; see the script header).
3. Run the remaining scripts in numeric order (see `reproducibility.md`).
4. Rebuild the manuscript: `python 06_MANUSCRIPT/build_manuscript.py` (needs pandoc).
