# Music Store Revenue Analytics

[![Data tests](https://github.com/Aadarsh225/music-store-revenue-analytics/actions/workflows/ci.yml/badge.svg)](https://github.com/Aadarsh225/music-store-revenue-analytics/actions/workflows/ci.yml)

**Where should an online music store spend its next marketing budget?**

**Answer:** on getting existing customers to order more often, starting with 16 who have gone quiet. The data does not support paying for a full festival yet. If the store wants an event, Prague is the best place for a small test.

> **This is a simulated scenario.** The store, its stakeholders and the business problem are invented for this project. The data is a public sample dataset, not records from a real company.

Built with PostgreSQL, SQL, Python, pytest and GitHub Actions. A Power BI dashboard is planned: the [guide](docs/dashboard_guide.md) and [data exports](exports/) are ready.

## Key findings

| Finding | Evidence |
|---|---|
| Revenue is flat | 2020 revenue was 5.3% below 2017, while average order value stayed between 7.59 and 7.80 |
| Customers stay but order slowly | All 59 have ordered more than once, but only 44% of orders were followed by another within 90 days |
| Some customers are slipping away | 16 customers, with 25% of past revenue, have not ordered for over 180 days |
| Rock leads | It earns 55% of revenue and is the top genre in 23 of 24 countries |
| Almost half the catalogue is unsold | 1,697 of 3,503 tracks (48%) have never sold |
| Albums raise order value | Full-album orders average 13.14, compared with 6.46 for individual tracks |
| Total revenue is a poor way to rank support reps | The rep with the lowest total has the highest revenue per customer over the same period |
| Prague scores highest for a festival | It wins all 55 weight mixes that give revenue at least 10%, but has only two customers |

**Read more:** [executive summary](docs/executive_summary.md) · [all 14 findings](docs/findings.md) · [charts](notebooks/key_charts.ipynb)

## How it works

```mermaid
flowchart LR
    A[11 CSV files] --> B[Python load script]
    B --> C[(PostgreSQL tables)]
    C --> D[Quality checks]
    C --> E[Star-schema views]
    E --> F[SQL analysis]
    E --> G[Charts notebook]
    E --> H[Power BI exports]
```

The reporting views form a star schema, with one row per track sold in the centre:

```mermaid
erDiagram
    dim_customer ||--o{ fact_sales : "customer_id"
    dim_track ||--o{ fact_sales : "track_id"
    dim_employee ||--o{ fact_sales : "employee_id"
    dim_date ||--o{ fact_sales : "date_key"
```

| Folder | Contents |
|---|---|
| `data/` | Source CSV files, unchanged |
| `docs/` | [Requirements](docs/business_requirements.md), [KPI definitions](docs/kpi_definitions.md), [data dictionary](docs/data_dictionary.md), [quality log](docs/data_quality_log.md), findings and summary |
| `exports/` | CSV files for Power BI |
| `notebooks/` | Six charts |
| `scripts/` | Data load and Power BI export |
| `sql/` | Schema, quality checks, views and five analysis files |
| `tests/` | Data tests, run by GitHub Actions on every push |

## How to run it

You need Python 3.11 or later and PostgreSQL. CI uses Python 3.13 and PostgreSQL 18.

**1. Install the packages and create your settings file**

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
```

On macOS or Linux, use `source .venv/bin/activate` and `cp .env.example .env`. Then put your database details in `.env`. Git ignores that file.

**2. Create the database and load the data**

```
createdb -U postgres music_store
python scripts/load_data.py
```

You can rerun the load at any time. It replaces the contents of the 11 tables, and keeps the previous data if anything fails.

**3. Create the analysis views and exports, then run the tests**

```
python scripts/export_powerbi.py
pytest
```

**4. Explore the results**

Run any analysis file, or open the notebook:

```
psql -U postgres -d music_store -f sql/04_revenue_analysis.sql
jupyter notebook notebooks/key_charts.ipynb
```

## Limitations

- **Small sample.** There are only 59 customers, and 47 of 53 cities have just one. City and small-country results can depend on one person.
- **No costs.** The data cannot show profit, campaign returns or the cost of a festival.
- **No causes.** The analysis shows patterns, not why they happened.
- **Current rep only.** Past changes of support rep are not recorded. 77 invoices are dated before the customer's current rep was hired.
- **No currency.** The data does not say which currency the amounts are in.

## Credits

The dataset comes from [avishek-choudhary/Music-Store-Analysis](https://github.com/avishek-choudhary/Music-Store-Analysis), which does not state a licence. It appears to be a modified version of the [Chinook sample database](https://github.com/lerocha/chinook-database) by Luis Rocha, which has an MIT-style licence. All queries and text in this repository were written from scratch.

Created by [Aadarsh Kumar Singh](https://github.com/Aadarsh225).
