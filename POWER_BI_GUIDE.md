# Power BI dashboard: build guide

The dashboard is built in Power BI Desktop from `outputs/delivered_orders.csv` (one row per delivered order) and `outputs/03_kpis_5.csv` (seller ranking).

## 1. Load the data
1. Open Power BI Desktop, then click **Get data > Text/CSV** and choose `outputs/delivered_orders.csv`. Click **Load**.
2. In **Table view**, check the types: `purchase_month` = Text, `is_late` = Whole number, `review_score` = Decimal number.

## 2. Measures (Modeling > New measure)
```
Orders = COUNTROWS(delivered_orders)
Late Orders = CALCULATE([Orders], delivered_orders[is_late] = 1)
Late % = DIVIDE([Late Orders], [Orders])
On-time % = 1 - [Late %]
Avg Delivery Days = AVERAGE(delivered_orders[delivery_days])
Avg Promised Days = AVERAGE(delivered_orders[promised_days])
Avg Review = AVERAGE(delivered_orders[review_score])
```
Format `Late %` and `On-time %` as percentages with 1 decimal place.

## 3. One page, top to bottom
1. **KPI cards (top row):** Orders, On-time %, Avg Delivery Days, Avg Promised Days, Avg Review.
2. **Line chart:** X = purchase_month, Y = Late %. Title: "Late deliveries by month".
3. **Bar chart:** Y = customer_state, X = Late %, sorted by Late % descending. Add a visual-level filter of Orders >= 500. Title: "Late % by state (500+ orders)".
4. **Column chart:** add a calculated column first:
   ```
   Lateness = SWITCH(TRUE(),
       delivered_orders[days_late] <= 0, "1. On time or early",
       delivered_orders[days_late] <= 3, "2. 1-3 days late",
       delivered_orders[days_late] <= 7, "3. 4-7 days late",
       "4. 8+ days late")
   ```
   Then X = Lateness, Y = Avg Review. Title: "Review score by lateness".
5. **Slicers:** customer_state and purchase_month.

## 4. Check it
The cards must show the same numbers as the SQL headline (KPI 1): 96,203 orders, 93.2% on time, 12.5 delivery days, 24.3 promised days, and a 4.16 average review.

## 5. Save
Save as `olist_delivery_dashboard.pbix` in this folder, and export a screenshot to `images/dashboard.png` for the README.
