# Preliminary methods (DRAFT — do not finalise until the official download and checklists are in hand)

## Study area
Eritrea, national boundary from geoBoundaries (ADM0, CC-BY). Marine records: territorial waters / EEZ as a separate stratum (Marine Regions), reported separately from terrestrial records.

## Data
1. GBIF occurrence download, predicate `country = ER`, full Darwin Core Archive, cited by DOI.
2. Checklists: birds (Avibase / Clements country list), mammals (Yalden et al. 1996 + updates), reptiles (Reptile Database country query), amphibians (AmphibiaWeb / Amphibian Species of the World), plants (Flora of Ethiopia and Eritrea, if obtainable).
3. Environment: elevation (SRTM/Copernicus GLO-90), climate (WorldClim 2.1 or CHELSA), ecoregions (RESOLVE 2017), roads and settlements (OpenStreetMap via geofabrik).

## Cleaning (each step logged with counts)
1. Keep species-rank records with accepted backbone names.
2. Remove LIVING_SPECIMEN, FOSSIL_SPECIMEN and GPS-telemetry datasets. Report them separately.
3. CoordinateCleaner: zeros, equal lat/lon, country centroids, capitals, institutions, sea (terrestrial taxa only), outliers.
4. Coordinate uncertainty > 10 km removed (sensitivity at 5 and 25 km).
5. Exact duplicates removed (species × coordinates × date).

## Analyses
- **RQ1:** counts by basis of record, class and publisher country; Gini or Lorenz curve of records across datasets.
- **RQ2:** records per decade by group; proportion of historical-only species by group with bootstrap CIs.
- **RQ3:** records and species per 0.5° and 1° cell; share held by the top 5% of cells. Environmental coverage = compare the distribution of sampled-cell elevation and aridity against all national cells (Kolmogorov–Smirnov test plus overlaid density plots). sampbias for roads, towns and coastline.
- **RQ4:** completeness = species with ≥1 valid record ÷ checklist species, for all time and for ≥1991 separately. Optional per-cell completeness (KnowBR / Chao estimators) only where cells have enough records. Triage suggests few cells qualify, so this is a sensitivity analysis, not a headline result.

## What we deliberately will NOT do
No species distribution modelling and no causal claims about why data are missing. Models of "drivers" of sampling are limited to the descriptive accessibility analysis (sampbias).

## Expected figures
1. Study area map with sampled cells. 2. Records per decade by group. 3. Completeness by group (all-time vs post-1990). 4. Environmental coverage density plots. 5. Provenance (publisher country).
