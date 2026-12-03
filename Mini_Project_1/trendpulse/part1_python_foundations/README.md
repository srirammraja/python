# Part 1 — Python Foundations & Data Structures

## Run

Install dependencies with `pip install -r requirements.txt`, then open `part1_python_foundations.ipynb` in Colab or Jupyter and run **Restart and Run All**. The notebook reads only `data/USvideos.csv`, `data/GBvideos.csv`, `data/INvideos.csv` and `data/categories.csv`; it makes no network calls. It reports source row counts and checks that at least 40,000 records from three countries were loaded.

## Design and cleaning decisions

The supplied archive is synthetic instructor-reference data (see the [repository overview](../README.md)); its values are not real YouTube measurements. The notebook preserves the loaded rows and reports parse failures per field. Blank or invalid count values are substituted with zero for the numeric exercise, but invalid views/likes/dislikes are also tagged so classification marks those records `Unrated`; unparseable dates become `None` and are counted. Original disable/error flags remain available, so zero-valued engagement is not automatically interpreted as genuine audience activity. Trending dates are parsed using the observed compact `yy.dd.mm` layout; publish timestamps use ISO parsing.

The notebook demonstrates lists of dictionaries, immutable tuples, sets and set operations, counters, nested dictionaries, slicing, function/local scope, `for`/`while` loops, `range()` with index access, and transparent classification. Classification thresholds are stated in the notebook: ratings-disabled rows, missing/invalid metrics and zero total ratings are `Unrated`; zero-view rows with valid ratings are `Low Engagement`; otherwise a like ratio below 0.50 is `Divisive`; at least 1,000,000 views and a ratio of at least 0.85 is `Viral Hit`; at least 100,000 views with a ratio of at least 0.85 is `Steady Performer`; remaining records are `Low Engagement`. Comments-disabled videos can still qualify using views and likes. All divisions are guarded against zero denominators.

## Data source

The LMS-provided archive linked in the assignment describes itself as synthetic. The files are retained unchanged in this Part's `data/` folder to make the exercise reproducible, but they do not satisfy the prompt's real-data provenance requirement. Replace them with authentic country CSVs before drawing conclusions about actual trends.