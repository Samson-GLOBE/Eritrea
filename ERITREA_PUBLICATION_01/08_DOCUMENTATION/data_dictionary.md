# Data dictionary (v0.1 — will be finalised after the official download)

## Raw GBIF occurrence fields used (Darwin Core terms)
| Field | Meaning | Used for |
|---|---|---|
| gbifID | GBIF record identifier | tracking exclusions |
| datasetKey / datasetName | source dataset | provenance (RQ1), telemetry exclusion |
| publishingOrgKey / publishingCountry | publisher and its country | provenance. **Warning:** triage suggests eBird records show publishingCountry = ER (6,443 records), which does not mean an Eritrean publisher. Use publisher country from the organisation API |
| basisOfRecord | specimen / observation / living specimen etc. | RQ1; exclusion of LIVING_SPECIMEN and FOSSIL_SPECIMEN |
| kingdom, phylum, class, order, family, genus, species, speciesKey | GBIF backbone taxonomy | RQ1, RQ4 |
| taxonRank | rank of identification | exclude above species level for species metrics |
| decimalLatitude / decimalLongitude | WGS84 coordinates | RQ3 |
| coordinateUncertaintyInMeters | positional uncertainty | exclusion threshold (proposed > 10 km; sensitivity run at 5 km and 25 km) |
| year, month, eventDate | collection or observation date | RQ2 |
| issue | GBIF quality flags | cleaning |
| license | CC0 / CC-BY / CC-BY-NC | data statement |

## Derived variables (created by scripts)
| Variable | Definition |
|---|---|
| era | pre-1950, 1950–1990, 1991–2009, 2010–present (1991 = independence; dates are a working choice) |
| historical_only | species with ≥1 dated record ≤1990 and none ≥1991 |
| cell_id_050 / cell_id_100 | 0.5° and 1° grid cell IDs (WGS84). Equal-area grid as sensitivity check |
| n_records_cell, n_species_cell | per-cell counts after cleaning and duplicate removal |
| dup_flag | same species + coordinates (4 dp) + date |
| excluded, exclusion_reason | 0/1 + text, one reason per record |
| on_checklist | species matched to the national checklist after name harmonisation |

## Note on GBIF keys (2026)
GBIF's backbone now uses alphanumeric keys (e.g. speciesKey `TVGD` for *Chelonia mydas*). Always read speciesKey and usageKey as **text**, never as numbers.

## Checklist files (02_DATA/external_data/checklists/)
| Column | Meaning |
|---|---|
| group | Mammals / Reptiles / Vascular plants (birds, amphibians pending) |
| name_source | name exactly as in the source checklist |
| status | certain (native, confirmed) / uncertain / introduced / extinct |
| speciesKey, canonicalName, matchType | GBIF backbone match (cached in gbif_name_match_cache.csv) |
| gbif_matched | TRUE if matched to a species-level GBIF key (EXACT or FUZZY) |
