# Project charter — Publication 01
Created 2026-11-21 · Owner: Samson · Status: APPROVED TO PROCEED (modified scope), pending Samson's confirmation

## Working title
What do open biodiversity data know about Eritrea? Spatial, temporal, taxonomic and environmental gaps in GBIF-mediated occurrence records

## Background
Eritrea (~121,000 km²; highlands, the eastern escarpment, western lowlands, the Danakil and the Red Sea coast and islands) is part of the Eastern Afromontane and Horn of Africa biodiversity hotspots. National reports say species knowledge is incomplete and mostly historical (NBSAP; CBD 6th National Report 2019; updated NBSAP 2026–2030). Eritrea appears in global and continental assessments of data gaps (Meyer et al. 2015; Oliver et al. 2021; Ganglo preprint on African plants), but our searches found no national-scale assessment of what GBIF holds for Eritrea.

## Scientific problem
Conservation planning, Red Listing and species distribution modelling for Eritrea increasingly depend on open occurrence data. Nobody has documented where, when and for which taxa those data exist, or how far they fall short of the national species lists. Users therefore cannot judge which analyses the data can support.

## Preliminary research questions (see research_questions.md)
RQ1 Composition and provenance · RQ2 Temporal decay · RQ3 Spatial and environmental coverage · RQ4 Taxonomic completeness against national checklists

## Potential contribution
- The first published national-resolution audit of GBIF data for Eritrea (claim worded cautiously; see decision_log D-003).
- A quantified "historical-only" knowledge problem: most species are known from GBIF only from records made before 1991.
- Checklist-based completeness by taxonomic group, with the species and regions to prioritise for data mobilisation or survey.
- A cleaned, reproducible workflow and dataset that later Eritrea projects can reuse.

## Target deliverable
A "Biodiversity Diagnoses" paper for *Biodiversity Informatics* (no fees). Fallbacks are listed in 07_PUBLICATION.

## Timeline
30–40 working days (see project_timeline.md). The checklist step (RQ4) is the main schedule risk.

## Risks
| Risk | Likelihood | Mitigation |
|---|---|---|
| Reviewers call it "descriptive, small data" | High | Add the checklist completeness and environmental-coverage analyses; target a journal that publishes national diagnoses |
| National checklists are not available in machine-readable form | Medium–high | Birds: Avibase/Clements. Reptiles: Reptile Database. Mammals: published checklist. Plants: limit to family level or a subset |
| Germplasm, GPS tracking and duplicate records inflate counts | Certain | Explicit exclusion rules plus a sensitivity analysis |
| Coordinates are wrong (country-centroid points, records that fall in the sea) | Certain | CoordinateCleaner, plus manual review of flagged records |
| Coursework limits available time | High | 2–3 h per session; timeline allows extension |
| No APC waiver (Samson's affiliation is European) | Certain | Target fee-free venues; check URJC/ULisboa publisher agreements |
