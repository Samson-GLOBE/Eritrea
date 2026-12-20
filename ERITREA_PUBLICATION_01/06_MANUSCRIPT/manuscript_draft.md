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

We compiled independent national checklists for five groups: mammals from the Mammal Diversity Database version 2.5 (Burgin et al. 2018; Mammal Diversity Database 2026), keeping species whose country distribution included Eritrea and treating "Eritrea?" as uncertain; reptiles from a Reptile Database search for distribution "Eritrea" (Uetz and Hallermann 2026; 94 species); amphibians from an AmphibiaWeb country query (AmphibiaWeb 2026; 17 species); birds from the Avibase checklist for Eritrea using the Clements 2026 taxonomy (Lepage et al. 2014; 588 species, of which we treated 86 rare or accidental species as vagrants and 3 as introduced); and vascular plants from the World Checklist of Vascular Plants (Govaerts et al. 2021), taking accepted species recorded in the TDWG level-3 area "ERI" and separating native, introduced and doubtful records. All checklists were accessed on 19 December 2026.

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


# Literature Cited

Amano, T., J. D. L. Lamming, and W. J. Sutherland. 2016. Spatial Gaps in Global Biodiversity Information and the Role of Citizen Science. BioScience 66:393–400. https://doi.org/10.1093/biosci/biw022

AmphibiaWeb. 2026. AmphibiaWeb. University of California, Berkeley, CA, USA. https://amphibiaweb.org (query: Eritrea; accessed 19 December 2026).

Asase, A., and A. T. Peterson. 2016. Completeness of Digital Accessible Knowledge of the Plants of Ghana. Biodiversity Informatics 11. https://doi.org/10.17161/bi.v11i0.5860

Ash, J., and J. Atkins. 2009. Birds of Ethiopia and Eritrea: an atlas of distribution. Christopher Helm, London.

Beck, J., M. Böller, A. Erhardt, and W. Schwanghart. 2014. Spatial bias in the GBIF database and its effect on modeling species' geographic distributions. Ecological Informatics 19:10–15. https://doi.org/10.1016/j.ecoinf.2013.11.002

Blades, B., C. Ronquillo, and J. Hortal. 2025. Mobilisation of Data From Natural History Collections Can Increase the Quality and Coverage of Biodiversity Information. Ecology and Evolution 15:e71139. https://doi.org/10.1002/ece3.71139

Boakes, E. H., P. J. K. McGowan, R. A. Fuller, D. Chang-qing, N. E. Clark, K. O'Connor, and G. M. Mace. 2010. Distorted Views of Biodiversity: Spatial and Temporal Bias in Species Occurrence Data. PLoS Biology 8:e1000385. https://doi.org/10.1371/journal.pbio.1000385

Bowler, D. E., C. T. Callaghan, N. Bhandari, K. Henle, M. Benjamin Barth, C. Koppitz, R. Klenke, M. Winter, F. Jansen, H. Bruelheide, et al. 2022. Temporal trends in the spatial bias of species occurrence records. Ecography 2022:e06219. https://doi.org/10.1111/ecog.06219

Bowler, D. E., R. J. Boyd, C. T. Callaghan, R. A. Robinson, N. J. B. Isaac, and M. J. O. Pocock. 2025. Treating gaps and biases in biodiversity data as a missing data problem. Biological Reviews 100:50–67. https://doi.org/10.1111/brv.13127

Brhane, D., Á. Kukorellyné Szénási, and P. Kóbor. 2026. Heteroptera (Insecta, Hemiptera) fauna of Eritrea. African Invertebrates 67:189–232. https://doi.org/10.3897/afrinvertebr.67.192912

Burgin, C. J., J. P. Colella, P. L. Kahn, and N. S. Upham. 2018. How many species of mammals are there? Journal of Mammalogy 99:1–14. https://doi.org/10.1093/jmammal/gyx147

Chamberlain, S., V. Barve, D. Mcglinn, D. Oldoni, P. Desmet, L. Geffert, and K. Ram. 2026. rgbif: Interface to the Global Biodiversity Information Facility API. R package version 3.9.0. https://CRAN.R-project.org/package=rgbif

Demissew, S., I. Friis, and O. Weber. 2021. Diversity and endemism of the flora of Ethiopia and Eritrea: state of knowledge and future perspectives. Rendiconti Lincei. Scienze Fisiche e Naturali 32:675–697. https://doi.org/10.1007/s12210-021-01027-8

Farooq, H., J. A. R. Azevedo, A. Soares, A. Antonelli, and S. Faurby. 2021. Mapping Africa’s Biodiversity: More of the Same Is Just Not Good Enough. Systematic Biology 70:623–633. https://doi.org/10.1093/sysbio/syaa090

Fick, S. E., and R. J. Hijmans. 2017. WorldClim 2: new 1‐km spatial resolution climate surfaces for global land areas. International Journal of Climatology 37:4302–4315. https://doi.org/10.1002/joc.5086

Freeman, B., and A. T. Peterson. 2019. Completeness of digital accessible knowledge of the birds of western Africa: Priorities for survey. The Condor 121:duz035. https://doi.org/10.1093/condor/duz035

Ganglo, J. C. 2026. Completeness of Digitally Accessible Knowledge of Plants Across Africa and Priorities for Future Data Discovery. Sustainability 18:11054. https://doi.org/10.3390/su182111054

Ganglo, J. C., and S. B. Kakpo. 2016. Completeness of Digital Accessible Knowledge of Plants of Benin and Priorities for Future Inventory and Data Discovery. Biodiversity Informatics 11. https://doi.org/10.17161/bi.v11i0.5053

García-Roselló, E., J. González-Dacosta, and J. M. Lobo. 2023. The biased distribution of existing information on biodiversity hinders its use in conservation, and we need an integrative approach to act urgently. Biological Conservation 283:110118. https://doi.org/10.1016/j.biocon.2023.110118

GBIF.org. 2026. GBIF Occurrence Download (19 December 2026). https://doi.org/10.15468/dl.w85pdy

Gippoliti, S. 2020. Records of Ethiopian and Eritrean mammals in Italian literature and museums, with some taxonomic notes. Biogeographia – The Journal of Integrative Biogeography 35. https://doi.org/10.21426/b635045738

Govaerts, R., E. Nic Lughadha, N. Black, R. Turner, and A. Paton. 2021. The World Checklist of Vascular Plants, a continuously updated resource for exploring global plant diversity. Scientific Data 8:215. https://doi.org/10.1038/s41597-021-00997-6

Hijmans, R. J. 2026. geodata: Access Geographic Data. R package version 0.6-9. https://CRAN.R-project.org/package=geodata

Hortal, J., F. de Bello, J. A. F. Diniz-Filho, T. M. Lewinsohn, J. M. Lobo, and R. J. Ladle. 2015. Seven Shortfalls that Beset Large-Scale Knowledge of Biodiversity. Annual Review of Ecology, Evolution, and Systematics 46:523–549. https://doi.org/10.1146/annurev-ecolsys-112414-054400

Hughes, A. C., M. C. Orr, K. Ma, M. J. Costello, J. Waller, P. Provoost, Q. Yang, C. Zhu, and H. Qiao. 2021. Sampling biases shape our view of the natural world. Ecography 44:1259–1269. https://doi.org/10.1111/ecog.05926

Kadmon, R., O. Farber, and A. Danin. 2004. Effect of roadside bias on the accuracy of predictive maps produced by bioclimatic models. Ecological Applications 14:401–413. https://doi.org/10.1890/02-5364

Küper, W., J. H. Sommer, J. C. Lovett, and W. Barthlott. 2006. Deficiency in African plant distribution data – missing pieces of the puzzle. Botanical Journal of the Linnean Society 150:355–368. https://doi.org/10.1111/j.1095-8339.2006.00494.x

La Sorte, F. A., and M. Somveille. 2020. Survey completeness of a global citizen‐science database of bird occurrence. Ecography 43:34–43. https://doi.org/10.1111/ecog.04632

Largen, M. J. 1997. An annotated checklist of the amphibians and reptiles of Eritrea, with keys for their identification. Tropical Zoology 10:63–115. https://doi.org/10.1080/03946975.1997.10539328

Lepage, D., G. Vaidya, and R. Guralnick. 2014. Avibase – a database system for managing and organizing taxonomic concepts. ZooKeys 420:117–135. https://doi.org/10.3897/zookeys.420.7089

Lessa, T., F. Alves-Martins, J. Martinez-Arribas, R. A. Correia, J. Mendelsohn, E. Chimbioputo Fabiano, S. T. Angombe, A. C. Malhado, and R. J. Ladle. 2024. Quantifying spatial ignorance in the effort to collect terrestrial fauna in Namibia, Africa. Ecological Indicators 158:111490. https://doi.org/10.1016/j.ecolind.2023.111490

Mammal Diversity Database. 2026. Mammal Diversity Database, version 2.5. Zenodo. https://doi.org/10.5281/zenodo.21654811

Meyer, C., H. Kreft, R. Guralnick, and W. Jetz. 2015. Global priorities for an effective information basis of biodiversity distributions. Nature Communications 6:8221. https://doi.org/10.1038/ncomms9221

Ministry of Land, Water and Environment. 2025. Eritrea's updated National Biodiversity Strategy and Action Plan (2026–2030). Asmara, Eritrea.

Monsarrat, S., A. F. Boshoff, and G. I. H. Kerley. 2019. Accessibility maps as a tool to predict sampling bias in historical biodiversity occurrence records. Ecography 42:125–136. https://doi.org/10.1111/ecog.03944

Moreno, I., J. M. W. Gippet, L. Fumagalli, and P. J. Stephenson. 2023. Factors affecting the availability of data on East African wildlife: the monitoring needs of conservationists are not being met. Biodiversity and Conservation 32:249–273. https://doi.org/10.1007/s10531-022-02497-4

Neves, I. Q., M. d. L. Mathias, and C. Bastos-Silveira. 2019. Mapping Knowledge Gaps of Mozambique’s Terrestrial Mammals. Scientific Reports 9:18184. https://doi.org/10.1038/s41598-019-54590-4

Oliver, R. Y., C. Meyer, A. Ranipeta, K. Winner, and W. Jetz. 2021. Global and national trends, gaps, and opportunities in documenting and monitoring species distributions. PLOS Biology 19:e3001336. https://doi.org/10.1371/journal.pbio.3001336

R Core Team. 2026. R: a language and environment for statistical computing. R Foundation for Statistical Computing, Vienna, Austria. https://www.R-project.org

Reddy, S., and L. M. Dávalos. 2003. Geographical sampling bias and its implications for conservation priorities in Africa. Journal of Biogeography 30:1719–1727. https://doi.org/10.1046/j.1365-2699.2003.00946.x

Runfola, D., A. Anderson, H. Baier, M. Crittenden, E. Dowker, S. Fuhrig, S. Goodman, G. Grimsley, R. Layko, G. Melville, et al. 2020. geoBoundaries: A global database of political administrative boundaries. PLOS ONE 15:e0231866. https://doi.org/10.1371/journal.pone.0231866

Smith, K. D. 1957. An annotated check list of the birds of Eritrea. Ibis 99:307–337. https://doi.org/10.1111/j.1474-919x.1957.tb01952.x

State of Eritrea. 2000. National Biodiversity Strategy and Action Plan for Eritrea. Department of Environment, Ministry of Land, Water and Environment, Asmara. https://www.cbd.int/doc/world/er/er-nbsap-01-en.pdf

Stropp, J., R. J. Ladle, A. C. M. Malhado, J. Hortal, J. Gaffuri, W. H. Temperley, J. Olav Skøien, and P. Mayaux. 2016. Mapping ignorance: 300 years of collecting flowering plants in Africa. Global Ecology and Biogeography 25:1085–1096. https://doi.org/10.1111/geb.12468

Sullivan, B. L., C. L. Wood, M. J. Iliff, R. E. Bonney, D. Fink, and S. Kelling. 2009. eBird: A citizen-based bird observation network in the biological sciences. Biological Conservation 142:2282–2292. https://doi.org/10.1016/j.biocon.2009.05.006

Troudet, J., P. Grandcolas, A. Blin, R. Vignes-Lebbe, and F. Legendre. 2017. Taxonomic bias in biodiversity data and societal preferences. Scientific Reports 7:9132. https://doi.org/10.1038/s41598-017-09084-6

Uetz, P., and J. Hallermann (editors). 2026. The Reptile Database. http://www.reptile-database.org (advanced search, distribution: Eritrea; accessed 19 December 2026).

WoRMS Editorial Board. 2026. World Register of Marine Species. VLIZ. https://www.marinespecies.org (accessed 19 December 2026). https://doi.org/10.14284/170

Yalden, D. W., M. J. Largen, D. Kock, and J. C. Hillman. 1996. Catalogue of the mammals of Ethiopia and Eritrea. 7. Revised checklist, zoogeography and conservation. Tropical Zoology 9:73–164. https://doi.org/10.1080/03946975.1996.10539304

Zizka, A., A. Antonelli, and D. Silvestro. 2021. sampbias, a method for quantifying geographic sampling biases in species distribution data. Ecography 44:25–32. https://doi.org/10.1111/ecog.05102

Zizka, A., D. Silvestro, T. Andermann, J. Azevedo, C. Duarte Ritter, D. Edler, H. Farooq, A. Herdean, M. Ariza, R. Scharn, et al. 2019. CoordinateCleaner: Standardized cleaning of occurrence records from biological collection databases. Methods in Ecology and Evolution 10:744–751. https://doi.org/10.1111/2041-210X.13152

# Tables

**Table 1.** Species known from GBIF records up to 1990 and the number and percentage with no record from 1991 onwards ("historical-only"), by taxonomic group (species-core set).

| Group | Species with dated records | Recorded ≤1990 | Not recorded since 1990 | % |
| :--- | ---: | ---: | ---: | ---: |
| Birds | 495 | 315 | 54 | 17.1 |
| Vascular plants | 2,145 | 2,109 | 1,976 | 93.7 |
| Insects | 303 | 279 | 262 | 93.9 |
| Molluscs | 251 | 236 | 203 | 86.0 |
| Fishes | 566 | 533 | 429 | 80.5 |
| Mammals | 72 | 56 | 49 | 87.5 |
| Reptiles | 45 | 21 | 10 | 47.6 |
| Amphibians | 14 | 11 | 4 | 36.4 |
| Other arthropods | 122 | 117 | 116 | 99.1 |
| Other animals | 93 | 92 | 91 | 98.9 |
| Algae & bryophytes | 123 | 70 | 59 | 84.3 |
| Fungi | 153 | 123 | 118 | 95.9 |
| **All groups** | 4,382 | 3,962 | 3,371 | 85.1 |

**Table 2.** Environmental coverage of land records. Share of Eritrea's area, of sampled c. 1-km cells and of records in each band, and the sampling ratio (share of sampled cells / share of area). Elevation (m): median 1554 in sampled cells vs 662 overall, D = 0.384; Annual rainfall (mm): median 494 in sampled cells vs 323 overall, D = 0.376; Mean annual temperature (°C): median 21.4 in sampled cells vs 26.4 overall, D = 0.484.

| Variable | Band | % of area | % of sampled cells | % of records | Sampling ratio |
| :--- | :--- | ---: | ---: | ---: | ---: |
| Elevation (m) | <500 | 36.8 | 23.1 | 13.0 | 0.63 |
| Elevation (m) | 500-1000 | 35.3 | 15.7 | 7.8 | 0.44 |
| Elevation (m) | 1000-1500 | 13.9 | 9.4 | 11.8 | 0.68 |
| Elevation (m) | 1500-2000 | 9.8 | 20.6 | 13.9 | 2.10 |
| Elevation (m) | 2000-2500 | 4.0 | 28.8 | 52.5 | 7.20 |
| Elevation (m) | >2500 | 0.3 | 2.4 | 1.0 | 8.00 |
| Annual rainfall (mm) | <100 | 3.5 | 1.7 | 0.5 | 0.49 |
| Annual rainfall (mm) | 100-200 | 13.2 | 1.3 | 0.3 | 0.10 |
| Annual rainfall (mm) | 200-400 | 46.0 | 24.3 | 14.0 | 0.53 |
| Annual rainfall (mm) | 400-600 | 25.1 | 49.2 | 66.3 | 1.96 |
| Annual rainfall (mm) | >600 | 12.2 | 23.6 | 18.9 | 1.93 |
| Mean annual temperature (°C) | <18 | 1.4 | 12.8 | 38.5 | 9.14 |
| Mean annual temperature (°C) | 18-22 | 12.9 | 41.7 | 34.7 | 3.23 |
| Mean annual temperature (°C) | 22-26 | 30.0 | 29.7 | 18.9 | 0.99 |
| Mean annual temperature (°C) | 26-30 | 53.5 | 14.3 | 7.5 | 0.27 |
| Mean annual temperature (°C) | >30 | 2.2 | 1.5 | 0.5 | 0.68 |

**Table 3.** Coverage of national checklists by GBIF records. Native (confirmed) species only; vagrant, introduced and uncertain species are reported in the supplementary data. Percentages are of checklist species.

| Group | Checklist | Native species | In GBIF, n (%) | Georeferenced, n (%) | Recorded since 1991, n (%) | GBIF species not on checklist |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: |
| Birds | Avibase (Clements 2026) | 499 | 442 (88.6) | 412 (82.6) | 409 (82.0) | 31 |
| Vascular plants | WCVP, area ERI | 1,838 | 1,459 (79.4) | 762 (41.5) | 111 (6.0) | 720 |
| Amphibians | AmphibiaWeb | 17 | 10 (58.8) | 7 (41.2) | 7 (41.2) | 10 |
| Reptiles | Reptile Database | 94 | 50 (53.2) | 31 (33.0) | 28 (29.8) | 17 |
| Mammals | MDD v2.5 | 107 | 55 (51.4) | 24 (22.4) | 17 (15.9) | 25 |

# Figure legends

**Figure 1.** Number of GBIF records per decade for eight taxonomic groups in Eritrea (species-core set; records without a year, n = 6,599, are not shown). Note the different y-axis scales. The dashed line marks 1990, the cut-off used for historical-only species.

**Figure 2.** Spatial distribution of cleaned land records in 0.5° grid cells: (a) number of records and (b) number of species per cell (log colour scale). Grey cells contain no records.

**Figure 3.** Share of Eritrea's area (blue) and share of sampled c. 1-km cells (orange) by (a) elevation, (b) annual rainfall and (c) mean annual temperature. Numbers above bars are sampling ratios (share of sampled cells / share of area); values below 1 indicate under-sampling.

**Figure 4.** Accessibility bias estimated with sampbias. (a) Posterior mean weights (points) and 95% credible intervals for distance to roads, cities, airports and waterbodies. (b) Predicted relative sampling rate as a function of distance from each feature.

# Supplementary material

**Table S1.** Cleaning log: records removed at each step (first failing rule per record).

| Step | Rule | Removed | Remaining | Data set |
| ---: | :--- | ---: | ---: | :--- |
| 0 | All records in the GBIF download | – | 40,215 | all |
| 1 | Not Animalia, Plantae or Fungi (or kingdom missing) | 521 | 39,694 | species core |
| 2 | LIVING_SPECIMEN (gardens, seed banks) or FOSSIL_SPECIMEN | 2,666 | 37,028 | species core |
| 3 | Animal-tracking dataset (repeated positions of few individuals) | 1,148 | 35,880 | species core |
| 4 | Identified above species level or species name missing | 4,204 | 31,676 | species core |
| 5 | Coordinates missing | 16,744 | 14,932 | spatial terrestrial |
| 6 | CoordinateCleaner: invalid, zero or equal lat/lon | 63 | 14,869 | spatial terrestrial |
| 7 | Within buffer of capital/country centroid/institution/GBIF HQ | 861 | 14,008 | spatial terrestrial |
| 8 | coordinateUncertaintyInMeters > 10 km | 570 | 13,438 | spatial terrestrial |
| 9 | More than 2 km from Eritrean land (set aside |  not deleted) | 871 | 12567 |
| 10 | Same species, coordinates (4 dp) and date; specimen kept | 1,954 | 10,613 | spatial terrestrial |

**Table S2.** Sensitivity analyses. (a) Environmental coverage under alternative cleaning choices and record types.

| Scenario | Records | Sampled 1-km cells | % sampled cells <1,000 m | D elevation | D rainfall | D temperature |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| S1 uncertainty <= 5 km | 8,766 | 690 | 38.6 | 0.388 | 0.380 | 0.490 |
| S1 uncertainty <= 10 km (MAIN) | 8,907 | 713 | 38.8 | 0.384 | 0.376 | 0.484 |
| S1 uncertainty <= 25 km | 9,135 | 723 | 39.4 | 0.379 | 0.376 | 0.481 |
| S1 no uncertainty filter | 9,385 | 747 | 40.2 | 0.372 | 0.367 | 0.478 |
| S2 whole-degree coordinates removed | 8,900 | 710 | 38.7 | 0.387 | 0.379 | 0.486 |
| S3 preserved specimens only | 2,519 | 450 | 41.6 | 0.350 | 0.354 | 0.488 |
| S3 human observations only | 6,120 | 191 | 37.2 | 0.426 | 0.408 | 0.517 |

(b) Concentration of land records with 0.5° and 1° grid cells.

| Scenario | Cells | % empty | % of records in top 5% of cells |
| :--- | ---: | ---: | ---: |
| S4 grid 0.5 degree | 79 | 35.4 | 71.4 |
| S4 grid 1 degree | 26 | 26.9 | 71.1 |

(c) Historical-only species with alternative cut-off years, and among well-recorded species only (S6; at least five dated records up to 1990).

| Scenario | Species recorded up to cut-off | Historical-only | % |
| :--- | ---: | ---: | ---: |
| S5 cut-off year 1980 | 3,794 | 2,787 | 73.5 |
| S5 cut-off year 1990 | 3,962 | 3,371 | 85.1 |
| S5 cut-off year 2000 | 4,156 | 3,706 | 89.2 |
| S6 species with >= 5 records up to 1990 | 1,213 | 939 | 77.4 |

**Table S3.** Separation of marine and terrestrial/freshwater taxa using WoRMS habitat flags.

| Data set | Realm | Records | Species |
| :--- | :--- | ---: | ---: |
| species core | land/fresh | 26,116 | 4,093 |
| species core | marine | 5,365 | 1,476 |
| species core | marine/fresh | 195 | 35 |
| spatial land | land/fresh | 8,856 | 1,857 |
| spatial land | marine/fresh | 51 | 22 |
| spatial marine | marine | 2,296 | 1,017 |

**Table S4.** Name links between GBIF and checklist names applied in the completeness analysis, and rejected links.

| Group | GBIF name | Checklist name | Method | Source / note |
| :--- | :--- | :--- | :--- | :--- |
| Birds | *Emberiza flaviventris* | *Fringillaria flaviventris* | Manual | Clements Checklist 2026 (via Avibase) |
| Birds | *Emberiza tahapisi* | *Fringillaria tahapisi* | Manual | Clements Checklist 2026 (via Avibase) |
| Mammals | *Alcelaphus tora* | *Alcelaphus buselaphus* | MDD former name (same family) |  |
| Mammals | *Canis aureus* | *Canis lupaster* | Manual | Koepfli et al. 2015, Current Biology 25: 2158-2165 |
| Mammals | *Sousa chinensis* | *Sousa plumbea* | Manual | Jefferson & Rosenbaum 2014, Marine Mammal Science 30: 1494-1541 |
| Reptiles | *Acanthocercus annectens* | *Acanthocercus annectans* | Spelling variant |  |
| Vascular plants | *Asplenium pumilum* | *Asplenium adiantum-nigrum* | WCVP synonymy |  |
| Vascular plants | *Atriplex prostrata* | *Atriplex pumilio* | WCVP synonymy |  |
| Vascular plants | *Kohautia aspera* | *Kohautia attenuata* | WCVP synonymy |  |
| Vascular plants | *Phelipanche ramosa* | *Orobanche ramosa* | WCVP synonymy |  |
| Vascular plants | *Salicornia fruticosa* | *Halocnemum strobilaceum* | WCVP synonymy |  |
| Vascular plants | *Tetraena coccinea* | *Zygophyllum coccineum* | WCVP synonymy |  |
| Mammals | *Philantomba monticola* | (link rejected) | Manual rejection | Automatic link to Ourebia ourebi rejected: single 1833 record, blue duiker is a different species; synonym rule not verifiable |

**Table S5.** The 15 datasets contributing most species-core records, with publisher and publisher country.

| Dataset | Publisher | Country | Records | % of records |
| :--- | :--- | :--- | ---: | ---: |
| EOD – eBird Observation Dataset | Cornell Lab of Ornithology | US | 6,346 | 20.0 |
| NMNH Extant Specimen Records (USNM, US) | National Museum of Natural History, Smithsonian Institution | US | 3,067 | 9.7 |
| Royal Botanic Gardens, Kew - Herbarium Specimens | Royal Botanic Gardens, Kew | GB | 2,829 | 8.9 |
| Naturalis Biodiversity Center (NL) - Botany | Naturalis Biodiversity Center | NL | 1,781 | 5.6 |
| Erbario generale del Museo di Storia naturale di Firenze | General Herbarium of the Natural History Museum of Florence | Università degli Studi di Firenze, Sistema Museale di Ateneo | IT | 1,345 | 4.2 |
| Fish - The National Natural History Collections | The National Natural History Collections | IL | 1,201 | 3.8 |
| Natural History Museum (London) Collection Specimens | Natural History Museum | GB | 1,138 | 3.6 |
| Tropicos MO Specimen Data | Missouri Botanical Garden | US | 1,001 | 3.2 |
| A global database for the distributions of crop wild relatives | Centro Internacional de Agricultura Tropical - CIAT | CO | 966 | 3.0 |
| Meise Botanic Garden Herbarium (BR) | Meise Botanic Garden | BE | 866 | 2.7 |
| AMNH Bird Collection | American Museum of Natural History | US | 722 | 2.3 |
| Botany (UPS) | Museum of Evolution, Uppsala University | SE | 654 | 2.1 |
| CAS Herpetology (HERP) | California Academy of Sciences | US | 470 | 1.5 |
| The New York Botanical Garden Herbarium (NY) | The New York Botanical Garden | US | 426 | 1.3 |
| iNaturalist Research-grade Observations | iNaturalist.org | US | 282 | 0.9 |
