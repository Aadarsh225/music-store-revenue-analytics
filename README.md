# Music Store Revenue Analytics

**Where should an online music store spend its next marketing budget?**

This portfolio project uses PostgreSQL, Python and Power BI to answer that question.

> **This is a simulated scenario.** The store, its stakeholders and the business problem are invented for this project. The data is a public sample dataset, not records from a real company.

**Status:** in progress. Findings will be added once the queries behind them have been run and checked.

## Business questions

| Stakeholder | Questions |
|---|---|
| Head of Sales | Which countries and customers drive revenue? Who is slipping away? |
| Marketing Manager | Which city should host a promotional festival? Which genres should we promote? |
| Catalogue Manager | Which tracks never sell? Do customers buy full albums or single tracks? |
| Support Manager | How does revenue compare across support reps, allowing for tenure and customer count? |

## Project structure

| Folder | Purpose |
|---|---|
| `data/` | Source dataset |
| `docs/` | Requirements, KPI definitions, data notes and summary |
| `exports/` | Files prepared for Power BI |
| `notebooks/` | Charts and analysis notebook |
| `scripts/` | Data loading and export scripts |
| `sql/` | Schema, quality checks, views and analysis queries |
| `tests/` | Automated data tests |

## Setup

You need Python 3.11 or later and PostgreSQL.

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
```

On macOS or Linux, use `source .venv/bin/activate` and `cp .env.example .env`. Then put your own database details in `.env`. Git ignores that file.

Create the database once, then load the data:

```
createdb -U postgres music_store
python scripts/load_data.py
```

You can rerun the load at any time. It replaces the contents of the 11 tables, and keeps the previous data if anything fails.

## Data source

The dataset comes from [avishek-choudhary/Music-Store-Analysis](https://github.com/avishek-choudhary/Music-Store-Analysis). All queries and text in this repository are written from scratch.
