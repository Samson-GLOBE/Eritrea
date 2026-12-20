---
title: "Historical, highland and roadside: a national assessment of gaps in open biodiversity occurrence data for Eritrea"
---

**[AUTHOR NAME — to be completed by Samson]**^1^

^1^ [Affiliation — to be confirmed: Global Change Ecology and Biodiversity Management (GLOBE) Erasmus Mundus Joint Master, Universidad Rey Juan Carlos, Móstoles, Madrid, Spain]

Correspondence: [e-mail] · ORCID: [ORCID iD]

Section: Biodiversity Diagnoses

# Abstract

Open occurrence data aggregated by the Global Biodiversity Information Facility (GBIF) are widely used to map species and plan conservation, yet their coverage is poorest where independent information is scarcest. We assessed all 40,215 GBIF records for Eritrea, a country of c. 120,800 km² spanning cool highlands, hot arid lowlands and a long Red Sea coast, using a documented, reproducible workflow. After cleaning, 31,676 records of 5,604 species remained, but only 8,907 land records had usable coordinates. No record was published by an organisation in Eritrea; 98.6% were published from outside Africa. Of 3,962 species recorded up to 1990, 85.1% had no GBIF record since, including 93.7% of vascular plants but only 17.1% of birds, whose recent coverage comes largely from eBird. Only 0.5% of one-kilometre land cells held a record. Land below 1,000 m covers 72.1% of the country but held 38.8% of sampled cells, whereas the 2,000–2,500 m band covers 4.0% of the area but held 28.8%; areas receiving 100–200 mm of rain were sampled at one-tenth of their areal share, and the sampling rate halved every 4.8 km from a road. GBIF held at least one record for 88.6% of regularly occurring birds, 79.4% of native vascular plants, 58.8% of amphibians, 53.2% of reptiles and 51.4% of mammals listed in national checklists, but only 6.0% of plants and 15.9% of mammals had been recorded since 1991. These results were robust to alternative cleaning choices, grid sizes and cut-off years. Open data for Eritrea are thus largely historical, highland- and road-biased, and held abroad. Mobilising existing collections, publishing new national data and surveying the arid lowlands would do most to close these gaps; meanwhile, absences in GBIF should be read as absences of data, not of species.

**Keywords:** biodiversity informatics; digital accessible knowledge; GBIF; Horn of Africa; sampling bias; Wallacean shortfall; data gaps; Eritrea

# Introduction

Occurrence records, observations of a species at a place and time, are the raw material for species distribution models, extinction-risk assessments, protected-area planning and monitoring (Meyer et al. 2015; Hughes et al. 2021). Most such records now reach users through the Global Biodiversity Information Facility (GBIF), which aggregates natural history collections, surveys and citizen-science observations. Their usefulness depends on how well they represent the places, environments, time periods and taxa that users care about. Gaps in that representation correspond to two of the "shortfalls" that limit large-scale biodiversity knowledge: the Wallacean shortfall in knowledge of distributions and the Linnean shortfall in knowledge of which species exist (Hortal et al. 2015).

These gaps are not random. Records accumulate near roads, towns and research institutions (Reddy and Dávalos 2003; Kadmon et al. 2004; Monsarrat et al. 2019; Zizka et al. 2021), in wealthier countries, and for charismatic groups such as birds (Troudet et al. 2017; Hughes et al. 2021). Their temporal structure is also uneven: in many regions, collecting peaked decades ago and has since declined, while recent records come increasingly from citizen science (Boakes et al. 2010; Amano et al. 2016; Bowler et al. 2022). Treating such data as if they were a representative sample can bias estimates of species distributions and trends (Beck et al. 2014; Bowler et al. 2025), and biased information can misdirect conservation (García-Roselló et al. 2023).

Africa contributes a small share of global occurrence data relative to its biodiversity, and its records are concentrated in a few countries (Küper et al. 2006; Stropp et al. 2016; Farooq et al. 2021; Ganglo 2026). In East Africa, data relevant to wildlife monitoring are unevenly available across countries and taxa (Moreno et al. 2023). Country-level assessments of "digital accessible knowledge" have shown where national data are weakest and where survey or data mobilisation would be most valuable, for example for plants in Benin and Ghana (Ganglo and Kakpo 2016; Asase and Peterson 2016), birds in western Africa (Freeman and Peterson 2019), mammals in Mozambique (Neves et al. 2019) and terrestrial fauna in Namibia (Lessa et al. 2024). Such national assessments matter because conservation planning, reporting under international agreements and most research funding operate at country level.

Eritrea illustrates the problem well. The country extends from the northern end of the Ethiopian highlands, where Asmara lies above 2,300 m, down an escarpment to hot lowlands in the west and east, the Danakil region in the south-east, and the Red Sea coast and islands. Much of what is known about its biota comes from collecting during the colonial period and from regional works covering Ethiopia and Eritrea together, such as the *Flora of Ethiopia and Eritrea* (Demissew et al. 2021), catalogues of mammals (Yalden et al. 1996), an annotated checklist of amphibians and reptiles (Largen 1997), checklists and an atlas of birds (Smith 1957; Ash and Atkins 2009), and records scattered in museums abroad (Gippoliti 2020). Taxonomic work continues (e.g. Brhane et al. 2026), but Eritrea's own biodiversity strategy notes that national species lists are "mostly historical" and that recent records are few (State of Eritrea 2000). An updated national assessment lists 84 terrestrial mammal, 516 terrestrial bird, 101 terrestrial reptile, 27 amphibian and 2,508 plant species (Ministry of Land, Water and Environment 2025), but does not evaluate how much of this diversity is represented in open, georeferenced data.

Eritrea appears in global and continental analyses of data coverage (Meyer et al. 2015; Oliver et al. 2021), but, to our knowledge, no study has examined GBIF-mediated data for the country in detail. Here we provide that national diagnosis. We ask: (1) What kinds of records exist for Eritrea in GBIF, and who publishes them? (2) How recent is the knowledge they contain, and which groups are known mainly from historical records? (3) Where, and in which environments, have records been collected, and how strongly does sampling follow accessibility? (4) How much of Eritrea's known fauna and flora do the records cover, as judged against independent national checklists?

# Materials and Methods

## Study area

We used the national boundary of Eritrea from geoBoundaries (gbOpen, ADM0, boundary ID ERI-ADM0-35143426; Runfola et al. 2020), which gives a land area of c. 120,800 km² including offshore islands. All analyses were run in R 4.6.1 (R Core Team 2026); the code was also run independently in R 4.3.3 on a different operating system and gave identical results. Scripts, a decision log and full session information are available in the project repository (see Data and Code Availability).

## Occurrence data

We downloaded all GBIF occurrence records with country code ER (Eritrea) as a Darwin Core Archive on 19 December 2026 (GBIF.org 2026), using the rgbif package (Chamberlain et al. 2026). The download contained 40,215 records. We did not filter the query, so that every exclusion is documented in our own cleaning log. Records were read without modifying the archive.

## Cleaning

We applied rules in a fixed order and recorded, for each record, the first rule it failed (Table S1). We first defined a *species-core* set of wild, species-level records: we kept Animalia, Plantae and Fungi; removed living specimens (botanic gardens and seed banks) and fossil specimens; removed four animal-tracking datasets, which consist of repeated positions of a few tagged individuals (identified by dataset titles referring to tracking, GPS, telemetry or satellite tagging); and removed records not identified to species. Infraspecific taxa were assigned to their species. Taxon names followed the GBIF backbone taxonomy at the time of download.

From the species-core set we derived a *spatial* set. We removed records without coordinates; records failing CoordinateCleaner tests for invalid, zero or equal coordinates (Zizka et al. 2019); records within 1 km of the country centroid or the capital, within 100 m of biodiversity institutions, or at GBIF headquarters; and records with a stated coordinate uncertainty above 10 km. We reduced the default 10 km capital buffer to 1 km because Asmara is both the capital and a genuine centre of sampling; a 1 km buffer still removed 455 records placed at a single city-centre coordinate. Records more than 2 km from Eritrean land were set aside rather than deleted. Within the spatial set we removed duplicates with the same species, coordinates (to four decimal places) and date, preferring preserved specimens. Records whose coordinates were whole degrees (n = 70) were flagged and tested in a sensitivity analysis.

To separate marine from terrestrial and freshwater taxa, we matched all species names to the World Register of Marine Species (WoRMS Editorial Board 2026) on 19 December 2026, accepting exact matches only. Species flagged as marine but not freshwater or terrestrial were treated as marine; all other species, including those absent from WoRMS, were treated as terrestrial or freshwater. Marine records were excluded from the land analyses and retained separately.

## Composition and provenance (question 1)

We summarised species-core records by basis of record, taxonomic group, licence and dataset. For each dataset we retrieved the publishing organisation and its country from the GBIF registry. We did not use the record-level field *publishingCountry*, because for the eBird dataset it reports the country of observation rather than of the publisher.

## Temporal coverage (question 2)

We counted records per decade for each taxonomic group. For each species with at least one dated record, we asked whether it had been recorded up to 1990 and whether it had been recorded from 1991 onwards. We call species with records only up to 1990 *historical-only*. The cut-off marks Eritrea's independence and divides the record into two periods of broadly comparable length within living memory; we tested cut-offs of 1980 and 2000 in the sensitivity analysis.

## Spatial and environmental coverage (question 3)

We counted land records and species in 0.5° grid cells (c. 55 × 55 km) touching Eritrea, and the share of records in the top 5% of cells. To compare sampled environments with those available, we used elevation (SRTM-derived, 30 arc-seconds) and WorldClim 2.1 mean annual temperature and annual precipitation at 30 arc-seconds (Fick and Hijmans 2017), obtained with the geodata package (Hijmans 2026). For every c. 1 km land cell, we recorded whether it contained at least one land record. We then compared, within bands of each variable, the share of Eritrea's area with the share of *sampled cells*. We counted cells rather than records so that a few intensively visited sites could not dominate. A sampling ratio (share of sampled cells divided by share of area) of 1 indicates sampling in proportion to area. We summarised differences between the distributions of sampled and all cells with the two-sample Kolmogorov–Smirnov statistic *D*. Because neighbouring cells are spatially autocorrelated, we report *D* as an effect size and do not interpret its *P* value.

We quantified accessibility bias with sampbias 2.0.0 (Zizka et al. 2021), which estimates, in a Bayesian framework, how the sampling rate declines with distance to roads, cities, airports and waterbodies (Natural Earth layers supplied by the package). We used a 0.05° grid restricted to Eritrea, 100,000 MCMC iterations with 20,000 discarded as burn-in, and a fixed random seed. The model expresses the sampling rate as proportional to exp(−*w d*), where *d* is distance in kilometres; we report posterior mean weights *w*, their 95% credible intervals, and the distance at which the rate halves (ln 2 / *w*).

## Checklist completeness (question 4)

We compiled independent national checklists for five groups: mammals from the Mammal Diversity Database version 2.5 (Burgin et al. 2018; Mammal Diversity Database 2026), keeping species whose country distribution included Eritrea and treating "Eritrea?" as uncertain; reptiles from a Reptile Database search for distribution "Eritrea" (Uetz et al. 2026; 94 species); amphibians from an AmphibiaWeb country query (AmphibiaWeb 2026; 17 species); birds from the Avibase checklist for Eritrea using the Clements 2026 taxonomy (Lepage et al. 2014; 588 species, of which we treated 86 rare or accidental species as vagrants and 3 as introduced); and vascular plants from the World Checklist of Vascular Plants (Govaerts et al. 2021), taking accepted species recorded in the TDWG level-3 area "ERI" and separating native, introduced and doubtful records. All checklists were accessed on 19 December 2026.

Checklist names were matched to the GBIF backbone. Checklist species matched only above species level were kept in the denominator under their original name. Because the same species can carry different names in different sources, we reconciled names in four documented ways: (i) for plants, through the WCVP synonymy; (ii) for mammals, through former names listed in the Mammal Diversity Database, accepted only within the same family and when one-to-one; (iii) for all groups, spelling variants within a genus (species epithets differing by at most two characters); and (iv) a short list of manual links with published sources, for splits and genus changes that the rules could not detect (Table S4). We tested, and rejected, matching on species epithets alone, because it paired unrelated species. For each checklist species we then recorded whether GBIF held at least one record of any kind, at least one georeferenced record, and at least one record from 1991 onwards. GBIF species absent from the checklists were listed for review but not interpreted as new national records.

## Sensitivity analyses

We repeated the key environmental results with coordinate-uncertainty thresholds of 5 km, 25 km and none; after removing whole-degree coordinates; and separately for preserved specimens and human observations. We repeated the concentration analysis with 1° grid cells, and the historical-only analysis with cut-off years of 1980 and 2000 and restricted to well-recorded species (at least five dated records up to 1990), to test whether the pattern merely reflects rare species known from single records (Table S2).

# Results

## Composition and provenance

Cleaning reduced the 40,215 downloaded records to 31,676 species-core records of 5,604 species from 405 datasets and 177 publishing organisations (Table S1). Most were preserved specimens (72.8%) or human observations (22.1%). Vascular plants (43.1% of records; 2,290 species) and birds (25.3%; 504 species) dominated, followed by fishes (8.5%), insects (7.4%) and molluscs (6.1%); mammals, amphibians and reptiles together contributed 4.6% of records.

No species-core record was published by an organisation based in Eritrea, and the GBIF registry listed no publishing organisation in the country. Publishers in the United States held 47.1% of records, followed by the United Kingdom (13.4%), the Netherlands (8.2%), Sweden (5.2%) and Italy (4.4%). Organisations outside Africa published 98.6% of records and other African countries 0.7%. The largest single dataset was the eBird Observation Dataset (20.0% of records), followed by collections of the Smithsonian National Museum of Natural History (9.7%) and the Royal Botanic Gardens, Kew (8.9%). Licences were CC BY (58.3%), CC0 (31.4%) and CC BY-NC (10.2%).

Coordinates were present for 83.7% of bird records but only 27.1% of vascular plant records. After cleaning and removal of marine taxa (5,365 records of 1,476 species; Table S3), the land spatial set contained 8,907 records of 1,879 species.

## Temporal coverage

Of the species-core records, 25,077 (79.2%) were dated, spanning 1802 to 2026. Records before 1950 numbered 11,281, those from 1950–1990 5,827, from 1991–2009 5,241, and from 2010 onwards only 2,728. Collecting histories differed sharply between groups (Fig. 1). Records of vascular plants peaked in the 1890s and 1900s, which together account for 7,256 records, and 79.7% of dated plant records predate 1950. Fish and mollusc records peaked in the 1960s and 1970s, whereas bird records were concentrated after 2000. Of the 2,728 records from 2010 onwards, 75.1% were birds and 67.2% came from eBird. Recent records of reptiles and amphibians came almost entirely from a single museum collection (California Academy of Sciences herpetology).

Of 3,962 species with at least one dated record up to 1990, 3,371 (85.1%) had no record from 1991 onwards (Table 1). This proportion was 93.9% for insects, 93.7% for vascular plants, 87.5% for mammals, 86.0% for molluscs and 80.5% for fishes, but 47.6% for reptiles, 36.4% for amphibians and 17.1% for birds. With cut-off years of 1980 and 2000, the overall proportion was 73.5% and 89.2% respectively. The pattern was not an artefact of rarely recorded species: among 1,213 species with at least five dated records up to 1990, 939 (77.4%) had no later record, including 89.4% of 832 well-recorded plant species (Table S2).

## Spatial and environmental coverage

Land records were highly concentrated (Fig. 2). Of 79 half-degree cells touching Eritrea, 28 (35.4%) held no land record, and the four cells with most records (5% of cells), covering Asmara and the Asmara–Massawa corridor, held 71% of records. With 1° cells, 26.9% of cells were empty and the top 5% held 71.1% of records.

Only 713 of 143,618 land cells of c. 1 km (0.5%) contained at least one record. Sampled cells were systematically higher, wetter and cooler than the country as a whole (Fig. 3; Table 2). Their median elevation was 1,554 m against 662 m for all cells (*D* = 0.384), their median annual rainfall 494 mm against 323 mm (*D* = 0.376), and their median mean annual temperature 21.4 °C against 26.4 °C (*D* = 0.484). Land below 1,000 m covers 72.1% of Eritrea but contained 38.8% of sampled cells (sampling ratios 0.63 below 500 m and 0.44 at 500–1,000 m). By contrast, the 2,000–2,500 m band covers 4.0% of the area but contained 28.8% of sampled cells (ratio 7.2) and 52.5% of records. Areas receiving 100–200 mm of rain a year cover 13.2% of the country but contained 1.3% of sampled cells (ratio 0.10). The hottest band (26–30 °C) covers 53.5% of the area but contained 14.3% of sampled cells (ratio 0.27).

Distance to roads was the strongest predictor of sampling in the sampbias model (Fig. 4). The posterior mean weight for roads was 0.144 per km (95% credible interval 0.139–0.149), implying that the relative sampling rate halves every 4.8 km away from a road. Weights for cities (0.027; halving distance 25.3 km), airports (0.011; 63.0 km) and waterbodies (0.006; 123.8 km) were much smaller.

These patterns were robust (Table S2). Across uncertainty thresholds from 5 km to no filter, the share of sampled cells below 1,000 m ranged from 38.6% to 40.2% and *D* for elevation from 0.372 to 0.388. Removing whole-degree coordinates changed neither. The lowland deficit appeared in preserved specimens alone (41.6% of sampled cells below 1,000 m; *D* = 0.350) and in human observations alone (37.2%; *D* = 0.426).

## Checklist completeness

GBIF held at least one record of most checklist species, but far fewer were georeferenced or recently recorded (Table 3). For regularly occurring birds, 88.6% of 499 species had a GBIF record, 82.6% a georeferenced record and 82.0% a record from 1991 onwards. For 1,838 native vascular plants, the corresponding values were 79.4%, 41.5% and 6.0%. For amphibians (17 species) they were 58.8%, 41.2% and 41.2%; for reptiles (94 species) 53.2%, 33.0% and 29.8%; and for mammals (107 species) 51.4%, 22.4% and 15.9%. Mammals without any GBIF record from Eritrea included large, conspicuous species such as the African elephant (*Loxodonta africana*), aardvark (*Orycteropus afer*), African wild ass (*Equus africanus*) and dugong (*Dugong dugon*).

Name reconciliation linked 12 GBIF species to checklist species (six through WCVP synonymy, one through a former mammal name, one spelling variant and four manual links; one automatic link was rejected on review). GBIF also contained species absent from the checklists: 720 vascular plants, 31 birds, 25 mammals, 17 reptiles and 10 amphibians. Of the 720 plant species, 387 are listed by WCVP for Ethiopia and 84 for Sudan, Djibouti, Somalia or Arabia but not for Eritrea.

# Discussion

Open biodiversity data for Eritrea are, in short, historical, highland and roadside, and they are held abroad. A user downloading GBIF records for the country will obtain many species names, but for most groups those names rest on collections made decades or more than a century ago, at a small fraction of sites, close to roads, in the cool and relatively wet highlands. These features are common to poorly documented regions (Boakes et al. 2010; Stropp et al. 2016; Hughes et al. 2021). What our national assessment adds is their magnitude for Eritrea and the fact that they compound one another: the environments most under-represented, the hot and dry lowlands that make up most of the country, are also those with the fewest recent records.

## Knowledge that has not been renewed

The temporal pattern is the clearest result. For plants, insects, mammals, molluscs and fishes, between 80% and 94% of species recorded up to 1990 have not been recorded in GBIF since. For plants this reflects the dominance of collections from around 1890–1910, and it is consistent with the Africa-wide decline in plant collecting during the twentieth century (Stropp et al. 2016). The absence of recent records does not mean that species have disappeared; it means that open data cannot tell. This distinction matters for every downstream use. Species distribution models built on such records describe where species occurred under past land use and climate; extinction-risk assessments that require recent evidence cannot draw on them; and apparent absences in the lowlands may simply reflect where nobody has looked.

Birds are the exception, and the reason is citizen science: two-thirds of all records since 2010 come from eBird (Sullivan et al. 2009). Similar shifts toward citizen-science data have been documented globally (Amano et al. 2016). This has made birds the best-documented group in Eritrea in both completeness and recency. Citizen-science bird data have their own geographic gaps, however (La Sorte and Somveille 2020), and in Eritrea human observations were, if anything, more concentrated in the highlands than specimens (Table S2). The near-dependence of recent reptile and amphibian records on a single museum collection shows how fragile current knowledge of other groups is.

## Where the gaps are

Sampling is concentrated where people can travel easily. The 4.8 km halving distance from roads is steep, and it is consistent with roadside bias reported for African birds (Reddy and Dávalos 2003), historical records in South Africa (Monsarrat et al. 2019) and plant data completeness across Africa, which correlates with road length (Ganglo 2026). Because Eritrea's main roads and towns lie largely in the highlands, accessibility and environment are confounded, and our analysis cannot separate them. In practice the outcome is the same: hot lowlands below 1,000 m and areas receiving 100–200 mm of rain are sampled at a fraction of their areal share. This matters beyond description. Models fitted to environmentally biased records tend to misestimate niches and extrapolate poorly into under-sampled conditions (Kadmon et al. 2004; Beck et al. 2014). For Eritrea, the under-sampled conditions are precisely the hot, arid ones that dominate the country.

## Who holds the data

That no GBIF record for Eritrea is published from within the country, and that almost all are published from Europe and North America, reflects the origin of the collections rather than a lack of national interest. It nonetheless has consequences: national institutions do not control, curate or easily benefit from the main open data on their own biodiversity. Two routes could change this. First, considerable material remains undigitised or unpublished, in Italian and other European museums (Gippoliti 2020) and in recent survey and taxonomic work (e.g. Brhane et al. 2026). Digitising such collections has been shown to improve both the quality and the coverage of Afrotropical data (Blades et al. 2025). Second, national institutions, field projects and university courses could publish their own observations, either through GBIF or through platforms such as eBird and iNaturalist that feed into it.

## What the checklists show

The checklist comparison gives a more cautious picture than raw species counts. GBIF "knows" four-fifths of Eritrea's native plants, but only two-fifths are georeferenced and 6% have been recorded since 1991. For mammals, about half the national list has no GBIF record from Eritrea at all, including species of evident conservation interest. The 720 plant species present in GBIF but absent from WCVP's Eritrea list deserve attention: more than half are listed by WCVP for neighbouring Ethiopia. Some may be genuine Eritrean occurrences missing from the checklist, while others may reflect misidentification, georeferencing errors or historical localities on today's border. We do not interpret them as new national records; they are a list for expert verification.

## Recommendations

Our results point to four practical steps, in order of cost. (1) Users of GBIF data for Eritrea should treat absences as missing data, report the age of the records they use, and account for environmental bias in models (Bowler et al. 2025). (2) Holders of Eritrean collections abroad, led by the institutions publishing most records, could prioritise digitising and georeferencing Eritrean specimens, especially plants, of which fewer than a third of records have coordinates. (3) New national data, from surveys, monitoring and teaching, could be published openly, ideally by Eritrean institutions. (4) Field effort, where possible, would yield most new information in the hot, arid lowlands far from roads, which are both the largest and the least documented part of the country. The reviewed lists of checklist species without recent records and of GBIF species missing from checklists (supplementary data) can serve as starting points for targeted survey and verification.

## Limitations

Our assessment covers GBIF-mediated data only. Published literature, grey literature and unpublished national data certainly contain further records, so our results describe open, digital accessible knowledge, not all knowledge. In particular, part of the apparent decline after 1990 may reflect recent surveys whose data have not been published, which is itself a data-sharing gap rather than evidence that no survey took place. The checklists differ in method and quality: the Reptile Database search depends on text distributions, AmphibiaWeb and Avibase lists may include species of uncertain status, and the WCVP Eritrea list derives largely from the *Flora of Ethiopia and Eritrea*. Name reconciliation reduces, but cannot remove, taxonomic discordance between sources. Road and settlement layers describe the present, not the networks along which historical collections were made (Monsarrat et al. 2019). Climate layers represent 1970–2000 averages. We did not estimate inventory completeness per cell (e.g. with richness estimators), because few cells contained enough records for such estimates to be reliable. Finally, marine records were separated but not analysed and deserve a dedicated assessment.

# Conclusions

GBIF-mediated data for Eritrea contain thousands of species, but most of this knowledge is old, gathered in a small, accessible and environmentally unrepresentative part of the country, and published entirely from abroad. Birds are the only group with substantial recent coverage. Mobilising existing collections, publishing new national data and surveying the arid lowlands are the steps most likely to turn this historical archive into a basis for current conservation.

# Data and code availability

Occurrence data are available from GBIF (GBIF.org 2026; https://doi.org/10.15468/dl.w85pdy). All scripts, the cleaning and decision logs, name-matching tables, checklist files and result tables are available at [repository URL and archived DOI — to be added before submission]. Checklist sources are listed in the Methods.

# Author contributions

[To be completed by the author(s).]

# Acknowledgements

[To be completed.] We thank the data publishers who make Eritrean records available through GBIF.

# Competing interests

The author(s) declare no competing interests.
