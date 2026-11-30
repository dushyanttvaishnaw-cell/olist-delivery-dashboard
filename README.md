# Olist Delivery & Sales Dashboard

**Live dashboard: [https://dushyantsportfolio.netlify.app/olist-dashboard/**
](https://beeslivedashboard.netlify.app/)
Interactive dashboard on 97,905 orders from Olist, a Brazilian online marketplace (Jan 2017 to Aug 2018). It answers three things a marketplace ops team would actually ask every week: how fast are sales growing, are orders getting there on time, and what happens to reviews when they don't.

![overview](screenshots/01_overview.png)

The numbers come from my [Olist SQL analysis](https://github.com/dushyanttvaishnaw-cell/olist-ecommerce-sql). That repo builds the Postgres database and the `v_orders` / `v_items` views. This one pulls extracts from those views and puts them in front of people who aren't going to read SQL.

## What you can do with it

* Filter by region (chips), by state, and by month range. Every chart and KPI updates.
* Click any bar in the "Late % by state" chart to filter the whole page to that state. Click it again to clear.
* KPIs compare the selected period to the period right before it of the same length (so Jan to Aug 2018 is compared to May to Dec 2017).
* Filters go in the URL, so you can link to a specific view, e.g. [Northeast, 2018 only](https://dushyantsportfolio.netlify.app/olist-dashboard/?region=Northeast&from=2018-01).

## What it shows

* **Growth was all volume.** Jan to Aug GMV went from R$3.58M to R$8.60M year over year, with average order value flat around R$160.
* **On time is usually 93 to 98%, except twice.** Black Friday Nov 2017 dropped to 87.6%, and Feb to Mar 2018 fell to 85.9% then 81.0%. Filter to the Northeast and Mar 2018 drops below 70%.
* **Late deliveries destroy reviews.** Orders that arrive early average 4.29 stars. 8+ days late averages 1.70, and 70% of those are 1 star.
* **The Northeast is the problem region.** Alagoas (21.5% late) and Maranhão (17.5%) are the worst states. Rio de Janeiro is "only" 12.1% late, but on 12,310 delivered orders that's 1,495 late ones, more than all nine Northeast states combined (1,150).

![northeast 2018](screenshots/02_northeast_2018.png)

![rio](screenshots/03_rio_de_janeiro.png)

## How it's built

```
Postgres (olist-ecommerce-sql)
   └─ sql/extracts.sql  ──>  tableau/*.csv  ──>  web/build.py  ──>  web/index.html
```

1. `sql/extracts.sql` has four queries against the views: monthly KPIs by state, delivery bucket by state, category revenue by state, and an order level file. `build_extracts.sh` runs them and saves CSVs into `tableau/`.
2. `web/build.py` packs the three aggregated CSVs into compact JSON and inlines it, plus Chart.js, into `web/template.html`. Output is one 410 KB HTML file. No server, no API calls, loads instantly.
3. All filtering happens in the browser on the aggregated rows. Monthly x state is only 533 rows, so it's instant.

I went with aggregated extracts instead of shipping all 98k orders because the page only needs about 11k rows to answer every question it asks.

### Tableau version

`tableau/orders_detail.csv` is the order level extract for building the same thing in Tableau Public. `tableau/BUILD_NOTES.md` has the calculated fields, sheet layout and colors I'm using.

## Run it yourself

```
# 1. build the database first (see olist-ecommerce-sql)
# 2. then, from this repo:
./build_extracts.sh
python web/build.py
open web/index.html
```

To host: drop the `web/` folder (just `index.html` is enough) on Netlify, or turn on GitHub Pages for the repo and point it at `/web`.

## Files

```
sql/extracts.sql         queries that feed the dashboard
build_extracts.sh        runs them, writes tableau/*.csv
tableau/                 CSV extracts + Tableau build notes
web/template.html        dashboard layout, styles, chart logic
web/build.py             inlines data + Chart.js into index.html
web/index.html           the built dashboard
web/vendor/              Chart.js 4.4.4 (MIT)
screenshots/
```

Data: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), CC BY-NC-SA 4.0. Built with SQL, Python and Chart.js.
