# The Russian Invasion of Ukraine and European Energy Futures Prices
*Event-Study Evidence from Gas and Oil Markets, 2018–2024*

The analysis notebooks in folders 02–09 load data directly from Azure Blob Storage. They also fetch individual TTF contract prices and the published forecasts from the [thesis data app](https://energy-futures-data-app.vercel.app/). No separate downloads or changes to file paths are needed for these notebooks.

The master’s thesis looks at how gas and oil futures responded to Russia’s invasion of Ukraine. I compare returns across six markets over the first eight trading sessions, from 24 February to 7 March 2022.

For Dutch TTF gas futures, I also examine how returns relate to physical conditions and the conflict-news share. I then ask whether the same information helps predict the next session’s return or its range.

## Data imports (folder 01)

For live downloads, notebooks 02 and 03 read their API keys from environment variables. (These keys cannot be published here, but [GIE](https://alsi.gie.eu/account) and [ENTSO-E](https://transparencyplatform.zendesk.com/hc/en-us/articles/12845911031188-How-to-get-security-token) issue them free of charge.) Notebook 04 uses a Copernicus account.

| Notebook or query | What it does |
| --- | --- |
| [01 Futures prices](01%20Data%20Imports/01%20Futures%20prices.ipynb) | Collects daily closing prices for six futures markets from Yahoo Finance and TradingView. |
| [02 Gas storage and LNG](01%20Data%20Imports/02%20Gas%20storage%20and%20LNG.ipynb) | Combines EU gas storage levels with data on LNG send-out and terminal capacity. |
| [03 Wind and hydropower](01%20Data%20Imports/03%20Wind%20and%20hydropower.ipynb) | Converts wind and hydropower readings into daily generation totals. |
| [04 Heating degree days](01%20Data%20Imports/04%20Heating%20degree%20days.ipynb) | Calculates population-weighted heating degree days for the EU and UK. |
| [05a GDELT conflict news indicator.sql](01%20Data%20Imports/05a%20GDELT%20conflict%20news%20indicator.sql) | Counts eligible GDELT URL-days and those matching the conflict filter. |
| [06 Conflict news indicator](01%20Data%20Imports/06%20Conflict%20news.ipynb) | Calculates daily and weekly conflict-news shares across all eligible GDELT sources. |
| [07 CME settlements and calendars](01%20Data%20Imports/07%20CME%20settlements%20and%20calendars.ipynb) | Extracts settlement prices for the March and April 2022 TTF contracts and identifies exchange holidays. |

## Analysis notebooks

I grouped the exploratory work into three notebooks in [02 EDAs](02%20EDAs). The first two cover prices and physical indicators, and the third covers the conflict news indicator.

| Folder | Notebook | What it does |
| --- | --- | --- |
| 02 | [01 Prices and physical data](02%20EDAs/01%20Prices%20and%20physical%20data.ipynb) | Matches returns across markets and pairs daily TTF returns with physical indicators. |
| 02 | [02 Markets and physical indicators](02%20EDAs/02%20Markets%20and%20physical%20indicators.ipynb) | Plots prices, return variability and seasonal patterns in the physical indicators. |
| 02 | [03 Conflict news indicator](02%20EDAs/03%20Conflict%20news.ipynb) | Plots daily and weekly values of the conflict news indicator. |
| 03 | [01 Abnormal returns and event windows](03%20Event%20Study/01%20Abnormal%20returns%20and%20event%20windows.ipynb) | Estimates abnormal returns over several event windows around the invasion. |
| 04 | [01 Matched gas and oil returns](04%20Benchmark-Adjusted%20Return%20Analysis/01%20Matched%20gas%20and%20oil%20returns.ipynb) | Compares gas and oil returns over matched trading intervals before and after adjusting for historical differences. |
| 05 | [01 Daily return gaps](05%20Difference-in-Differences%20%28DiD%29/01%20Daily%20return%20gaps.ipynb) | Compares average daily return gaps before and after the invasion for four market pairs. |
| 06 | [01 TTF regressions](06%20OLS/01%20TTF%20regressions.ipynb) | Estimates how daily and weekly TTF returns relate to physical conditions and the conflict-news share. Compares current and lagged heating requirements on the same 135 weeks. |
| 07 | [01 H1 and H2 robustness checks](07%20Robustness%20and%20Statistical%20Inference/01%20H1%20and%20H2%20robustness%20checks.ipynb) | Checks the TTF response and the TTF–Henry Hub gap against earlier moves, calculates Welch intervals and compares historical means with the Bloomberg Commodity Index (BCOM). Also checks how the results change with the end date of the event window. |
| 07 | [02 TTF contract sensitivity](07%20Robustness%20and%20Statistical%20Inference/02%20TTF%20contract%20sensitivity.ipynb) | Checks how the switch from the March to the April TTF contract affects the estimates. |
| 08 | [01 Forecast inputs](08%20Mean%20Forecasting%20and%20Machine%20Learning/01%20Forecast%20inputs.ipynb) | Matches each forecast date to earlier returns, physical indicators and the conflict-news share. |
| 08 | [02 Mean models](08%20Mean%20Forecasting%20and%20Machine%20Learning/02%20Mean%20models.ipynb) | Uses OLS, Elastic Net and Random Forest to forecast the next TTF return. |
| 08 | [03 Mean forecast evaluation](08%20Mean%20Forecasting%20and%20Machine%20Learning/03%20Mean%20forecast%20evaluation.ipynb) | Checks whether the models beat forecasts based on the historical mean or a zero return. |
| 09 | [01 Quantile models](09%20Quantile%20Forecasting/01%20Quantile%20models.ipynb) | Gives low, middle and high forecasts for the next TTF return (10th, 50th and 90th percentiles). |
| 09 | [02 Quantile and interval evaluation](09%20Quantile%20Forecasting/02%20Quantile%20and%20interval%20evaluation.ipynb) | Measures quantile losses, interval scores and how often the 80% prediction intervals cover the observed return. |

## How to reproduce the results

The forecast notebooks in folders `08` and `09` ran on Google Cloud Platform (GCP) because fitting the models requires substantial CPU power and can take several hours. All other notebooks ran locally.

Run the cells in each notebook from top to bottom.

1. **Data imports (optional).** Skip folder `01` unless the source data need to be imported again.
2. **Analysis.** Run the notebooks in folders `02` to `07` in numerical order.
3. **Forecasts.** To check the inputs first, run `08/01` (optional). Then choose one of the following options.
   - **Use the published forecasts.** Run `08/03` and `09/02`, each in a fresh kernel.
   - **Generate new forecasts.** Run `08/02` followed by `08/03` for the mean forecasts, then `09/01` followed by `09/02` for the quantile forecasts. Use the same kernel for both notebooks in each pair.
