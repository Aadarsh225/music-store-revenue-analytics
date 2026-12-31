# Power BI Dashboard Guide

This guide builds a three-page dashboard from the CSV files in `exports/`. To refresh those files, run `python scripts/export_powerbi.py`.

The DAX measures have not been run in Power BI. Check your totals against the [expected values](#4-check-the-numbers) before using the dashboard.

## 1. Load the data

In Power BI Desktop, select **Get data > Text/CSV** and load all eight files.

| File | One row per |
|---|---|
| fact_sales | Track sold on an order |
| dim_customer | Customer |
| dim_track | Track |
| dim_employee | Employee |
| dim_date | Day |
| customer_rfm | Customer, with status and segment |
| order_type | Order, marked as full album or individual tracks |
| city_scores | City, with festival scores |

Check that `date_key` is a Date in both `fact_sales` and `dim_date`, and that `revenue` is a Decimal number.

## 2. Set up the model

Power BI may create some of these relationships for you. Delete any that are not in this table.

| From | To | Type |
|---|---|---|
| fact_sales[customer_id] | dim_customer[customer_id] | Many to one |
| fact_sales[track_id] | dim_track[track_id] | Many to one |
| fact_sales[employee_id] | dim_employee[employee_id] | Many to one |
| fact_sales[date_key] | dim_date[date_key] | Many to one |
| fact_sales[invoice_id] | order_type[invoice_id] | Many to one |
| customer_rfm[customer_id] | dim_customer[customer_id] | One to one |

Leave `city_scores` unconnected. Its scores are already calculated and should not change with filters.

Then:

1. Mark `dim_date` as the date table, using `date_key`.
2. Sort `month_name` by `month`.

## 3. Add the measures

```dax
Revenue = SUM ( fact_sales[revenue] )

Orders = DISTINCTCOUNT ( fact_sales[invoice_id] )

Customers = DISTINCTCOUNT ( fact_sales[customer_id] )

Average Order Value = DIVIDE ( [Revenue], [Orders] )

Revenue per Customer = DIVIDE ( [Revenue], [Customers] )

Revenue Last Year =
CALCULATE ( [Revenue], SAMEPERIODLASTYEAR ( dim_date[date_key] ) )

Revenue Growth % =
DIVIDE ( [Revenue] - [Revenue Last Year], [Revenue Last Year] )

Revenue Share % =
DIVIDE ( [Revenue], CALCULATE ( [Revenue], ALLSELECTED () ) )

Churn-Risk Customers =
CALCULATE ( COUNTROWS ( customer_rfm ), customer_rfm[status] = "Churn risk" )

Churn-Risk Revenue =
CALCULATE ( [Revenue], customer_rfm[status] = "Churn risk" )

Tracks Never Sold =
COUNTROWS (
    FILTER (
        dim_track,
        ISEMPTY ( CALCULATETABLE ( fact_sales, REMOVEFILTERS ( dim_date ) ) )
    )
)

Tracks Never Sold % = DIVIDE ( [Tracks Never Sold], COUNTROWS ( dim_track ) )

Full Album Order % =
DIVIDE (
    CALCULATE ( [Orders], order_type[order_type] = "Full album" ),
    [Orders]
)
```

Format the measures ending in `%` as percentages with one decimal place, and money with two.

`Tracks Never Sold` ignores the year filter on purpose. Otherwise a track that sold in 2018 would count as never sold when the page shows 2020.

## 4. Check the numbers

With no filters applied, the measures should match these query results.

| Measure | Expected value |
|---|---|
| Revenue | 4,709.43 |
| Orders | 614 |
| Customers | 59 |
| Average Order Value | 7.67 |
| Revenue per Customer | 79.82 |
| Revenue Growth %, with year set to 2020 | -6.8% |
| Churn-Risk Customers | 16 |
| Churn-Risk Revenue | 1,184.04 |
| Tracks Never Sold | 1,697 |
| Tracks Never Sold % | 48.4% |
| Full Album Order % | 18.1% |

## 5. Build the pages

Put the page title at the top left, filters in one row under it, then the cards, then the charts. Use one main colour, with grey for less important bars.

### Page 1: Overview

**Question:** where does revenue come from, and is it growing?

- **Filters:** `dim_date[year]`, `dim_customer[country]`
- **Cards:** Revenue, Orders, Average Order Value, Customers

| Visual | Fields | Title |
|---|---|---|
| Line chart | `dim_date[month_start]`, Revenue | Revenue has not grown since 2017 |
| Bar chart | `fact_sales[billing_country]`, Revenue, top 10 | Five countries bring in 58% of revenue |
| Table | `city_scores`: city, customers, revenue, growth_pct, top 10 by revenue | Prague leads, but has only two customers |

### Page 2: Customers

**Question:** who are the best customers, and who is slipping away?

- **Filters:** `dim_customer[country]`, `customer_rfm[segment]`
- **Cards:** Customers, Revenue per Customer, Churn-Risk Customers, Churn-Risk Revenue

| Visual | Fields | Title |
|---|---|---|
| Bar chart | `customer_rfm[segment]`, Revenue | Revenue by customer segment |
| Table | `customer_rfm`: name, country, last_order, recency_days, revenue, filtered to Churn risk | 16 customers have not ordered for over 180 days |
| Table | `dim_employee[employee_name]`, Customers, Revenue, Revenue per Customer | Support reps earn similar revenue per customer |

Do not add a year filter to this page. Status and segment are fixed at 30 December 2020 and would not change with it.

For a fair rep comparison, add a visual filter of `dim_date[date_key]` on or after 17 October 2017, when all three reps were employed. Revenue should then be 1,312.74 for Jane Peacock, 1,196.91 for Margaret Park and 1,167.21 for Steve Johnson.

### Page 3: Catalogue

**Question:** what should the store promote or review?

- **Filters:** `dim_date[year]`, `dim_track[genre]`
- **Cards:** Tracks Never Sold, Tracks Never Sold %, Full Album Order %

| Visual | Fields | Title |
|---|---|---|
| Bar chart | `dim_track[genre]`, Revenue Share %, top 10 | Rock earns 55% of revenue |
| Bar chart | `dim_track[artist_name]`, Revenue, top 10 | Top 10 artists by revenue |
| Bar chart | `dim_track[genre]`, Tracks Never Sold | Where the unsold tracks are |
| Bar chart | `order_type[order_type]`, Average Order Value | Full-album orders are worth twice as much |

Titles that state a number are true with no filters applied. Clear all filters before taking a screenshot.

## 6. Save your work

1. Save the file as `dashboard/music_store.pbix`.
2. Take a screenshot of each page and save them as `dashboard/overview.png`, `dashboard/customers.png` and `dashboard/catalogue.png`.
