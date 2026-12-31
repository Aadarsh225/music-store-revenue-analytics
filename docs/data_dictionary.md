# Data Dictionary

The 11 CSV files in `data/` are unmodified copies from [avishek-choudhary/Music-Store-Analysis](https://github.com/avishek-choudhary/Music-Store-Analysis).

**Licence note:** that repository does not state a licence. The tables and the `chinookcorp.com` staff emails suggest that the data is a modified version of the [Chinook sample database](https://github.com/lerocha/chinook-database), which has an MIT-style licence. Customers and employees are sample records.

PK means primary key and FK means foreign key. Types are those used in PostgreSQL.

## How the tables connect

```mermaid
erDiagram
    artist ||--o{ album : has
    album ||--o{ track : contains
    genre ||--o{ track : classifies
    media_type ||--o{ track : formats
    track ||--o{ invoice_line : "sold as"
    invoice ||--|{ invoice_line : contains
    customer ||--o{ invoice : places
    employee ||--o{ customer : supports
    employee ||--o{ employee : manages
    playlist ||--o{ playlist_track : lists
    track ||--o{ playlist_track : "appears in"
```

## Sales tables

### invoice (614 rows): one row per order

| Column | Type | Description |
|---|---|---|
| invoice_id | integer, PK | Order number |
| customer_id | integer, FK to customer | Customer who placed the order |
| invoice_date | date | Order date. The source includes a time, but it is always midnight. |
| billing_address | text | Billing street address |
| billing_city | text | Billing city |
| billing_state | text, nullable | Billing state. 304 rows contain the text `None`. |
| billing_country | text | Billing country |
| billing_postal_code | text, nullable | Billing postcode. 55 rows contain the text `None`. |
| total | numeric(10,2) | Order total. Some source values have rounding noise, such as `11.879999999999999`. |

### invoice_line (4,757 rows): one row per track in an order

| Column | Type | Description |
|---|---|---|
| invoice_line_id | integer, PK | Line number |
| invoice_id | integer, FK to invoice | Order the line belongs to |
| track_id | integer, FK to track | Track sold |
| unit_price | numeric(10,2) | Price paid. Always 0.99. |
| quantity | integer | Units sold. Always 1. |

## People tables

### customer (59 rows): one row per customer

| Column | Type | Description |
|---|---|---|
| customer_id | integer, PK | Customer number |
| first_name, last_name | text | Customer name |
| company | text, nullable | Company. Empty for 49 customers. |
| address, city, country | text | Customer address |
| state | text, nullable | State. Empty for 29 customers. |
| postal_code | text, nullable | Postcode. Empty for 4 customers. |
| phone | text, nullable | Phone. Empty for 1 customer. |
| fax | text, nullable | Fax. Empty for 47 customers. |
| email | text | Email address |
| support_rep_id | integer, FK to employee | Current support rep |

### employee (9 rows): one row per employee

| Column | Type | Description |
|---|---|---|
| employee_id | integer, PK | Employee number |
| last_name, first_name | text | Employee name |
| title | text | Job title |
| reports_to | integer, FK to employee, nullable | Manager. Empty for the most senior employee. |
| levels | text | Job level, from L1 to L7 |
| birthdate, hire_date | date | Stored day first in the source, such as `14-08-2016 00:00` |
| address, city, state, country, postal_code | text | Employee address |
| phone, fax, email | text | Contact details |

## Catalogue tables

### track (3,503 rows): one row per track

| Column | Type | Description |
|---|---|---|
| track_id | integer, PK | Track number |
| name | text | Track name. Names can repeat. |
| album_id | integer, FK to album | Album |
| media_type_id | integer, FK to media_type | File format |
| genre_id | integer, FK to genre | Genre |
| composer | text, nullable | Composer. Empty for 978 tracks. |
| milliseconds | integer | Length in milliseconds |
| bytes | bigint | File size in bytes |
| unit_price | numeric(10,2) | List price. 3,290 tracks cost 0.99 and 213 cost 1.99. |

### Lookup and playlist tables

| Table | Rows | Columns |
|---|---|---|
| album | 347 | album_id (integer, PK), title (text), artist_id (integer, FK to artist) |
| artist | 275 | artist_id (integer, PK), name (text) |
| genre | 25 | genre_id (integer, PK), name (text) |
| media_type | 5 | media_type_id (integer, PK), name (text) |
| playlist | 18 | playlist_id (integer, PK), name (text). Four names appear twice. |
| playlist_track | 8,715 | playlist_id (integer, FK to playlist), track_id (integer, FK to track). Both columns together form the PK. |

## Reporting views

These views are in the `reporting` schema and form a star schema: one table of sales surrounded by tables that describe them. All analysis and the Power BI dashboard use them.

| View | One row per | Rows | Key |
|---|---|---|---|
| fact_sales | Invoice line | 4,757 | invoice_line_id |
| dim_customer | Customer | 59 | customer_id |
| dim_track | Track, including unsold tracks | 3,503 | track_id |
| dim_employee | Employee | 9 | employee_id |
| dim_date | Day from 1 January 2017 to 31 December 2020 | 1,461 | date_key |

`fact_sales` joins to each dimension by its key. Its `employee_id` is the customer's current support rep.
