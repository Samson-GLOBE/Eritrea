"""verify_numbers.py — check that key numbers quoted in manuscript_draft.md match the result tables.
Run after build_manuscript.py:  python verify_numbers.py"""
import csv, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent
T = ROOT / "05_RESULTS" / "tables"
body = (ROOT / "06_MANUSCRIPT" / "manuscript_draft.md").read_text(encoding="utf8")
rows = lambda f: list(csv.DictReader(open(T / f, encoding="utf8")))
checks = []
need = lambda txt, why: checks.append((txt in body, txt, why))
cl = {r["rule"]: r for r in rows("table_S1_cleaning_log.csv")}
need(f"{int(cl['raw_download']['remaining']):,}", "raw records")
need(f"{int(cl['not_species_level']['remaining']):,} species-core records", "core records")
h = {r["group"]: r for r in rows("table1_historical_only_by_group.csv")}
need(f"{int(h['ALL GROUPS']['species_recorded_before_1991']):,} species", "species recorded up to 1990")
need(f"{int(h['ALL GROUPS']['historical_only']):,} ({h['ALL GROUPS']['pct_historical_only']}%)", "historical-only")
for g in ["Vascular plants", "Insects", "Birds", "Mammals", "Reptiles", "Amphibians", "Fishes"]:
    need(f"{float(h[g]['pct_historical_only']):.1f}%", f"historical-only {g}")
e = {(r["variable"][:4], r["band"]): r for r in rows("table3_environmental_coverage.csv")}
need(f"{e[('Elev','2000-2500')]['pct_sampled_cells']}% of sampled cells", "2000-2500 m sampled share")
need(f"ratio {e[('Elev','2000-2500')]['sampling_ratio']}", "2000-2500 m ratio")
need(f"{e[('Annu','100-200')]['pct_area']}% of the country", "100-200 mm area")
need(f"{e[('Mean','26-30')]['pct_area']}% of the area", "26-30 C area")
k = {r["variable"][:4]: r for r in rows("table3b_ks_tests.csv")}
for v in ["Elev", "Annu", "Mean"]:
    need(f"*D* = {k[v]['KS_D']}", f"KS {v}")
sb = {r["bias_factor"]: r for r in rows("table4_sampbias_summary.csv")}
need(f"{sb['roads']['halving_km']} km", "roads halving distance")
need(f"halving distance {sb['cities']['halving_km']} km", "cities halving distance")
c = {(r["group"], r["checklist_status"]): r for r in rows("table2_checklist_completeness.csv")}
for g in ["Birds", "Vascular plants", "Amphibians", "Reptiles", "Mammals"]:
    for col in ["pct_known", "pct_georeferenced", "pct_since_1991"]:
        need(f"{float(c[(g, 'certain')][col]):.1f}%", f"{g} {col}")
need(f"{int(c[('Vascular plants','GBIF species NOT on checklist')]['known_in_gbif'])} vascular plants", "plants not on checklist")
need(f"{int(c[('Mammals','GBIF species NOT on checklist')]['known_in_gbif'])} mammals", "mammals not on checklist")
reg = {r["region"]: r for r in rows("table5_provenance_publisher_region.csv")}
need(f"{reg['Outside Africa']['pct_records']}%", "published outside Africa")
s3 = {r["scenario"]: r for r in rows("tableS3_sensitivity.csv")}
need(f"{s3['S6 species with >= 5 records up to 1990']['pct_historical_only']}%", "S6 robustness")
ok = sum(c_[0] for c_ in checks)
print(f"{ok}/{len(checks)} checks passed")
for c_ in checks:
    if not c_[0]:
        print("NOT FOUND:", c_[1], "|", c_[2])
