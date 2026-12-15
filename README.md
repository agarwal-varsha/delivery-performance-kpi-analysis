# Delivery performance and customer reviews: an operations KPI analysis

**Business question:** How often do orders arrive later than promised? Where and when does it happen? And does lateness hurt customer reviews?

This is the kind of recurring KPI report an operations analyst owns. I checked data quality, built one clean table with SQL joins, calculated the KPIs, cross-checked them in Excel and wrote a one-page memo for a manager.

*Built with LLM assistance (Claude). I ran, checked and can explain every step.*

## Data

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle, licence CC BY-NC-SA 4.0). It contains real, anonymised orders from a Brazilian marketplace, 2016-2018, in linked tables: orders, order items, customers, sellers, reviews, products and payments.

**Scope:** 96,203 delivered orders purchased from January 2017 to August 2018. The 2016 months and Sep-Oct 2018 have too few orders to use.

**Definition:** an order is **late** if it was delivered on a later calendar day than the promised (estimated) delivery date.

## Data-quality checks (`sql/01_data_quality.sql`)

| Check | Result | What I did |
|---|---|---|
| Delivered orders with no delivery date | 8 | Excluded (cannot be measured) |
| Orders not marked delivered but with a delivery date | 6 | Excluded (status and dates disagree) |
| Handed to carrier before payment approval | 1,359 | Noted; these dates are not used in the KPI |
| Delivered before being handed to carrier | 23 | Noted; the KPI uses only the delivery date and the promised date |
| Duplicate review IDs / orders with 2+ reviews | 814 / 547 | Used the average review score per order |

## Results

| KPI | Value |
|---|---|
| Delivered orders | 96,203 |
| On-time rate | 93.2% (6.8% late) |
| Average delivery time vs promised | 12.5 days vs 24.3 days |
| Average delay when late | 10.6 days |
| Average review: on time vs 8+ days late | 4.29 vs 1.70 |

1. **Lateness costs reviews.** 79% of orders that were 8 or more days late got a 1 or 2 star review, against 9% of on-time orders.
2. **Peak months break the promise.** The late rate was 12.4% in November 2017 (the Black Friday month) and 19.0% in March 2018, against a usual 3-5%.
3. **Rio de Janeiro drives late volume.** It has 13% of orders but 23% of late deliveries (late rate 12.1%, against 4.5% in Sao Paulo).
4. **It is not mainly a few bad sellers.** The top 10% of sellers by late orders have 74% of late orders, but they also handle 63% of all orders.

![Late rate by month](images/late_rate_by_month.png)

![Review by lateness](images/review_by_lateness.png)

![Late share by state](images/late_share_by_state.png)

The recommendations are in the one-page [manager memo](memo.md).

## Files

| File | What it does |
|---|---|
| `load_data.py` | Loads the CSV files into a SQLite database (`olist.db`) |
| `sql/01_data_quality.sql` | Data-quality checks |
| `sql/02_build_delivered_orders.sql` | Builds the clean one-row-per-order table (joins orders, customers, reviews) |
| `sql/03_kpis.sql` | KPIs: headline, monthly trend, reviews by lateness, states, seller ranking (CTE + RANK), seller concentration (NTILE) |
| `run_sql.py` | Runs a SQL file, prints the results and saves them to `outputs/` |
| `make_charts.py` | Draws the charts above |
| `excel/kpi_check.xlsx` | Excel cross-check: late % by state with COUNTIF/COUNTIFS and XLOOKUP, compared with the SQL result (all differences 0) |
| `POWER_BI_GUIDE.md` | How the Power BI dashboard is built (measures in DAX) |
| `memo.md` | One-page findings and recommendations for a manager |

## How to run

1. Download the dataset from Kaggle and put the CSV files in `data/`.
2. Run:
```
pip install -r requirements.txt
python load_data.py
python run_sql.py sql/01_data_quality.sql
python run_sql.py sql/02_build_delivered_orders.sql
python run_sql.py sql/03_kpis.sql
python make_charts.py
```
You can also open `olist.db` in [DB Browser for SQLite](https://sqlitebrowser.org/) and run the SQL files there.

## Limitations

- The data comes from one Brazilian marketplace, 2017-2018.
- "Late" compares calendar days only.
- The data shows patterns, not causes. For example, it does not explain the cause of the March 2018 spike.
- An order with items from several sellers counts once for each seller in the seller analysis.
