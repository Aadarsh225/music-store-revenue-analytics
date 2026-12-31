# Findings

Each finding names the query behind it. Definitions are in [kpi_definitions.md](kpi_definitions.md). The data covers only 59 customers, so results for a single city or small country can depend on one person.

## Revenue

Source: [sql/04_revenue_analysis.sql](../sql/04_revenue_analysis.sql)

### 1. Revenue has not grown in four years

- **What happened:** revenue was 1,201.86 in 2017 and 1,138.50 in 2020, a fall of 5.3%. It fell 6.8% in 2020 alone. Average order value stayed between 7.59 and 7.80, while orders ranged from 150 to 159 a year. (Query 1)
- **Why it matters:** yearly revenue has moved with the number of orders, not their size.
- **What to do:** aim the marketing budget at getting customers to order more often, and measure it by order count.

### 2. Five countries bring in 58% of revenue

- **What happened:** the USA (22.1%), Canada (11.4%), Brazil (9.1%), France (8.3%) and Germany (7.1%) make up 57.9% of revenue. (Query 3)
- **Why it matters:** the USA leads because it has the most customers, 13 of 59. Its revenue per customer is 80.04, almost the same as the store average of 79.82 (4,709.43 / 59).
- **What to do:** treat the USA as the largest audience, not as a market of unusually high spenders.

### 3. Prague is the top city, but it has only two customers

- **What happened:** Prague earned 273.24, ahead of Mountain View at 169.29. Revenue per customer in the Czech Republic is 136.62, the highest of any country. (Queries 3 and 4)
- **Why it matters:** two loyal customers do not show wider demand in the city. No city has more than two customers.
- **What to do:** look after these two customers, and test demand before spending heavily in Prague.

### 4. The United Kingdom had the largest fall in 2020

- **What happened:** UK revenue fell from 98.01 to 36.63, a drop of 61.38. Total revenue fell by 83.16. (Queries 1 and 5)
- **Why it matters:** the UK has three customers, so this may reflect one or two people buying less. The data does not show why.
- **What to do:** contact the UK customers to find out what changed.

**Do not read much into single months.** Monthly orders range from 5 to 22, so growth swings widely. January 2018 shows 537.9% growth only because December 2017 had 5 orders. Use yearly figures or the 3-month average. (Query 2)

## Customers

Source: [sql/05_customer_analysis.sql](../sql/05_customer_analysis.sql)

### 5. Sixteen customers are at risk of leaving

- **What happened:** 16 of 59 customers have not ordered for more than 180 days. They account for 1,184.04 of past revenue, or 25.1%. (Queries 2 and 3)
- **Why it matters:** three of them are in the top third by revenue: François Tremblay (Montréal), Enrique Muñoz (Madrid) and Luis Rojas (Santiago).
- **What to do:** contact these three first, then work down the list in query 2.
- **Estimated impact:** about 74 a year, or 6.5% of 2020 revenue. This assumes that the 16 customers would return to their average yearly spend (1,184.04 / 4 years = 296.01) and that one in four does so. The one-in-four rate is an assumption, not a result. Some of these customers also ordered in early 2020, so not all of it would be extra revenue.

This list is a warning, not proof of loss. About 26% of past gaps between orders were longer than 180 days, and those customers came back.

### 6. Revenue is spread across many customers

- **What happened:** the top 20% of customers (12 of 59) bring in 27.9% of revenue. (Query 6)
- **Why it matters:** the common "80/20" pattern does not apply here. Losing one top customer would hurt less than a general drop in ordering.
- **What to do:** run retention offers for all customers rather than a small VIP programme.

### 7. Customers stay, but fewer than half reorder within 90 days

- **What happened:** all 59 customers have ordered more than once. Even so, only 44.4% of orders were followed by another within 90 days. The yearly rate stayed between 42.3% and 47.0%. The 2020 figure covers orders up to 1 October only. (Query 4)
- **Why it matters:** the store keeps its customers, so ordering more often is the clearer chance to grow.
- **What to do:** test a reminder or offer between 60 and 90 days after an order, and track the 90-day repeat rate.

### 8. Most customers are still buying in their third year

- **What happened:** of the 37 customers who first ordered in January to March 2017, 95% ordered in their second year and 92% in their third. (Query 5)
- **Why it matters:** the store has gained few new customers. 57 of the 59 placed their first recorded order in 2017, and none first ordered after June 2018.
- **What to do:** keep existing customers buying, and consider a separate budget for finding new ones.

The data starts in January 2017, so some of these customers may have joined earlier. The other groups have between 1 and 9 customers, which is too few to compare.

## Catalogue

Source: [sql/06_catalogue_analysis.sql](../sql/06_catalogue_analysis.sql)

### 9. Rock leads almost everywhere

- **What happened:** Rock earns 55.4% of revenue, followed by Metal (13.0%) and Alternative & Punk (10.3%). Together they earn 78.7%. Rock is the top genre in 23 of 24 countries; Argentina, with one customer, is the exception. (Queries 1 and 2)
- **Why it matters:** one campaign theme can work across markets. Rock is also 37.0% of the catalogue, so part of its lead comes from having more to sell.
- **What to do:** lead with Rock, using artists with wide appeal. Queen earns the most (190.08), and The Rolling Stones reach the most customers in the top 10 (47 of 59). (Query 3)

### 10. Some small genres sell well for their size

- **What happened:** Easy Listening sold 3.08 units per track, Alternative 2.93 and R&B/Soul 2.61, compared with 2.03 for Rock. (Query 1)
- **Why it matters:** customers buy these genres often, given how few tracks the store offers.
- **What to do:** try adding a few more tracks in these genres and check whether sales per track hold up. Easy Listening has only 24 tracks, so treat its result with care.

### 11. Almost half the catalogue has never sold

- **What happened:** 1,697 of 3,503 tracks (48.4%) have never sold, and 96 albums have not sold a single track. (Queries 4 and 5)
- **Why it matters:** 210 of the 213 tracks listed at 1.99 have never sold. All 213 are TV, drama, comedy or science fiction, so the data cannot separate the effect of price from the type of content.
- **What to do:** leave these titles out of the marketing plan and review whether to keep them. Also review Latin, which is 16.5% of the catalogue but 3.5% of revenue. The data has no storage or licence costs, so it cannot show what removing tracks would save.

### 12. Album orders are worth twice as much

- **What happened:** 111 of 614 orders (18.1%) were full albums, and they brought in 31.0% of revenue. Their average value is 13.14, compared with 6.46 for orders of individual tracks. (Query 6)
- **Why it matters:** albums raise order value, which has otherwise stayed flat. 54 of 59 customers have bought at least one.
- **What to do:** test a "complete the album" offer for customers who buy several tracks from one album.

An album order contains every track of an album with at least three tracks. This shows that the two kinds of order differ. It does not prove that promoting albums would make customers spend more overall.

## Support reps

Source: [sql/07_support_rep_analysis.sql](../sql/07_support_rep_analysis.sql)

### 13. The gap between reps mostly reflects customer count and tenure

- **What happened:** Jane Peacock has the most revenue (1,731.51), then Margaret Park (1,584.00) and Steve Johnson (1,393.92). Jane also has the most customers (21, compared with 20 and 18) and the longest tenure. Over the period when all three were employed, revenue per customer was 64.85 for Steve, 62.51 for Jane and 59.85 for Margaret. (Queries 1 and 2)
- **Why it matters:** the rep with the lowest total has the highest revenue per customer once the comparison is fair. A ranking by total revenue would be misleading.
- **What to do:** do not base rewards or reviews on total revenue. Compare revenue per customer over the same period.

**The remaining gap is small.** It is 5.00 per customer over more than three years, while customers on each rep's list typically differ by about 19 to 23 in total revenue. (Query 3) With three reps, the data cannot show that one performs better than another.

It also credits all sales to the current rep. Sales worth 614.79 took place before that rep was hired.

## Festival city

Source: [sql/08_festival_city.sql](../sql/08_festival_city.sql)

### 14. Prague is the best choice for a small test event

- **What happened:** Prague scores 0.988 out of 1. São Paulo is second at 0.696 and Mountain View third at 0.661. Prague has the highest revenue (273.24), and its revenue grew 87.5% from 2017-2018 to 2019-2020. (Query 1)
- **Why it matters:** the result does not depend on the chosen weights. Prague wins outright in all 55 weight mixes that give revenue at least 10%. It also stays first when each city's best customer is removed. (Queries 2 and 3)
- **What to do:** run a small, low-cost event in Prague led by Rock, which is 51.8% of what its customers buy. Agree a target for new customers first, and only fund a full festival if the test meets it. (Query 4)

**How cities were scored**

| Measure | Weight | Reason |
|---|---|---|
| Revenue | 50% | The clearest sign of past demand |
| Customer count | 30% | Shows whether demand comes from more than one person |
| Growth | 20% | Shows direction, but is unreliable with so few customers |

São Paulo wins only when revenue is given no weight. Both of its customers are on the churn-risk list, as are both customers in Berlin. Both Prague customers are active. (Query 5)

**This is weak evidence for a large festival.** Prague has two customers, and no city has more. The data shows where existing customers spend most. It has nothing on city population, event costs, venue options or local demand, which the store needs to check before committing money.
