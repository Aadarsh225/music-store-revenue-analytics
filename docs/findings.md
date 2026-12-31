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
