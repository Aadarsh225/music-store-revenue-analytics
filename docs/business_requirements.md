# Business Requirements

> This is a simulated scenario. The store and its stakeholders are invented. The data is a public sample dataset, credited in the [README](../README.md).

## Problem

An online music store wants to grow revenue but does not know where to focus. It needs evidence to answer one question:

**Where should the store spend its next marketing budget?**

## Stakeholders and questions

| Stakeholder | Questions | Decision the answers support |
|---|---|---|
| Head of Sales | Which countries and customers drive revenue? Who is slipping away? | Which markets and customers to prioritise for retention |
| Marketing Manager | Which city should host a promotional festival? Which genres should we promote? | Festival location and campaign content |
| Catalogue Manager | Which tracks never sell? Do customers buy full albums or single tracks? | Which tracks to review, and whether to promote albums or singles |
| Support Manager | How does revenue compare across support reps, allowing for tenure and customer count? | Whether the gaps between reps need a closer look |

## Data available

These figures come from the source CSV files.

| Item | Value |
|---|---|
| Invoice dates | 3 January 2017 to 30 December 2020 |
| Invoices | 614 |
| Invoice lines | 4,757 |
| Customers | 59, all with at least one invoice |
| Billing locations | 53 cities in 24 countries |
| Tracks in the catalogue | 3,503 |
| Support reps with customers | 3 |

## Scope

**In scope**

- Revenue by month, country, city, customer, genre, artist and support rep
- Customer segments, repeat purchases, retention and churn risk
- Unsold tracks, and album purchases compared with single-track purchases
- A scored festival city recommendation, tested with different weights
- A three-page Power BI dashboard and a one-page executive summary

**Out of scope**

- **Profit and return on marketing spend.** The data has no costs, margins or campaign results.
- **Website behaviour.** The data has no visits, searches or abandoned baskets.
- **Price and discount analysis.** Every line sold has a unit price of 0.99 and a quantity of 1.
- **Revenue forecasts.** This project describes past sales.

## Assumptions

1. All amounts are in one currency. The data does not name it.
2. Each invoice is a completed sale. The data has no field for refunds or cancellations.
3. Location means the billing city and country on the invoice.
4. "Today" is set relative to the last invoice date, not the real date. The KPI definitions will state the exact rule.
5. Each customer's revenue is credited to their current support rep, because the data does not record earlier reps.

## Known limits

| Limit | Effect on the analysis |
|---|---|
| 47 of the 53 cities have one customer. The other six have two. | A city's result can depend on one person. The festival recommendation will be a direction to test, not proof of demand. |
| 15 of the 24 countries have one customer. | Country averages are unreliable for these markets and will be flagged. |
| 77 of the 614 invoices are dated before the customer's current rep was hired. | Another rep, or nobody, may have supported those sales. The rep comparison must show this. |
| There are only three support reps. | Differences between them cannot be generalised, or used alone to judge performance. |

## Success criteria

The project is complete when:

- each stakeholder question has an answer, or a clear statement that the data cannot answer it
- every published number can be traced to a query in this repository
- revenue in the reporting views matches revenue in the source invoice lines
- the final recommendation states its assumptions, risks and next steps
