# KPI Definitions

These definitions apply to every query, chart and dashboard in this project.

## Reporting period

| Item | Value |
|---|---|
| First invoice | 3 January 2017 |
| Last invoice | 30 December 2020 |
| Reference date ("today") | 30 December 2020, the last invoice date |

The data is historical, so recency is measured from the reference date. Using the real date would make every customer look lost.

December 2020 has no invoices on its final day. It is treated as a complete month because the data cannot show whether that day is missing or simply had no sales.

## Definitions

| KPI | Formula |
|---|---|
| **Revenue** | `SUM(invoice_line.unit_price * invoice_line.quantity)` |
| **Average order value** | Revenue / number of distinct invoices |
| **Revenue growth** | (Revenue this period - revenue previous period) / revenue previous period |
| **Revenue share** | Revenue for the group / total revenue for the same period |
| **Repeat purchase rate** | Customers with two or more invoices / customers with one or more invoices |
| **90-day repeat rate** | Invoices followed by another from the same customer within 90 days / all invoices dated at least 90 days before the reference date |
| **Active customer** | Last invoice is 180 days or less before the reference date |
| **Churn-risk customer** | Last invoice is more than 180 days before the reference date |
| **Revenue per rep** | Revenue from all customers currently assigned to the rep |
| **Revenue per customer, by rep** | Revenue per rep / customers assigned to the rep |
| **Tenure-adjusted revenue per rep** | Revenue dated on or after the rep's hire date / months from hire date to reference date |

## Why these rules

**Revenue comes from invoice lines, not `invoice.total`.** An invoice total repeats once for every line after a join, so adding it up would overstate revenue.

**Active means 180 days.** Customers have 555 gaps between one invoice and the next. The median gap is 97 days, and 74% are 180 days or shorter. A 90-day rule would flag many customers who are buying at their normal pace.

**Churn risk is a warning, not proof.** About 26% of past gaps were longer than 180 days, and those customers did come back. The store should use the list to decide whom to contact, not to count lost customers.

**The 90-day repeat rate is needed.** All 59 customers have at least four invoices, so the standard repeat purchase rate is 100% and cannot show change. The 90-day rate leaves out the most recent invoices because they have not had a full 90 days to be followed by another.

**Rep revenue is shown with and without the tenure adjustment.** The data records only each customer's current rep. 77 invoices are dated before that rep was hired, so the tenure-adjusted figure leaves them out.
