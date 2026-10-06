# Tableau Public version

Same numbers as the web dashboard, built from the CSVs in this folder. Tableau Public (the free desktop app) can connect to text files directly, so no database needed.

## Connect

1. Tableau Public > Connect > Text file > `orders_detail.csv`
2. Check types: `order_month` and `purchase_date` as Date, `is_late` as Boolean, `customer_state` as String with geographic role **State/Province** (country = Brazil).

`orders_detail.csv` is one row per order, so everything below can be built from it alone. The other three CSVs are the pre-aggregated files the web version uses.

## Calculated fields

```
On Time %        1 - SUM(IF [Is Late] THEN 1 ELSE 0 END) / COUNT([Days To Deliver])
AOV              SUM([Gmv]) / COUNTD([Order Id])
Avg Review       AVG([Review Score])
Delivery Bucket  IF [Days Vs Estimate] <= -7 THEN "1. 7+ days early"
                 ELSEIF [Days Vs Estimate] <= 0 THEN "2. 0-6 days early"
                 ELSEIF [Days Vs Estimate] <= 3 THEN "3. 1-3 days late"
                 ELSEIF [Days Vs Estimate] <= 7 THEN "4. 4-7 days late"
                 ELSE "5. 8+ days late" END
Region           CASE [Customer State]
                   WHEN "SP" THEN "Southeast" WHEN "RJ" THEN "Southeast" WHEN "MG" THEN "Southeast" WHEN "ES" THEN "Southeast"
                   WHEN "PR" THEN "South" WHEN "SC" THEN "South" WHEN "RS" THEN "South"
                   WHEN "DF" THEN "Center-West" WHEN "GO" THEN "Center-West" WHEN "MT" THEN "Center-West" WHEN "MS" THEN "Center-West"
                   WHEN "AM" THEN "North" WHEN "PA" THEN "North" WHEN "RO" THEN "North" WHEN "RR" THEN "North"
                   WHEN "AP" THEN "North" WHEN "AC" THEN "North" WHEN "TO" THEN "North"
                   ELSE "Northeast" END
```

## Sheets

| Sheet | Build |
|---|---|
| KPI tiles | 6 small text sheets: SUM(Gmv), COUNTD(Order Id), AOV, On Time %, AVG(Days To Deliver), Avg Review |
| Trend | Columns: MONTH(Order Month). Rows: SUM(Gmv) as bars + On Time % as line, dual axis, don't sync |
| Reviews vs lateness | Columns: Delivery Bucket. Rows: Avg Review. Color by bucket (2 teal, 1 gold, 2 red) |
| State map | Filled map on Customer State, color = On Time % (diverging, reversed so late = red) |
| Late by state | Bar: Customer State vs 1 - On Time %, sorted desc, filter COUNT >= 200 |

## Dashboard

* 1200 x 900 fixed size (Tableau Public crops anything else weird on mobile)
* Filters: Region, Customer State, Order Month range, applied to all sheets using this data source
* Use the state map as a filter action (Dashboard > Actions > Filter, source = map)
* Colors from the web version: teal `#3c6e68`, gold `#c08a3e`, red `#a84a3a`, navy `#14192b`, background `#f6f2e8`

## Publish

File > Save to Tableau Public. Then on the Tableau Public profile, Edit Details and turn on "Allow workbook and its data to be downloaded" so people can open it.
