# TrendPulse — What's Actually Trending Right Now

This repository contains four self-contained analyses of the supplied US, GB and IN daily trending-video CSVs. Each Part has its own notebook, `data/` directory, dependency list and run instructions:

1. [Part 1 — Python foundations](part1_python_foundations/README.md)
2. [Part 2 — NumPy and Pandas](part2_numpy_pandas/README.md)
3. [Part 3 — Visualization and EDA](part3_visualization_eda/README.md)
4. [Part 4 — SQL and spreadsheet](part4_sql_spreadsheet/README.md)

## Data provenance and limitation

The dataset is named **Trending YouTube Video Statistics**. The files used here were supplied in the LMS archive at the project-provided download link. The archive's own `README.md` explicitly identifies its country CSVs as **synthetic instructor-reference data**, not real YouTube statistics. It contains 16,080 US rows, 15,075 GB rows, 15,075 IN rows and a 17-row category lookup. The combined 46,230 rows meet the assignment's row-count threshold, but the synthetic provenance does **not** meet its requirement for real public data. Consequently, every computed result is an analysis of the supplied generated data and must not be interpreted as a finding about actual YouTube trends. Replace the country files and lookup with authentic course-provided files before making real-world claims.

The dataset follows the schema of the public *Trending YouTube Video Statistics* dataset (commonly distributed through Kaggle); it is not claimed as original work. No API, scraping or network access is used by the notebooks.

## Run

Open the relevant `.ipynb` in Google Colab or Jupyter, keep its local `data/` directory alongside it, install that Part's `requirements.txt`, then use **Restart and Run All**. Each notebook works only with its own folder's data. Part 4 additionally creates its cleaned CSV tables and `.xlsx` workbook when run.

The analysis, cleaning rules and interpretation text are documented in the individual Part READMEs and notebook Markdown cells. The Part 4 README also explains how to load its generated CSVs into MySQL Workbench and run the SQL file.
