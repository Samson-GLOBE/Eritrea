"""
build_manuscript.py — assemble the manuscript from the text and the result tables.

Run from 06_MANUSCRIPT/:  python build_manuscript.py
Needs: Python 3, pandoc (for the .docx). Tables are read directly from
05_RESULTS/tables, so every number in a table comes from the analysis output.
It also checks that every in-text citation has a reference and vice versa.

Manuscript numbering -> result files
  Table 1  table1_historical_only_by_group.csv
  Table 2  table3_environmental_coverage.csv (+ table3b_ks_tests.csv)
  Table 3  table2_checklist_completeness.csv
  Table S1 table_S1_cleaning_log.csv
  Table S2 tableS3_sensitivity.csv
  Table S3 table_S2_realm_split.csv
  Table S4 02_DATA/external_data/checklists/taxon_crosswalk.csv + taxon_crosswalk_manual.csv
  Table S5 table5_provenance_top15_datasets.csv
"""
import csv, json, re, subprocess, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
TAB = ROOT / "05_RESULTS" / "tables"
FIG = ROOT / "05_RESULTS" / "figures"
OUT = ROOT / "06_MANUSCRIPT"


def read(name, base=TAB):
    with open(base / name, encoding="utf8") as f:
        return list(csv.DictReader(f))


def md_table(header, rows, align=None):
    align = align or ["l"] + ["r"] * (len(header) - 1)
    sep = ["---:" if a == "r" else ":---" for a in align]
    lines = ["| " + " | ".join(header) + " |", "| " + " | ".join(sep) + " |"]
    lines += ["| " + " | ".join(str(c) for c in r) + " |" for r in rows]
    return "\n".join(lines)


def fmt(x, nd=None):
    if x in ("", None):
        return "–"
    try:
        v = float(x)
    except ValueError:
        return x
    if nd is None:
        return f"{int(v):,}" if v == int(v) else f"{v:,}"
    return f"{v:.{nd}f}"


# ---------------- Tables ----------------
t1 = read("table1_historical_only_by_group.csv")
table1 = md_table(
    ["Group", "Species with dated records", "Recorded ≤1990", "Not recorded since 1990", "%"],
    [[r["group"].replace("ALL GROUPS", "**All groups**"), fmt(r["species_with_dated_records"]),
      fmt(r["species_recorded_before_1991"]), fmt(r["historical_only"]), fmt(r["pct_historical_only"], 1)] for r in t1])

t2 = read("table3_environmental_coverage.csv")
ks = {r["variable"]: r for r in read("table3b_ks_tests.csv")}
rows2 = []
for r in t2:
    rows2.append([r["variable"], r["band"], fmt(r["pct_area"], 1), fmt(r["pct_sampled_cells"], 1),
                  fmt(r["pct_records"], 1), fmt(r["sampling_ratio"], 2)])
table2 = md_table(["Variable", "Band", "% of area", "% of sampled cells", "% of records", "Sampling ratio"],
                  rows2, ["l", "l", "r", "r", "r", "r"])
ks_note = "; ".join(f"{k}: median {v['median_sampled']} in sampled cells vs {v['median_all']} overall, D = {v['KS_D']}"
                    for k, v in ks.items())

t3 = read("table2_checklist_completeness.csv")
order = ["Birds", "Vascular plants", "Amphibians", "Reptiles", "Mammals"]
src = {"Birds": "Avibase (Clements 2026)", "Vascular plants": "WCVP, area ERI", "Amphibians": "AmphibiaWeb",
       "Reptiles": "Reptile Database", "Mammals": "MDD v2.5"}
rows3 = []
for g in order:
    c = [r for r in t3 if r["group"] == g and r["checklist_status"] == "certain"][0]
    extra = [r for r in t3 if r["group"] == g and r["checklist_status"].startswith("GBIF species")][0]
    rows3.append([g, src[g], fmt(c["checklist_species"]), f"{fmt(c['known_in_gbif'])} ({fmt(c['pct_known'],1)})",
                  f"{fmt(c['georeferenced'])} ({fmt(c['pct_georeferenced'],1)})",
                  f"{fmt(c['recorded_since_1991'])} ({fmt(c['pct_since_1991'],1)})", fmt(extra["known_in_gbif"])])
table3 = md_table(["Group", "Checklist", "Native species", "In GBIF, n (%)", "Georeferenced, n (%)",
                   "Recorded since 1991, n (%)", "GBIF species not on checklist"], rows3,
                  ["l", "l", "r", "r", "r", "r", "r"])

s1 = read("table_S1_cleaning_log.csv")
tableS1 = md_table(["Step", "Rule", "Removed", "Remaining", "Data set"],
                   [[r["step"], r["description"], fmt(r["removed"]), fmt(r["remaining"]),
                     r["dataset"].replace("_", " ")] for r in s1], ["r", "l", "r", "r", "l"])

s2 = read("tableS3_sensitivity.csv")
envrows = [[r["scenario"], fmt(r["records"]), fmt(r["sampled_cells"]), fmt(r["pct_sampled_cells_below_1000m"], 1),
            fmt(r["KS_D_elevation"], 3), fmt(r["KS_D_rainfall"], 3), fmt(r["KS_D_temperature"], 3)]
           for r in s2 if r["scenario"].startswith(("S1", "S2", "S3"))]
tableS2a = md_table(["Scenario", "Records", "Sampled 1-km cells", "% sampled cells <1,000 m", "D elevation",
                     "D rainfall", "D temperature"], envrows, ["l"] + ["r"] * 6)
gridrows = [[r["scenario"], fmt(r["cells"]), fmt(r["pct_cells_empty"], 1), fmt(r["pct_records_top5pct_cells"], 1)]
            for r in s2 if r["scenario"].startswith("S4")]
tableS2b = md_table(["Scenario", "Cells", "% empty", "% of records in top 5% of cells"], gridrows)
histrows = [[r["scenario"], fmt(r["species_old"]), fmt(r["historical_only"]), fmt(r["pct_historical_only"], 1)]
            for r in s2 if r["scenario"].startswith(("S5", "S6"))]
tableS2c = md_table(["Scenario", "Species recorded up to cut-off", "Historical-only", "%"], histrows)

s3 = read("table_S2_realm_split.csv")
tableS3 = md_table(["Data set", "Realm", "Records", "Species"],
                   [[r["set"].replace("_", " "), r["realm"].replace("_", "/"), fmt(r["records"]), fmt(r["species"])]
                    for r in s3], ["l", "l", "r", "r"])

cw = read("taxon_crosswalk.csv", ROOT / "02_DATA" / "external_data" / "checklists")
man = {r["gbif_species"]: r for r in read("taxon_crosswalk_manual.csv", ROOT / "02_DATA" / "external_data" / "checklists")}
meth = {"plants_wcvp_synonym": "WCVP synonymy", "mammals_mdd_nominal": "MDD former name (same family)",
        "mammals_mdd_oldname": "MDD MSW3/CMW name", "spelling_variant": "Spelling variant", "manual": "Manual"}
rows4 = []
for r in sorted(cw, key=lambda x: (x["group"], x["method"], x["gbif_species"])):
    srcs = man.get(r["gbif_species"], {}).get("source", "")
    rows4.append([r["group"], f"*{r['gbif_species']}*", f"*{r['checklist_name']}*", meth.get(r["method"], r["method"]), srcs])
for g, r in man.items():
    if r["checklist_name"] == "REJECT":
        rows4.append([r["group"], f"*{g}*", "(link rejected)", "Manual rejection", r["reason"]])
tableS4 = md_table(["Group", "GBIF name", "Checklist name", "Method", "Source / note"], rows4, ["l"] * 5)

s5 = read("table5_provenance_top15_datasets.csv")
tableS5 = md_table(["Dataset", "Publisher", "Country", "Records", "% of records"],
                   [[r["datasetTitle"], r["publisher"], r["publisher_country"], fmt(r["records"]), fmt(r["pct_records"], 1)]
                    for r in s5], ["l", "l", "l", "r", "r"])


# Journal name abbreviations (BIOSIS/ISO 4 style, as required by the journal)
JOURNAL_ABBR = {
    "Methods in Ecology and Evolution": "Methods Ecol. Evol.",
    "Annual Review of Ecology, Evolution, and Systematics": "Annu. Rev. Ecol. Evol. Syst.",
    "Rendiconti Lincei. Scienze Fisiche e Naturali": "Rend. Lincei Sci. Fis. Nat.",
    "Biogeographia – The Journal of Integrative Biogeography": "Biogeographia",
    "Botanical Journal of the Linnean Society": "Bot. J. Linn. Soc.",
    "International Journal of Climatology": "Int. J. Climatol.",
    "Global Ecology and Biogeography": "Glob. Ecol. Biogeogr.",
    "Biodiversity and Conservation": "Biodivers. Conserv.",
    "Biodiversity Informatics": "Biodivers. Inform.",
    "Ecological Informatics": "Ecol. Inform.",
    "Ecological Applications": "Ecol. Appl.",
    "Ecological Indicators": "Ecol. Indic.",
    "Ecology and Evolution": "Ecol. Evol.",
    "Biological Conservation": "Biol. Conserv.",
    "Biological Reviews": "Biol. Rev.",
    "African Invertebrates": "Afr. Invertebr.",
    "Journal of Mammalogy": "J. Mammal.",
    "Journal of Biogeography": "J. Biogeogr.",
    "Systematic Biology": "Syst. Biol.",
    "Nature Communications": "Nat. Commun.",
    "Scientific Reports": "Sci. Rep.",
    "Scientific Data": "Sci. Data",
    "Tropical Zoology": "Trop. Zool.",
    "PLoS Biology": "PLoS Biol.",
    "PLOS Biology": "PLoS Biol.",
    "PLOS ONE": "PLoS ONE",
    "The Condor": "Condor",
}
def abbreviate(line):
    for full in sorted(JOURNAL_ABBR, key=len, reverse=True):
        if f". {full} " in line:
            return line.replace(f". {full} ", f". {JOURNAL_ABBR[full]} ", 1)
    return line

# ---------------- References ----------------
refs = json.load(open(OUT / "references_verified.json", encoding="utf8"))
manual_refs = {
    "AmphibiaWeb2026": "AmphibiaWeb. 2026. AmphibiaWeb. University of California, Berkeley, CA, USA. https://amphibiaweb.org (query: Eritrea; accessed 19 December 2026).",
    "Ash2009": "Ash, J., and J. Atkins. 2009. Birds of Ethiopia and Eritrea: an atlas of distribution. Christopher Helm, London.",
    "Chamberlain2026": "Chamberlain, S., V. Barve, D. Mcglinn, D. Oldoni, P. Desmet, L. Geffert, and K. Ram. 2026. rgbif: Interface to the Global Biodiversity Information Facility API. R package version 3.9.0. https://CRAN.R-project.org/package=rgbif",
    "GBIF2026": "GBIF.org. 2026. GBIF Occurrence Download (19 December 2026). https://doi.org/10.15468/dl.w85pdy",
    "Hijmans2026": "Hijmans, R. J. 2026. geodata: Access Geographic Data. R package version 0.6-9. https://CRAN.R-project.org/package=geodata",
    "MDD2026": "Mammal Diversity Database. 2026. Mammal Diversity Database, version 2.5. Zenodo. https://doi.org/10.5281/zenodo.21654811",
    "MoLWE2025": "Ministry of Land, Water and Environment. 2025. Eritrea's updated National Biodiversity Strategy and Action Plan (2026–2030). Asmara, Eritrea.",
    "RCore2026": "R Core Team. 2026. R: a language and environment for statistical computing. R Foundation for Statistical Computing, Vienna, Austria. https://www.R-project.org",
    "Eritrea2000": "State of Eritrea. 2000. National Biodiversity Strategy and Action Plan for Eritrea. Department of Environment, Ministry of Land, Water and Environment, Asmara. https://www.cbd.int/doc/world/er/er-nbsap-01-en.pdf",
    "Uetz2026": "Uetz, P., and J. Hallermann (editors). 2026. The Reptile Database. http://www.reptile-database.org (advanced search, distribution: Eritrea; accessed 19 December 2026).",
    "WoRMS2026": "WoRMS Editorial Board. 2026. World Register of Marine Species. VLIZ. https://www.marinespecies.org (accessed 19 December 2026). https://doi.org/10.14284/170",
}
# in-text form -> key
cite_map = {
    "Amano et al. 2016": "Amano2016", "AmphibiaWeb 2026": "AmphibiaWeb2026", "Asase and Peterson 2016": "Asase2016",
    "Ash and Atkins 2009": "Ash2009", "Beck et al. 2014": "Beck2014", "Blades et al. 2025": "Blades2025",
    "Boakes et al. 2010": "Boakes2010", "Bowler et al. 2022": "Bowler2022", "Bowler et al. 2025": "Bowler2024",
    "Brhane et al. 2026": "Brhane2026", "Burgin et al. 2018": "Burgin2018", "Chamberlain et al. 2026": "Chamberlain2026",
    "Demissew et al. 2021": "Demissew2021", "Farooq et al. 2021": "Farooq2020", "Fick and Hijmans 2017": "Fick2017",
    "Freeman and Peterson 2019": "Freeman2019", "Ganglo 2026": "Ganglo2026", "Ganglo and Kakpo 2016": "Ganglo2016",
    "García-Roselló et al. 2023": "GarciaRosello2023", "GBIF.org 2026": "GBIF2026", "Gippoliti 2020": "Gippoliti2020",
    "Govaerts et al. 2021": "Govaerts2021", "Hijmans 2026": "Hijmans2026", "Hortal et al. 2015": "Hortal2015",
    "Hughes et al. 2021": "Hughes2021", "Kadmon et al. 2004": "Kadmon2004", "Küper et al. 2006": "Kuper2006",
    "La Sorte and Somveille 2020": "LaSorte2020", "Largen 1997": "Largen1997", "Lepage et al. 2014": "Lepage2014",
    "Lessa et al. 2024": "Lessa2024", "Mammal Diversity Database 2026": "MDD2026", "Meyer et al. 2015": "Meyer2015",
    "Ministry of Land, Water and Environment 2025": "MoLWE2025", "Monsarrat et al. 2019": "Monsarrat2019",
    "Moreno et al. 2023": "Moreno2022", "Neves et al. 2019": "Neves2019", "Oliver et al. 2021": "Oliver2021",
    "R Core Team 2026": "RCore2026", "Reddy and Dávalos 2003": "Reddy2003", "Runfola et al. 2020": "Runfola2020",
    "Smith 1957": "Smith1957", "State of Eritrea 2000": "Eritrea2000", "Stropp et al. 2016": "Stropp2016",
    "Sullivan et al. 2009": "Sullivan2009", "Troudet et al. 2017": "Troudet2017", "Uetz et al. 2026": "Uetz2026",
    "WoRMS Editorial Board 2026": "WoRMS2026", "Yalden et al. 1996": "Yalden1996", "Zizka et al. 2019": "Zizka2019",
    "Zizka et al. 2021": "Zizka2021",
}
body = (OUT / "manuscript_body.md").read_text(encoding="utf8")
body = body.replace("Uetz et al. 2026", "Uetz and Hallermann 2026")
cite_map["Uetz and Hallermann 2026"] = cite_map.pop("Uetz et al. 2026")

# citation check: every "Name(s) YEAR" inside parentheses must be mapped
cands = set()
for par in re.findall(r"\(([^()]*\d{4}[^()]*)\)", body):
    for piece in re.split(r";", par):
        piece = re.sub(r"^(e\.g\.|see)\s+", "", piece.strip())
        m = re.match(r"(.+?\d{4}[a-z]?)\b", piece)
        if m and re.search(r"[A-Z]", m.group(1)):
            cands.add(m.group(1).strip())
for m in re.finditer(r"([A-Z][^\s(;,]+(?: et al\.| and [A-Z][^\s(;,]+)?) \((\d{4})\)", body):
    cands.add(f"{m.group(1)} {m.group(2)}")
unknown = sorted(c for c in cands if c not in cite_map and not re.match(r"^(Table|Fig|n =|ratio|D =)", c))
used = {k for t, k in cite_map.items() if t in body}
unused = sorted(set(cite_map) - {t for t in cite_map if t in body})
print("Citations not mapped (check):", unknown)
print("Mapped but not cited:", unused)

def fix_title(line):
    line = re.sub(r"\s+:", ":", line)
    m = re.match(r"^(.*?\d{4}\. )(.+?)(\. [A-Z].*)$", line)
    if m and m.group(2).isupper():
        t = m.group(2).capitalize().replace("eritrea", "Eritrea")
        line = m.group(1) + t + m.group(3)
    line = re.sub(r"^(.*?) (\d{4})\. ", lambda mm: mm.group(1).rstrip(".") + ". " + mm.group(2) + ". ", line, count=1)
    return line

ref_lines = []
for k in used:
    if k in refs:
        ref_lines.append(abbreviate(fix_title(refs[k])))
    elif k in manual_refs:
        ref_lines.append(manual_refs[k])
    else:
        print("MISSING REFERENCE FOR", k)
ref_lines = sorted(set(ref_lines), key=lambda x: x.lower())
literature = "\n\n".join(ref_lines)

# ---------------- Figure legends ----------------
legends = """**Figure 1.** Number of GBIF records per decade for eight taxonomic groups in Eritrea (species-core set; records without a year, n = 6,599, are not shown). Note the different y-axis scales. The dashed line marks 1990, the cut-off used for historical-only species.

**Figure 2.** Spatial distribution of cleaned land records in 0.5° grid cells: (a) number of records and (b) number of species per cell (log colour scale). Grey cells contain no records.

**Figure 3.** Share of Eritrea's area (blue) and share of sampled c. 1-km cells (orange) by (a) elevation, (b) annual rainfall and (c) mean annual temperature. Numbers above bars are sampling ratios (share of sampled cells / share of area); values below 1 indicate under-sampling.

**Figure 4.** Accessibility bias estimated with sampbias. (a) Posterior mean weights (points) and 95% credible intervals for distance to roads, cities, airports and waterbodies. (b) Predicted relative sampling rate as a function of distance from each feature."""

doc = body.split("# Data and code availability")[0]
tail = "# Data and code availability" + body.split("# Data and code availability")[1]
full = f"""{doc}{tail}

# Literature Cited

{literature}

# Tables

**Table 1.** Species known from GBIF records up to 1990 and the number and percentage with no record from 1991 onwards ("historical-only"), by taxonomic group (species-core set).

{table1}

**Table 2.** Environmental coverage of land records. Share of Eritrea's area, of sampled c. 1-km cells and of records in each band, and the sampling ratio (share of sampled cells / share of area). {ks_note}.

{table2}

**Table 3.** Coverage of national checklists by GBIF records. Native (confirmed) species only; vagrant, introduced and uncertain species are reported in the supplementary data. Percentages are of checklist species.

{table3}

# Figure legends

{legends}

# Supplementary material

**Table S1.** Cleaning log: records removed at each step (first failing rule per record).

{tableS1}

**Table S2.** Sensitivity analyses. (a) Environmental coverage under alternative cleaning choices and record types.

{tableS2a}

(b) Concentration of land records with 0.5° and 1° grid cells.

{tableS2b}

(c) Historical-only species with alternative cut-off years, and among well-recorded species only (S6; at least five dated records up to 1990).

{tableS2c}

**Table S3.** Separation of marine and terrestrial/freshwater taxa using WoRMS habitat flags.

{tableS3}

**Table S4.** Name links between GBIF and checklist names applied in the completeness analysis, and rejected links.

{tableS4}

**Table S5.** The 15 datasets contributing most species-core records, with publisher and publisher country.

{tableS5}
"""
(OUT / "manuscript_draft.md").write_text(full, encoding="utf8")
abstract = body.split("# Abstract")[1].split("# Introduction")[0].strip()
(OUT / "abstract.md").write_text("# Abstract\n\n" + abstract + "\n", encoding="utf8")
words = len(re.findall(r"\w+", doc.split("# Abstract")[1]))
print("Words (abstract to end of conclusions):", words, " references:", len(ref_lines))

# ---------------- DOCX (figures on separate pages at the end) ----------------
PB = "\n\n```{=openxml}\n<w:p><w:r><w:br w:type=\"page\"/></w:r></w:p>\n```\n\n"
figs = "".join(f"{PB}![]({FIG / f}){{width=16cm}}\n\n**Figure {i}**" for i, f in enumerate(
    ["fig1_records_per_decade.png", "fig2_grid_records_species.png", "fig3_environmental_coverage.png",
     "fig4_accessibility_bias.png"], start=1))
docx_full = full
for marker in ["**Table 1.**", "**Table 2.**", "**Table 3.**", "# Figure legends", "# Supplementary material",
               "**Table S2.**", "**Table S3.**", "**Table S4.**", "**Table S5.**"]:
    docx_full = docx_full.replace(marker, PB + marker, 1)
(OUT / "_docx_source.md").write_text(docx_full + PB + "# Figures" + figs, encoding="utf8")
subprocess.run(["pandoc", str(OUT / "_docx_source.md"), "-o", str(OUT / "manuscript_draft.docx")], check=True)
(OUT / "_docx_source.md").unlink()

# ---------------- Journal layout in the .docx ----------------
from docx import Document
from docx.shared import Pt
from docx.enum.text import WD_ALIGN_PARAGRAPH
d = Document(str(OUT / "manuscript_draft.docx"))
for st in d.styles:
    try:
        if st.font is not None and st.name in ("Normal", "Body Text", "First Paragraph", "Compact", "Bibliography",
                                               "Abstract", "Block Text", "Table"):
            st.font.size = Pt(12)
            st.paragraph_format.line_spacing = 1.0
            st.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.LEFT
    except AttributeError:
        pass
in_legends = False
for para in d.paragraphs:
    if para.style.name.startswith("Heading"):
        in_legends = para.text.strip().lower() == "figure legends"
    elif in_legends:
        para.paragraph_format.line_spacing = 2.0          # figure legends double spaced
    para.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.LEFT   # no justification
for t in d.tables:                                        # tables double spaced
    for row in t.rows:
        for cell in row.cells:
            for para in cell.paragraphs:
                para.paragraph_format.line_spacing = 2.0
d.save(str(OUT / "manuscript_draft.docx"))
print("Applied journal layout: 12 pt, single spacing, left aligned; tables and legends double spaced")
print("Wrote manuscript_draft.md, abstract.md, manuscript_draft.docx")
