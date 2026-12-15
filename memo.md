# Memo: late deliveries and customer reviews

**To:** Head of Operations
**Data:** 96,203 delivered orders, purchased January 2017 to August 2018 (Olist public dataset)

## The point

1 in 15 orders arrives late (6.8%), and late orders destroy reviews: orders 4 or more days late average about 2 stars out of 5. On-time orders average 4.3. The problem is concentrated in **peak months** and **certain regions**, not in a few bad sellers.

## What the data shows

1. **Lateness costs reviews.** On time: 4.29 average, with 9% of orders rated 1-2 stars. 4-7 days late: 2.11, with 68% rated 1-2 stars. 8+ days late: 1.70, with 79% rated 1-2 stars.
2. **Peaks break the promise.** The late rate is normally 3-5%, but it was 12.4% in November 2017 (the Black Friday month) and 14-19% in February-March 2018. The data does not show the cause of the 2018 spike.
3. **Rio de Janeiro is the biggest problem by volume.** It has 13% of orders but 23% of late deliveries, with a late rate of 12.1% against 4.5% in Sao Paulo. Some north-eastern states are worse in rate (Maranhao 17.5%) but small in volume.
4. **It is not mainly a few bad sellers.** The 10% of sellers with the most late orders account for 74% of late orders, but they also handle 63% of all orders. Lateness follows volume more than seller quality.
5. **The promised date is already generous.** On average delivery is promised in 24 days and arrives in 12.5. When an order is late, it is late by about 11 days.

## Recommendations

1. **Plan peak capacity:** add carrier capacity before November, and investigate the February-March 2018 spike before the next season.
2. **Review delivery to Rio de Janeiro and the north-east:** check carriers and routes there, and set region-specific promised dates.
3. **Warn customers early:** when an order is likely to be more than 3 days late, contact the customer first. Reviews collapse after 3 days late.
4. **Track monthly:** late rate by month, by state and by seller (sellers with 100+ orders), with an alert when a seller goes above 12%.

## Limits

- This is public data from one Brazilian marketplace (2017-18).
- "Late" means delivered on a later calendar day than the promised date.
- The data shows patterns, not causes.
- About 1,400 orders have dates in an impossible order (mostly a carrier date before the payment approval). These dates are not used in the late-delivery KPI, so they do not change the results (see the README).
