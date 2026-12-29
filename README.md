# The Russian Invasion of Ukraine and European Energy Futures Prices
*Event-Study Evidence from Gas and Oil Markets, 2018–2024*

The master’s thesis looks at how gas and oil futures responded to Russia’s invasion of Ukraine. I compare returns across six markets over the first eight trading sessions, from 24 February to 7 March 2022.

For Dutch TTF gas futures, I also examine how returns relate to physical conditions and the conflict-news share. I then ask whether the same information helps predict the next session’s return or its range.

The analysis notebooks in folders 02–09 load data directly from Azure Blob Storage. The data include the [TTF contract prices](https://masterthesisdata2026.blob.core.windows.net/thesis-data/ttf_cme_settlements_mar_apr_2022.csv), [mean forecasts](https://masterthesisdata2026.blob.core.windows.net/thesis-data/ttf_mean_forecasts_2021_2024.csv) and [quantile forecasts](https://masterthesisdata2026.blob.core.windows.net/thesis-data/ttf_quantile_forecasts_2021_2024.csv) shown in the [thesis data app](https://energy-futures-data-app.vercel.app/). No separate downloads or changes to file paths are needed for these notebooks.

## Data imports (folder 01)

| Notebook or query | What it does |
| --- | --- |
| [01 Futures prices](01%20Data%20Imports/01%20Futures%20prices.ipynb) | Collects daily closing prices for six futures markets from Yahoo Finance and TradingView. |
| [02 Gas storage and LNG](01%20Data%20Imports/02%20Gas%20storage%20and%20LNG.ipynb) | Combines EU gas storage levels with data on LNG send-out and terminal capacity. |
| [03 Wind and hydropower](01%20Data%20Imports/03%20Wind%20and%20hydropower.ipynb) | Converts wind and hydropower readings into daily generation totals. |
| [04 Heating degree days](01%20Data%20Imports/04%20Heating%20degree%20days.ipynb) | Calculates population-weighted heating degree days for the EU and UK. |
| [05a GDELT conflict news indicator.sql](01%20Data%20Imports/05a%20GDELT%20conflict%20news%20indicator.sql) | Counts distinct news URLs recorded each day and identifies how many match the conflict filter. |
| [06 Conflict news indicator](01%20Data%20Imports/06%20Conflict%20news.ipynb) | Calculates daily and weekly conflict-news shares across all eligible GDELT sources. |
| [07 CME settlements and calendars](01%20Data%20Imports/07%20CME%20settlements%20and%20calendars.ipynb) | Extracts settlement prices for the March and April 2022 TTF contracts and identifies exchange holidays. |

## Analysis notebooks

| Folder | Notebook | What it does |
| --- | --- | --- |
| 02 | [01 Prices and physical data](02%20EDAs/01%20Prices%20and%20physical%20data.ipynb) | Matches returns across markets and pairs daily TTF returns with physical indicators. |
| 02 | [02 Markets and physical indicators](02%20EDAs/02%20Markets%20and%20physical%20indicators.ipynb) | Plots prices, return variability and seasonal patterns in the physical indicators. |
| 02 | [03 Conflict news indicator](02%20EDAs/03%20Conflict%20news.ipynb) | Plots daily and weekly values of the conflict news indicator. |
| 03 | [01 Abnormal returns and event windows](03%20Event%20Study/01%20Abnormal%20returns%20and%20event%20windows.ipynb) | Estimates abnormal returns over several event windows around the invasion. |
| 04 | [01 Matched gas and oil returns](04%20Benchmark-Adjusted%20Return%20Analysis/01%20Matched%20gas%20and%20oil%20returns.ipynb) | Compares gas and oil returns over matched trading intervals before and after adjusting for historical differences. |
| 05 | [01 Daily return gaps](05%20Difference-in-Differences%20%28DiD%29/01%20Daily%20return%20gaps.ipynb) | Compares average daily return gaps before and after the invasion for four market pairs. |
| 06 | [01 TTF regressions](06%20OLS/01%20TTF%20regressions.ipynb) | Estimates how daily and weekly TTF returns relate to physical conditions and the conflict-news share. Compares current and lagged heating requirements on the same 135 weeks. |
| 07 | [01 H1 and H2 robustness checks](07%20Robustness%20and%20Statistical%20Inference/01%20H1%20and%20H2%20robustness%20checks.ipynb) | Checks how unusual the TTF return and the TTF–Henry Hub gap were and whether the results change with the benchmark or end date. |
| 07 | [02 TTF contract sensitivity](07%20Robustness%20and%20Statistical%20Inference/02%20TTF%20contract%20sensitivity.ipynb) | Checks how the switch from the March to the April TTF contract affects the estimates. |
| 08 | [01 Forecast inputs](08%20Mean%20Forecasting%20and%20Machine%20Learning/01%20Forecast%20inputs.ipynb) | Matches each forecast date to earlier returns, physical indicators and the conflict-news share. |
| 08 | [02 Mean models](08%20Mean%20Forecasting%20and%20Machine%20Learning/02%20Mean%20models.ipynb) | Uses OLS, Elastic Net and Random Forest to forecast the next TTF return. |
| 08 | [03 Mean forecast evaluation](08%20Mean%20Forecasting%20and%20Machine%20Learning/03%20Mean%20forecast%20evaluation.ipynb) | Checks whether the models beat forecasts based on the historical mean or a zero return. |
| 09 | [01 Quantile models](09%20Quantile%20Forecasting/01%20Quantile%20models.ipynb) | Gives low, middle and high forecasts for the next TTF return (10th, 50th and 90th percentiles). |
| 09 | [02 Quantile and interval evaluation](09%20Quantile%20Forecasting/02%20Quantile%20and%20interval%20evaluation.ipynb) | Evaluates forecast accuracy and checks how often actual returns fall within the predicted range. |

## How to reproduce the results

The forecast notebooks in folders `08` and `09` ran on Google Cloud Platform (GCP) because fitting the forecasting models takes several hours. However, the other notebooks ran locally.

Run the cells in each notebook from top to bottom.

1. **Data imports.** Skip folder `01` unless you want to import the data again.
2. **Analysis.** Run the notebooks in folders `02` to `07` in numerical order.
3. **Forecasts.** Run `08/01` to check the inputs. For the mean forecasts, run `08/02` followed by `08/03`. For the quantile forecasts, run `09/01` followed by `09/02`.
