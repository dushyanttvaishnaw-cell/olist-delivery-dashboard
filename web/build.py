"""
Builds web/index.html: reads the CSV extracts in tableau/, packs them into a
compact JSON blob, and inlines it plus Chart.js into the template so the
page is a single file with no data fetching.

    python web/build.py
"""
import json
import pandas as pd
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
T = ROOT / "tableau"

ms = pd.read_csv(T / "monthly_state.csv")
lr = pd.read_csv(T / "lateness_reviews.csv")
cs = pd.read_csv(T / "category_state.csv")

months = sorted(ms["order_month"].str.slice(0, 7).unique())
states = sorted(ms["customer_state"].unique())
buckets = ["7+ days early", "0-6 days early", "1-3 days late", "4-7 days late", "8+ days late"]
region = dict(ms[["customer_state", "region"]].drop_duplicates().values)

# keep the top 25 categories by revenue, fold the rest into "other"
top = cs.groupby("category")["revenue"].sum().nlargest(25).index
cs["category"] = cs["category"].where(cs["category"].isin(top), "other")
cs = cs.groupby(["order_month", "customer_state", "category"], as_index=False)["revenue"].sum()
cats = sorted(cs["category"].unique())

mi = {m: i for i, m in enumerate(months)}
si = {s: i for i, s in enumerate(states)}
bi = {b: i for i, b in enumerate(buckets)}
ci = {c: i for i, c in enumerate(cats)}
M = lambda s: mi[s[:7]]

data = {
    "months": months, "states": states, "buckets": buckets, "region": region,
    "cats": cats,
    "ms": [[M(r.order_month), si[r.customer_state], int(r.orders), round(r.gmv, 2),
            int(r.delivered), int(r.late), float(r.sum_delivery_days or 0),
            int(r.reviews), int(r.sum_review or 0), int(r.one_star)]
           for r in ms.fillna(0).itertuples()],
    "lr": [[M(r.order_month), si[r.customer_state], bi[r.bucket], int(r.orders),
            int(r.sum_review or 0), int(r.reviews)] for r in lr.fillna(0).itertuples()],
    "cs": [[M(r.order_month), si[r.customer_state], ci[r.category], round(r.revenue, 2)]
           for r in cs.itertuples()],
}

html = (ROOT / "web" / "template.html").read_text()
chartjs = (ROOT / "web" / "vendor" / "chart.umd.min.js").read_text()
html = html.replace("/*__CHARTJS__*/", chartjs)
html = html.replace("/*__DATA__*/", json.dumps(data, separators=(",", ":")))
(ROOT / "web" / "index.html").write_text(html)
print(f"web/index.html written, {len(html) / 1024:.0f} KB")
