# Part 3 — Visualization, EDA & Business Thinking

## Run

Install dependencies with `pip install -r requirements.txt`, then run **Restart and Run All** on `part3_visualization_eda.ipynb`. It uses only this folder's four CSVs and creates the required Matplotlib and interactive Plotly figures inline; no image files are required.

## Analysis and limitations

The notebook profiles missingness, cleans duplicate country/video/day rows, joins category labels, summarizes views and likes, applies the IQR rule, computes numeric correlations and a heatmap, builds a unique-video funnel, measures day-based trending retention, and compares first-trending-week cohorts. It includes at least five labeled Matplotlib charts, two Plotly charts, and written interpretations immediately after each chart. The final content briefing is generated from the notebook's calculated metrics and includes a limitation statement.

**Important provenance limitation:** the supplied archive says these are synthetic instructor-reference records, not real YouTube data. The analysis and briefing therefore describe only the supplied synthetic sample. The fixed, generated time window and selection of already-trending videos limit inference even if authentic data is substituted. Do not present synthetic patterns as real-world strategy evidence.

## Profile and cleaning results

The three local country files contain 46,230 rows and 17 columns before cleaning. In the raw combined data, `likes` has 12 missing values (0.026%), `comment_count` has 36 (0.078%), and `description` has 1,624 (3.513%); the notebook reports a count and percentage for each. The 230 duplicate `(country, video_id, trending_date)` rows are removed. Missing count metrics are filled with zero for calculations, with raw missingness retained for disclosure; missing descriptions are retained because they are not used in the analysis. The 92 records flagged `video_error_or_removed` are kept and counted, as are 1,048 comments-disabled and 544 ratings-disabled records; disabled metrics are not treated as ordinary observed engagement. The `[none]` tags sentinel occurs 3,785 times and remains a string, date parsing has no failures, no rows are missing the required video ID or trending date, and the left category merge retains all 46,000 cleaned records with zero unmatched category IDs.

## Chart interpretations

The interpretations below refer to the executed notebook figures and explain why each chart type suits the data.

### Matplotlib

1. **Category appearances (bar chart).** Entertainment has the most appearances in the synthetic sample (12,270). A bar chart fits discrete categories and makes their counts easy to compare.
2. **Views distribution (log-scaled histogram).** Views are right-skewed: the mean is 1,179,665, the median is 318,389, and the mode is 16,000. A histogram shows a single numeric distribution, while log scaling lets the long upper tail and the more common lower counts remain visible together.
3. **Views and likes (log-scaled scatter plot).** Views and likes have a positive correlation of 0.921, with variation among categories and records. A scatter plot fits two quantitative variables and shows their association; log axes reduce compression from extreme values.
4. **Average views by category and country (grouped bar chart).** GB has the highest overall mean views per appearance (1,584,041) in this generated sample, while the grouped bars show how category means vary across countries. Grouped bars suit comparisons among categorical groups, though the long-tailed distribution can pull averages upward.
5. **Trending retention by country (line chart).** Among videos with enough follow-up data, GB has the highest retention at day 2 (70.1%) and day 7 (15.3%). A line chart fits ordered elapsed days and makes the decline over time visible; videos without a complete observation window for a day are excluded from that day's denominator.
6. **Numeric correlation heatmap.** The two strongest off-diagonal pairs are views/likes (r = 0.921) and views/comment count (r = 0.916), both positive associations in this sample. A heatmap compactly compares all pairwise coefficients; correlation does not show that likes cause views because exposure, topic and audience size may affect both.

### Plotly

7. **Interactive views and likes (scatter plot).** The chart plots a reproducible 4,000-record sample and reveals individual titles and categories on hover. A scatter plot suits two numeric measures, and hover fields provide record context without overcrowding the figure with labels.
8. **Interactive average views by category and country (grouped bar chart).** The chart compares average views for each category-country combination and exposes the underlying values on hover. Grouped bars suit categorical comparisons of a numeric summary, while interactivity makes the many category labels easier to inspect.

## Distribution and outlier results

| Metric | Mean | Median | Mode | Shape by ordering | IQR outliers |
|---|---:|---:|---:|---|---:|
| Views | 1,179,665.24 | 318,389 | 16,000 | Right-skewed (`mean > median > mode`) | 5,079 |
| Likes | 45,838.71 | 10,204 | 0 | Right-skewed (`mean > median > mode`) | 5,263 |

The notebook applies the specified `[Q1 − 1.5×IQR, Q3 + 1.5×IQR]` rule. It keeps these outliers because exceptional reach and engagement are relevant to the strategy question; it reports their counts rather than clipping the observations.

## Unique-video funnel

Funnel stages use one row per globally unique `video_id`; peak views and maximum comments are aggregated across its appearances and countries. Conversion is shown relative to the preceding stage and to the first stage.

| Stage | Videos | Conversion from previous | Conversion from first |
|---|---:|---:|---:|
| Ever trended | 14,699 | 100.00% | 100.00% |
| Peak views above median | 7,349 | 50.00% | 50.00% |
| Peak views above 90th percentile | 1,470 | 20.00% | 10.00% |
| Above 90th percentile and 1,000+ comments | 1,441 | 98.03% | 9.80% |

The largest absolute drop is from all videos to the above-median peak-view stage (7,350 videos), as expected when applying a median threshold. Only 29 videos in the 90th-percentile group fail the 1,000-comment threshold, so high-reach videos in this sample usually also have substantial comments; this is a descriptive result of the synthetic data.

## Retention and cohort results

Retention counts a video-country trajectory as day 1 on its first trending date and checks whether it appears on the exact subsequent calendar day. Videos without enough remaining dates in their country’s observation window are excluded for that day.

| Day | All eligible trajectories retained | US | GB | IN |
|---:|---:|---:|---:|---:|
| 2 | 63.81% (9,476 / 14,850) | 65.75% | 70.12% | 57.72% |
| 3 | 42.80% (6,274 / 14,660) | 44.68% | 50.50% | 35.76% |
| 5 | 20.26% (2,892 / 14,272) | 21.21% | 27.11% | 14.61% |
| 7 | 10.49% (1,459 / 13,906) | 11.65% | 15.25% | 6.12% |

Category retention also differs: Music has the highest day-2 retention (81.3%) and News & Politics the lowest (41.0%). This suggests Music videos in this sample more often remain listed after day 1, while News & Politics videos more often disappear; category rates use only trajectories with a complete day-2 observation window.

For weekly cohorts of globally unique videos, average peak views range by 956,383. The highest-mean cohort is 2017-11-20 to 2017-11-26 (1,303,773 average peak views; 1,283 videos); the smallest cohort is 2018-01-29 to 2018-02-04 (254 videos; 347,390 average peak views). The late cohort is much smaller, so cohort differences may reflect sample size and the generated time window rather than a durable trend.

## Content strategy briefing

In this synthetic sample, Entertainment is the most frequent category, with 12,270 trending appearances. The median time from publishing to a trending snapshot is 3.0 days in IN, the shortest country median in the sample. Among countries with a complete observation window, day-2 retention is highest in GB (70.1%), and day-7 retention is highest in GB (15.3%). Music has the highest category day-2 retention (81.3%), while News & Politics has the lowest (41.0%), suggesting the latter disappears after day 1 more often. Music has the highest average lifespan by category (5.33 days), while GB has the highest country-level average (3.65 days). The largest absolute funnel loss is 7,350 at the above-median peak-view step; reach and discussion should be treated as separate signals. This is a fixed synthetic time window containing only videos already selected as trending, so it cannot estimate the chance that an ordinary upload will trend or establish real-world causal effects.