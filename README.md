# The Russian Invasion of Ukraine and European Energy Futures Prices
*Event-Study Evidence from Gas and Oil Markets, 2018–2024*

The analysis notebooks in folders 02–09 load data directly from Azure Blob Storage. They also fetch individual TTF contract prices and the published forecasts from the [thesis data app](https://energy-futures-data-app.vercel.app/). You don’t need to download the data separately, change any file paths or enter API keys.

My master’s thesis looks at how gas and oil futures responded to Russia’s invasion of Ukraine. I compare returns across six markets over the first eight trading sessions, from 24 February to 7 March 2022.

For Dutch TTF gas futures, I also examine how returns relate to physical conditions and news coverage of the war. I then ask whether the same information helps predict the next session’s return or its range.

## Data imports (folder 01)

For live downloads, notebooks 02 and 03 read their API keys from environment variables. Notebook 04 uses your Copernicus account.

| Notebook or query | What it does | What you need |
| --- | --- | --- |
| [01 Futures prices](01%20Data%20Imports/01%20Futures%20prices.ipynb) | Collects daily closing prices for six futures markets from Yahoo Finance and TradingView. | Saved workbooks or `yfinance` and `tvDatafeed` |
| [02 Gas storage and LNG](01%20Data%20Imports/02%20Gas%20storage%20and%20LNG.ipynb) | Combines EU gas storage levels with data on LNG send-out and terminal capacity. | AGSI storage CSV and either saved ALSI records or `GIE_API_KEY` for downloads |
| [03 Wind and hydropower](01%20Data%20Imports/03%20Wind%20and%20hydropower.ipynb) | Converts wind and hydropower readings into daily generation totals. | Saved ENTSO-E files or `ENTSOE_TOKEN` for downloads |
| [04 Heating degree days](01%20Data%20Imports/04%20Heating%20degree%20days.ipynb) | Calculates population-weighted heating degree days for the EU and UK. | GISCO boundaries and either saved ERA5 files or a Copernicus CDS API key configured for `cdsapi` |
| [05a GDELT all media.sql](01%20Data%20Imports/05a%20GDELT%20all%20media.sql) | Counts all articles and conflict-related articles each day across eligible GDELT sources. | Google BigQuery access |
| [05b GDELT newspaper panel.sql](01%20Data%20Imports/05b%20GDELT%20newspaper%20panel.sql) | Reports the same daily counts separately for each of the 12 newspapers. | Google BigQuery access |
| [06 Conflict news](01%20Data%20Imports/06%20Conflict%20news.ipynb) | Uses the two BigQuery exports to calculate the daily and weekly share of articles about the war. | CSV exports from 05a and 05b |
| [07 CME settlements and calendars](01%20Data%20Imports/07%20CME%20settlements%20and%20calendars.ipynb) | Extracts settlement prices for the March and April 2022 TTF contracts and identifies exchange holidays. | CME SPAN and Globex archives |

Run queries 05a and 05b in BigQuery and save each result as a CSV file before running notebook 06. The opening cells of 06 list the filenames and the default location, `Data/GDELT` alongside the repository.

## Analysis notebooks

I grouped the exploratory work into three notebooks in [02 EDAs](02%20EDAs). The first two cover prices and physical indicators, and the third covers news. The data app also keeps earlier tables from the individual source files. Its downloads list the original archive alongside the related notebooks below.

| Folder | Notebook | What it does |
| --- | --- | --- |
| 02 | [01 Prices and physical data](02%20EDAs/01%20Prices%20and%20physical%20data.ipynb) | Matches returns across markets and pairs daily TTF returns with physical indicators. |
| 02 | [02 Markets and physical indicators](02%20EDAs/02%20Markets%20and%20physical%20indicators.ipynb) | Plots prices, return variability and seasonal patterns in the physical indicators. |
| 02 | [03 Conflict news](02%20EDAs/03%20Conflict%20news.ipynb) | Compares coverage of the war in the 12 newspapers with coverage across all media. |
| 03 | [01 Abnormal returns and event windows](03%20Event%20Study/01%20Abnormal%20returns%20and%20event%20windows.ipynb) | Estimates abnormal returns over several event windows around the invasion. |
| 04 | [01 Matched gas and oil returns](04%20Benchmark-Adjusted%20Return%20Analysis/01%20Matched%20gas%20and%20oil%20returns.ipynb) | Compares gas and oil returns over matched trading intervals before and after adjusting for historical differences. |
| 05 | [01 Daily return gaps](05%20Difference-in-Differences%20%28DiD%29/01%20Daily%20return%20gaps.ipynb) | Compares average daily return gaps before and after the invasion for four market pairs. |
| 06 | [01 TTF regressions](06%20OLS/01%20TTF%20regressions.ipynb) | Estimates how daily and weekly TTF returns relate to physical conditions and news coverage. Compares current and lagged heating requirements on the same 135 weeks. |
| 07 | [01 H1 and H2 robustness checks](07%20Robustness%20and%20Statistical%20Inference/01%20H1%20and%20H2%20robustness%20checks.ipynb) | Checks the TTF response and the TTF–Henry Hub gap against earlier moves, calculates Welch intervals and compares historical means with the Bloomberg Commodity Index (BCOM). Also checks how the results change with the end date of the event window. |
| 07 | [02 TTF contract sensitivity](07%20Robustness%20and%20Statistical%20Inference/02%20TTF%20contract%20sensitivity.ipynb) | Checks how the switch from the March to the April TTF contract affects the estimates. |
| 08 | [01 Forecast inputs](08%20Mean%20Forecasting%20and%20Machine%20Learning/01%20Forecast%20inputs.ipynb) | Matches each forecast date to earlier returns, physical indicators and news coverage. |
| 08 | [02 Mean models](08%20Mean%20Forecasting%20and%20Machine%20Learning/02%20Mean%20models.ipynb) | Uses OLS, Elastic Net and Random Forest to forecast the next TTF return. |
| 08 | [03 Mean forecast evaluation](08%20Mean%20Forecasting%20and%20Machine%20Learning/03%20Mean%20forecast%20evaluation.ipynb) | Checks whether the models beat forecasts based on the historical mean or a zero return. |
| 09 | [01 Quantile models](09%20Quantile%20Forecasting/01%20Quantile%20models.ipynb) | Estimates the 10th, 50th and 90th percentiles of the next TTF return. |
| 09 | [02 Quantile and interval evaluation](09%20Quantile%20Forecasting/02%20Quantile%20and%20interval%20evaluation.ipynb) | Measures quantile losses, interval scores and how often the 80% prediction intervals cover the observed return. |

## How to reproduce the results

Open a terminal in the repository folder, install the packages and start JupyterLab.

```bash
python -m pip install jupyterlab numpy pandas openpyxl matplotlib scipy statsmodels scikit-learn threadpoolctl
jupyter lab
```

Run the cells in each notebook from top to bottom. Start with the three notebooks in folder 02 in numerical order, then work through folders 03–07 for the event study, market comparisons, regressions and robustness checks. If you’re looking for a particular result, you can run any notebook in folders 02–07 on its own.

For [Table E.7](https://energy-futures-data-app.vercel.app/analysis/robustness?result=table-e-7#results), run [01 TTF regressions](06%20OLS/01%20TTF%20regressions.ipynb) in folder 06. The first comparison changes only the timing of heating degree days (HDD). The last row also uses current-week wind and B11 hydropower.

For [Table D.6](https://energy-futures-data-app.vercel.app/analysis/robustness?result=table-d-6#results), run [01 H1 and H2 robustness checks](07%20Robustness%20and%20Statistical%20Inference/01%20H1%20and%20H2%20robustness%20checks.ipynb) in folder 07. It reads the [daily BCOM closing levels](https://masterthesisdata2026.blob.core.windows.net/thesis-data/BCOM_Bloomberg_Commodity_Index_Daily_2018_2024.csv) from Azure and matches them to the start and end dates of each gas return. The series is the USD excess return index from [Investing.com](https://www.investing.com/indices/bloomberg-commodity-historical-data).

The final cell of the same notebook reproduces [Table D.2, Panel F](https://energy-futures-data-app.vercel.app/analysis/robustness?result=table-d-2&panel=6#results). It holds the historical means and the start date of 24 February 2022 fixed and varies the last session from +5 to +10.

I ran the mean and quantile forecasts on Google Cloud Platform (GCP) and evaluated both on the same 898 dates. You can see how I selected them in `08/01 Forecast inputs`. To score the published forecasts, open `08/03 Mean forecast evaluation` and `09/02 Quantile and interval evaluation` in fresh kernels and run all the cells.

If you’d like to refit the models yourself, allow several hours. Run `08/02` followed by `08/03` for the mean forecasts and `09/01` followed by `09/02` for the quantiles. Keep both notebooks in each pair on the same kernel so the evaluation uses your new forecasts.
