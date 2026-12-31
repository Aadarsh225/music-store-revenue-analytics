# Data Quality Log

Results come from [sql/02_quality_checks.sql](../sql/02_quality_checks.sql), run after a full load. The file has 19 checks:

- **Must be 0:** a problem here would make the analysis wrong. All 7 pass.
- **Review:** a problem here needs a decision. 11 of the 12 found records, and each decision is below.

## Checks that pass

- Every invoice total equals the sum of its line items. Total revenue is 4,709.43.
- Every invoice has lines, and every line has a valid invoice and track.
- All invoices are dated from 2017 to 2020, and every month has invoices.
- No two customers share an email address.
- All employees were at least 18 when hired.
- Every invoice's billing city and country match the customer record.

## Issues and decisions

| # | Issue | Records | Decision | Effect on the analysis |
|---|---|---|---|---|
| 1 | The same track appears twice on one invoice | 12 extra lines | Keep | 11.88 in revenue, or 0.25% of the total. See the note below. |
| 2 | Invoice dated before the customer's current rep was hired | 77 invoices | Keep, and report rep revenue with and without them | 614.79 in revenue, or 13.1% of the total, may belong to someone else. |
| 3 | Track sold below its list price (0.99 instead of 1.99) | 3 lines | Keep the price paid | None. Revenue uses the price on the invoice line. |
| 4 | Customer has two invoices on one day | 2 extra invoices | Keep as separate orders | The amounts differ, so they do not look like duplicates. |
| 5 | Missing billing state | 304 invoices | Store as empty | None. The analysis uses city and country. |
| 6 | Missing billing postcode | 55 invoices | Store as empty | None. |
| 7 | Missing composer | 978 tracks | Store as empty | None. Composer is not analysed. |
| 8 | Two tracks with the same name on one album | 6 extra tracks | Keep | None. The track IDs and lengths differ. |
| 9 | Artist with no albums | 71 artists | Keep | Left out of artist rankings because they have nothing to sell. |
| 10 | Playlist name used twice | 4 extra playlists | Keep | None. Playlists are not used in the analysis. |
| 11 | Playlist with no tracks | 4 playlists | Keep | None. |

**Note on issue 1.** This check was first set to "must be 0" and failed. The repeated lines have their own line numbers, and the invoice totals include them, so the customer was charged for both. The data cannot show whether that was intended. Removing the lines would make invoice totals and line items disagree. Album purchase analysis counts each track once per invoice, so repeats do not affect it.

## Fixes made during loading

The CSV files in `data/` are unchanged. [scripts/load_data.py](../scripts/load_data.py) and the column types make these corrections:

| Problem in the source | Fix |
|---|---|
| Some totals have rounding noise, such as `11.879999999999999` | Rounded to 2 decimal places |
| Missing billing details are stored as the text `None` | Converted to empty values |
| Some city names have extra spaces | Spaces removed |
| Employee dates are stored day first | Converted to dates |
