# Decision log
Settled decisions are not reopened without new evidence.

| ID | Date | Decision | Evidence / reason | Status |
|---|---|---|---|---|
| D-001 | 2026-11-21 | Modify (option B) the GBIF-bias topic rather than abandon it | Feasibility Good; novelty Moderate (national scale is new, the method is established); a fee-free journal publishes this genre | Accepted 2026-11-23 |
| D-002 | 2026-11-21 | Narrow from 8 questions to 4 (RQ1–RQ4) | Several original questions were trivial or untestable in Eritrea (see research_questions.md) | Proposed |
| D-003 | 2026-11-21 | No "first study" claim. Allowed wording: "to our knowledge, the first national-scale assessment of GBIF-mediated data for Eritrea" | Search covered GBIF literature tracking (14 papers covering ER), web and Scholar-type searches. No Eritrea-specific audit found, but the search was not exhaustive | Proposed |
| D-004 | 2026-11-21 | Primary data = official GBIF occurrence download (Darwin Core Archive) with DOI, not API paging | DOI citation is required by GBIF and journals. API paging was throttled during triage | DONE 2026-12-19: GBIF.org (19 Dec 2026) https://doi.org/10.15468/dl.w85pdy, key 0009947-261214114630708, 40,215 records |
| D-005 | 2026-11-21 | Exclude from core analyses: LIVING_SPECIMEN (germplasm), FOSSIL_SPECIMEN, GPS telemetry datasets. Report them separately | They do not represent wild-occurrence sampling. Telemetry is one study's tracked individuals | Proposed |
| D-006 | 2026-11-21 | Primary target journal: Biodiversity Informatics (Biodiversity Diagnoses section) | No author fees; publishes national data-gap diagnoses (e.g., Benin plants 2016; NW Mexico reptiles 2025) | Proposed |
| D-007 | 2026-11-21 | New private GitHub repo `eritrea-eco-intelligence`. Existing repos untouched | No research repo exists among the 8 repos. `SDM` is a separate project | Approved 2026-12-19; Samson creates the empty repo, Claude pushes |
| D-008 | 2026-12-19 | Scope = Animalia, Plantae, Fungi. Chromista, bacteria, viruses and records without a kingdom are excluded (521 records) | Checklist benchmarks exist only for these groups | Proposed |
| D-009 | 2026-12-19 | Capital-centroid buffer reduced from 10 km (default) to 1 km | A 10 km buffer would delete genuine Asmara records. 1 km still removes city-centre georeferences (e.g. 455 records at 15.324 N, 38.926 E) | Proposed; sensitivity check later |
| D-010 | 2026-12-19 | Flag, don't delete: every record keeps its flags in occ_flagged_all.csv. Two analysis sets: species_core (RQ1, RQ2, RQ4) and spatial_terrestrial (RQ3) | Temporal and taxonomic questions don't need coordinates; dropping ungeoreferenced records would discard most plant specimens | Proposed |
| D-011 | 2026-12-19 | Whole-degree coordinates (70 in spatial set) are flagged, not removed | Removal decided in a sensitivity analysis | Proposed |
| D-012 | 2026-12-19 | Realm from WoRMS flags: marine = isMarine and not freshwater/terrestrial; land set excludes marine species; marine records kept in occ_spatial_marine.csv | Without this, coastal fish and molluscs inflated 'land' cells (e.g. 732 Teleostei records) | Proposed |
| D-013 | 2026-12-19 | Grid resolution 0.5 degrees for Figure 2; 1-degree version as sensitivity | 0.5 degrees gives 79 cells touching Eritrea, enough to show gaps without most cells being empty | Proposed |
