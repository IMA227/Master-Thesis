# The Russian Invasion of Ukraine and European Energy Futures Prices
*Event-Study Evidence from Gas and Oil Markets, 2018–2024*

**Start with folder 01.** The analysis notebooks read the data directly from Azure Blob Storage. No separate downloads, file paths or API keys are needed. The notebooks also fetch TTF contract prices and published forecasts from the [thesis data app](https://energy-futures-data-app.vercel.app/).

In my master’s thesis, I compare gas and oil futures returns across six markets in the first eight trading sessions of the invasion (24 February to 7 March 2022). I also examine how physical conditions and news about the war relate to Dutch TTF gas returns and whether they help predict the next return or its range.

## Analysis notebooks

| Folder | Notebook | What it does |
| --- | --- | --- |
| 01 | [01 Prices and physical data](01%20EDAs/01%20Prices%20and%20physical%20data.ipynb) | Matches returns across markets and aligns daily TTF returns with physical indicators. |
| 01 | [02 Markets and physical indicators](01%20EDAs/02%20Markets%20and%20physical%20indicators.ipynb) | Plots prices, return variability and seasonal patterns in the physical indicators. |
| 01 | [03 Conflict news](01%20EDAs/03%20Conflict%20news.ipynb) | Compares conflict coverage across all media with coverage in 12 newspapers. |
| 02 | [01 Abnormal returns and event windows](02%20Event%20Study/01%20Abnormal%20returns%20and%20event%20windows.ipynb) | Estimates abnormal returns around the invasion over several event windows. |
| 03 | [01 Matched gas and oil returns](03%20Benchmark-Adjusted%20Return%20Analysis/01%20Matched%20gas%20and%20oil%20returns.ipynb) | Compares gas and oil returns over matched intervals before and after adjusting for historical differences. |
| 04 | [01 Daily return gaps](04%20Difference-in-Differences%20%28DiD%29/01%20Daily%20return%20gaps.ipynb) | Compares average daily return gaps before and after the invasion for four market pairs. |
| 05 | [01 TTF regressions](05%20OLS/01%20TTF%20regressions.ipynb) | Estimates how daily and weekly TTF returns relate to physical conditions and news coverage. |
| 06 | [01 Historical windows and Welch intervals](06%20Robustness%20and%20Statistical%20Inference/01%20Historical%20windows%20and%20Welch%20intervals.ipynb) | Checks how unusual the eight-session moves were and calculates Welch intervals for TTF and the TTF–Henry Hub gap. |
| 06 | [02 TTF contract sensitivity](06%20Robustness%20and%20Statistical%20Inference/02%20TTF%20contract%20sensitivity.ipynb) | Checks how switching from the March to the April TTF contract affects the estimates. |
| 07 | [01 Forecast inputs](07%20Mean%20Forecasting%20and%20Machine%20Learning/01%20Forecast%20inputs.ipynb) | Matches each forecast date to earlier returns, physical indicators and news coverage. |
| 07 | [02 Mean models](07%20Mean%20Forecasting%20and%20Machine%20Learning/02%20Mean%20models.ipynb) | Forecasts the next TTF return with OLS, Elastic Net and Random Forest. |
| 07 | [03 Mean forecast evaluation](07%20Mean%20Forecasting%20and%20Machine%20Learning/03%20Mean%20forecast%20evaluation.ipynb) | Compares model accuracy with forecasts based on the historical mean or a zero return. |
| 08 | [01 Quantile models](08%20Quantile%20Forecasting/01%20Quantile%20models.ipynb) | Estimates the 10th, 50th and 90th percentiles of the next TTF return. |
| 08 | [02 Quantile and interval evaluation](08%20Quantile%20Forecasting/02%20Quantile%20and%20interval%20evaluation.ipynb) | Measures quantile losses, interval scores and the share of returns inside the 80% prediction intervals. |

## Optional data imports (folder 00)

You can skip this folder unless you want to collect the raw data yourself. For live downloads, notebooks **02** and **03** read their keys from environment variables, while **04** uses your Copernicus account.

| Notebook or query | What it does | What you need |
| --- | --- | --- |
| [01 Futures prices](00%20Data%20Imports/01%20Futures%20prices.ipynb) | Collects daily closing prices from Yahoo Finance and TradingView for six futures markets. | Saved workbooks or `yfinance` and `tvDatafeed` |
| [02 Gas storage and LNG](00%20Data%20Imports/02%20Gas%20storage%20and%20LNG.ipynb) | Combines EU gas storage levels with LNG send-out and terminal capacity. | AGSI storage CSV and either saved ALSI records or `GIE_API_KEY` for downloads |
| [03 Wind and hydropower](00%20Data%20Imports/03%20Wind%20and%20hydropower.ipynb) | Converts wind and hydropower readings into daily generation totals. | Saved ENTSO-E files or `ENTSOE_TOKEN` for downloads |
| [04 Heating degree days](00%20Data%20Imports/04%20Heating%20degree%20days.ipynb) | Calculates population-weighted heating degree days for the EU and UK. | GISCO boundaries and either saved ERA5 files or a Copernicus CDS API key configured for `cdsapi` |
| [05a GDELT all media.sql](00%20Data%20Imports/05a%20GDELT%20all%20media.sql) | Counts total and conflict-related articles each day across eligible GDELT sources. | Google BigQuery access |
| [05b GDELT newspaper panel.sql](00%20Data%20Imports/05b%20GDELT%20newspaper%20panel.sql) | Counts total and conflict-related articles by day for 12 newspapers. | Google BigQuery access |
| [06 Conflict news](00%20Data%20Imports/06%20Conflict%20news.ipynb) | Converts the two BigQuery exports into daily and weekly shares of conflict coverage. | CSV exports from 05a and 05b |
| [07 CME settlements and calendars](00%20Data%20Imports/07%20CME%20settlements%20and%20calendars.ipynb) | Extracts TTF settlement prices for the March and April 2022 contracts and identifies exchange holidays. | CME SPAN and Globex archives |

For the news series, run **05a** and **05b** in BigQuery, then export both results as CSV files before running **06**. The first cells of **06** give the filenames and the default folder (`Data/GDELT` beside the repository).

## How to reproduce the results

Install the analysis packages and launch JupyterLab from the repository folder.

```bash
python -m pip install jupyterlab numpy pandas openpyxl matplotlib scipy statsmodels scikit-learn threadpoolctl
jupyter lab
```

Run the cells in each notebook from top to bottom.

1. **Explore the data.** Start with the three notebooks in folder **01**, in numerical order.
2. **Reproduce the estimates.** Work through folders **02–06** in order for the event study, market comparisons, regressions and robustness checks. Each notebook also runs independently.
3. **Check the forecast sample.** Run **07/01 Forecast inputs** to see how the 898 evaluation dates were selected.
4. **Score the published forecasts.** Open **07/03 Mean forecast evaluation** and **08/02 Quantile and interval evaluation** in fresh kernels and run all cells.

To **refit the models**, run **07/02 → 07/03** for mean forecasts and **08/01 → 08/02** for quantiles. Use the same Jupyter kernel within each pair so the evaluation notebook can read the forecasts you just fitted. Refitting can take several hours.
