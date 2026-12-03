# Part 2 — NumPy & Pandas Data Wrangling

## Run

Install with `pip install -r requirements.txt`, then run **Restart and Run All** on `part2_numpy_pandas.ipynb` in Colab or Jupyter. All four required CSVs are in this folder's `data/`; no other Part or network resource is used.

## Design and cleaning decisions

The supplied data has 46,230 combined source rows across US, GB and IN, but the archive identifies it as synthetic instructor-reference data rather than real YouTube measurements. The notebook demonstrates numeric NumPy arrays, zero-safe ratios, min-max normalization, a weighted engagement score (views 0.50, likes 0.30, comments 0.20), logarithmic views, masks, reshape and broadcasting. It also profiles each raw country DataFrame and the combined frame, parses dates, audits missingness, removes duplicate `(country, video_id, trending_date)` appearances, retains missing descriptions, fills missing count metrics with zero for calculations, and drops rows without a video ID or usable trending date (none occur in this sample).

### Data-quality findings and handling

| Issue in the supplied sample | Count | Handling |
|---|---:|---|
| Missing `likes` | 12 (0.026%) | Filled with zero to keep the NumPy arrays aligned and permit a transparent score; missingness is reported before filling, and this conservative substitution may lower affected scores. |
| Missing `comment_count` | 36 (0.078%) | Filled with zero to permit array-based calculations; the raw missingness report is retained, and this may lower affected scores. |
| Missing `description` | 1,624 (3.513%) | Retained; descriptions are not needed for this analysis. |
| Repeated `(country, video_id, trending_date)` rows | 230 | Removed with `drop_duplicates`; the country/video/day key defines a duplicate appearance. |
| `video_error_or_removed` flag | 92 | Retained and counted for audit rather than silently removed. |
| Disabled metrics | 1,048 comments-disabled; 544 ratings-disabled | Flags are retained; zero metrics in these records are not treated as missing engagement evidence. |
| Literal `[none]` tag sentinel | 3,785 | Retained as a string marker; it is not a null value. |
| Invalid trending dates / publish timestamps | 0 / 0 | Both columns are converted with `errors='coerce'`; parse failures are counted. |
| Missing video IDs / trending dates | 0 / 0 | `dropna` removes such records if present; none needed removal here. |
| Category IDs without a lookup match | 0 | Left merge preserves all rows and verifies that none are lost. |

The archive's own README says the data is synthetic, so none of these measurements support claims about actual YouTube behavior.

The category lookup is attached with a left merge so no valid trending record is lost; unmatched categories remain explicit. Engagement is a transparent descriptive score, not a predictive model. The output explains each handling choice and prints counts instead of silently hiding data issues. Because the supplied files are synthetic, replace them with genuine course-provided files before interpreting results as platform behavior.