# GBIF triage audit — Eritrea (country = ER)
Source: live GBIF API, queried 2026-11-21. **PRELIMINARY**: no DOI and no cleaning beyond GBIF's own flags. Raw facet JSONs are in this folder.

| Metric | Value |
|---|---|
| Total occurrence records | 38,582 |
| With coordinates | 17,062 |
| With coordinates and no GBIF geospatial issue | 16,851 |
| Species (all records / coordinate-clean) | 5,709 / 2,775 |
| Basis of record | Preserved specimen 25,519; human observation 7,251; living specimen 2,639; machine observation 1,197; other ~2,000 |
| Kingdoms | Animalia 21,115; Plantae 16,395; Fungi 571 |
| Top classes | Aves 9,342; Magnoliopsida 8,500; Liliopsida 6,908; Insecta 2,904; Gastropoda 1,923; Amphibia 655; Mammalia 617; Squamata 496 |
| Records by year | ≤1899: 4,057 · 1900–49: 7,022 · 1950–90: 6,972 · 1991–2009: 5,835 · 2010–19: 2,906 · 2020–26: 1,341 · no year: ~10,450 |
| Species with dated records ≤1990 | 3,915, of which **3,331 (85%) have no record from 1991 onward** |
| Records 2010–2026 | 4,247; Aves 3,112 (73%). eBird 1,866 + BirdMap GPS tracking of European-breeding migrants 1,024 = 68% |
| Spatial (0.5° cells, clean coords) | 91 occupied cells. Top 1 = 18.5%, top 5 = 60.5%, top 10 = 78.6% of records. 29 cells < 10 records |
| Top cells | 15.0–15.5 N / 38.5–39.0 E (Asmara area); 15.5–16 N / 39–39.5 E (eastern escarpment–Massawa corridor) |
| Publishing countries | US 9,977; ER 6,443 (likely eBird attribution, see data_dictionary); GB 4,901; SE 4,528; NL 2,876 |
| Licences | CC-BY 22,287; CC0 11,448; CC-BY-NC 4,847 |
| Non-wild sources to exclude | Svalbard Global Seed Vault 1,374; Nordic Genetic Resources 1,237; crop wild relatives DB 968 (check); GPS tracking 1,058 |
| Common flags | COORDINATE_ROUNDED 6,040; TAXON_MATCH_HIGHERRANK 1,790; COUNTRY_COORDINATE_MISMATCH 183 |

Comparison: GBIF's Ethiopia report lists ~695,000 bird records alone (GBIF Country Report ET).
