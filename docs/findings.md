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
