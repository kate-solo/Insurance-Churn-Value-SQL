"""Exports results from the dbt database, draws the chart, writes the Power BI hand-over and fills README.md from README.template.md."""
import csv, json, os
import duckdb
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

con = duckdb.connect(os.environ.get("CHURN_DB", "churn.duckdb"), read_only=True)


def rows(sql):
    cur = con.execute(sql)
    names = [c[0] for c in cur.description]
    return [dict(zip(names, v)) for v in cur.fetchall()]


def keyed(sql, key):
    return {v.pop(key): v for v in rows(sql)}


r = {
    "check": rows("from check_against_paper")[0],
    "definitions": keyed("from leavers_by_definition order by 1", "definition"),
    "year_results": {v["year_result"]: v["n"] for v in rows("select year_result, count(*) as n from stg_policy_year group by 1 order by 1")},
    "leavers": {("lost_money" if v.pop("lost_money") else "made_money"): v for v in rows("from leavers_split_of_money order by lost_money")},
    "by_length": rows("from leavers_and_stayers order by 1, 2"),
    "claim_order": rows("from claim_order_check")[0],
    "next_year_trap": rows("from next_year_trap order by 1"),
    "groups": rows("from lapse_and_margin_by_group order by 1, 2"),
    "segments": rows("from segment_decision order by money_at_risk_choose desc"),
    "largest_claims": rows("select count(*) as policies, sum(claims_cost) as cost from (from fct_policy_value where has_left order by claims_cost desc limit 50)")[0],
    "budget": keyed("from budget_comparison order by 1", "plan"),
}
for s in r["segments"]:
    s["renewals_test"] = int(s["renewals_test"])
r["boxes_that_held"] = sum(s["box"] == s["box_test"] for s in r["segments"])
os.makedirs("results", exist_ok=True)
json.dump(r, open("results/summary.json", "w"), indent=2)
for name in ("leavers_and_stayers", "lapse_and_margin_by_group", "segment_decision"):
    out = rows(f"from {name} order by all")
    with open(f"results/{name}.csv", "w", newline="") as f:
        w = csv.DictWriter(f, out[0].keys()); w.writeheader()
        w.writerows({k: round(v, 4) if isinstance(v, float) else v for k, v in o.items()} for o in out)

if os.environ.get("SKIP_README"):
    print("results written"); raise SystemExit

# Chart: share that lost money, leavers against stayers, at the same length of cover
INK, SOFT, BASE, BLUE, PALE = "#191919", "#666666", "#c2c2c2", "#257de0", "#9dc8f7"
plt.rcParams.update({"font.family": ["Helvetica Neue", "Arial", "DejaVu Sans"], "font.size": 12, "text.color": INK})
names = {"All": "All policies", "2 one year": "Covered one year", "4 two years": "Covered two years"}
cell = {(v["length_of_cover"], v["has_left"]): v for v in r["by_length"]}
fig, ax = plt.subplots(figsize=(10, 4.6), dpi=160)
for i, k in enumerate(names):
    for dy, left, colour in ((-0.19, True, BLUE), (0.19, False, PALE)):
        v = 100 * cell[k, left]["share_lost_money"]
        ax.barh(i + dy, v, height=0.34, color=colour)
        ax.text(v + 0.3, i + dy, f"{v:.0f}%", va="center", weight="bold")
        ax.text(0.3, i + dy, "Left" if left else "Stayed", va="center", color="white" if left else INK, size=11)
ax.set_yticks(range(3), names.values()); ax.invert_yaxis(); ax.set_xticks([]); ax.set_xlim(0, 28)
ax.tick_params(length=0, colors=INK)
for s in ("top", "right", "bottom"):
    ax.spines[s].set_visible(False)
ax.spines["left"].set_color(BASE)
fig.text(0.03, 0.955, "Leavers lost the insurer money more often, but most did not", size=17, weight="bold", va="top")
fig.text(0.03, 0.88, "Share of policies whose claims cost more than the premium they paid while covered", color=SOFT, va="top")
fig.text(0.03, 0.02, "Source: Segura-Gisbert, Lledó and Pavía, motor insurance portfolio, 2015 to 2018 (CC BY 4.0). Own calculation.", color=SOFT, size=10)
fig.subplots_adjust(left=0.175, right=0.97, top=0.80, bottom=0.09)
fig.savefig("results/leavers_and_stayers.png")

# Power BI hand-over
os.makedirs("powerbi/data", exist_ok=True)
exports = {
    "Policy": "select * exclude (half) from dim_policy order by policy_id",
    "Policy Value": "from fct_policy_value order by policy_id",
    "Policy Year": """select policy_id, year_no, year_end as renewal_date, year_result, earned_premium from fct_policy_year order by policy_id, year_no""",
    "Date": "from dim_date order by date",
    "Segment": "from segment_decision order by money_at_risk_choose desc",
}
for name, sql in exports.items():
    con.execute(f"copy ({sql}) to 'powerbi/data/{name}.parquet' (format parquet, compression zstd)")
json.dump(keyed("from powerbi_expected", "filter_name"), open("powerbi/expected.json", "w"), indent=2)

p = lambda v, d=0: f"{100 * v:.{d}f}%"
m = lambda v: f"€{abs(v) / 1e6:.1f} million"
d = list(r["definitions"].values())
g = {v["group_name"]: v for v in r["groups"]}
values = {
    "share": p(d[1]["share_lost_money"]), "leavers": f"{d[1]['leavers']:,}", "stay_share": p(d[3]["share_lost_money"]),
    "naive_share": p(d[0]["share_lost_money"]), "naive_rows": f"{d[0]['leavers']:,}", "never_share": p(d[0]["share_never_started"]),
    "customer_share": p(d[2]["share_lost_money"]), "customer_n": f"{d[2]['leavers']:,}",
    "made_share": p(r["leavers"]["made_money"]["share"]), "made_money": m(r["leavers"]["made_money"]["total_margin"]),
    "lost_money": m(r["leavers"]["lost_money"]["total_margin"]), "net": m(r["leavers"]["made_money"]["total_margin"] + r["leavers"]["lost_money"]["total_margin"]),
    "net_capped": m(r["leavers"]["made_money"]["total_margin_capped"] + r["leavers"]["lost_money"]["total_margin_capped"]),
    "top50": m(r["largest_claims"]["cost"]), "costs_share": p(cell["All", True]["share_lost_money_after_25pct_costs"]),
    "two_left": p(cell["4 two years", True]["share_lost_money"]), "two_stay_n": cell["4 two years", False]["policies"], "two_stay": p(cell["4 two years", False]["share_lost_money"]),
    "lift": p(r["budget"]["Targeted"]["money_at_risk_per_customer"] / r["budget"]["Everyone"]["money_at_risk_per_customer"] - 1),
    "reach": p(r["budget"]["Targeted"]["share_of_customers"]), "even": f"€{r['budget']['Everyone']['money_at_risk_per_customer']:.0f}",
    "targeted": f"€{r['budget']['Targeted']['money_at_risk_per_customer']:.0f}", "offer_max": f"€{0.2 * r['budget']['Everyone']['money_at_risk_per_customer']:.0f}",
    "boxes": r["boxes_that_held"], "segments": len(r["segments"]),
    "order_up": p(r["claim_order"]["share_up"]), "order_n": f"{r['claim_order']['went_up'] + r['claim_order']['went_down']:,}",
    "trap_yes": p(r["next_year_trap"][1]["loss_ratio_next_year"]), "trap_no": p(r["next_year_trap"][0]["loss_ratio_next_year"]),
    "rows": f"{r['check']['rows_here']:,}", "policies": f"{r['check']['policies']:,}", "never_n": f"{r['year_results']['never started']:,}",
}
for k, name in (("broker", "Broker"), ("agent", "Agent"), ("half", "Half-yearly"), ("yearly", "Yearly"), ("t1", "1 First year"), ("t2", "2 Years 2 to 4"), ("t3", "3 Year 5 or later")):
    values[k + "_lapse"] = p(g[name]["lapse_rate"]); values[k + "_margin"] = f"€{g[name]['margin_per_year_capped']:.0f}"
text = open("README.template.md").read()
for k, v in values.items():
    text = text.replace("{{" + k + "}}", str(v))
assert "{{" not in text, "unfilled number in README: " + text[text.index("{{"):][:40]
open("README.md", "w").write(text)
print("results, Power BI tables and README written")
