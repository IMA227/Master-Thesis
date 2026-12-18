-- Calculate the daily share of conflict news by newspaper
DECLARE start_date DATE DEFAULT DATE '2018-01-01';
DECLARE end_date_exclusive DATE DEFAULT DATE '2025-01-01';

WITH
panel AS (
  SELECT domain, outlet
  FROM UNNEST([
    STRUCT('welt.de' AS domain, 'Die Welt' AS outlet),
    STRUCT('handelsblatt.com', 'Handelsblatt'),
    STRUCT('faz.net', 'Frankfurter Allgemeine Zeitung'),
    STRUCT('lefigaro.fr', 'Le Figaro'),
    STRUCT('lemonde.fr', 'Le Monde'),
    STRUCT('corriere.it', 'Corriere della Sera'),
    STRUCT('lastampa.it', 'La Stampa'),
    STRUCT('elpais.com', 'El País'),
    STRUCT('elmundo.es', 'El Mundo'),
    STRUCT('nrc.nl', 'NRC Handelsblad'),
    STRUCT('thetimes.co.uk', 'The Times of London'),
    STRUCT('thetimes.com', 'The Times of London'),
    STRUCT('ft.com', 'Financial Times')
  ])
),
calendar AS (
  SELECT day
  FROM UNNEST(
    GENERATE_DATE_ARRAY(start_date, DATE_SUB(end_date_exclusive, INTERVAL 1 DAY))
  ) AS day
),
source_rows AS (
  SELECT
    SAFE.PARSE_DATE('%Y%m%d', SUBSTR(CAST(g.DATE AS STRING), 1, 8)) AS day,
    TRIM(g.DocumentIdentifier) AS url,
    g.Themes AS themes,
    g.Locations AS locations
  FROM `gdelt-bq.gdeltv2.gkg_partitioned` AS g
  WHERE
    _PARTITIONTIME >= TIMESTAMP(start_date)
    AND _PARTITIONTIME < TIMESTAMP(end_date_exclusive)
    AND g.DATE >= CAST(CONCAT(FORMAT_DATE('%Y%m%d', start_date), '000000') AS INT64)
    AND g.DATE < CAST(CONCAT(FORMAT_DATE('%Y%m%d', end_date_exclusive), '000000') AS INT64)
    AND g.SourceCollectionIdentifier = 1
    AND g.DocumentIdentifier IS NOT NULL
),
hosted AS (
  SELECT day, url, themes, locations,
         LOWER(RTRIM(NET.HOST(url), '.')) AS host
  FROM source_rows
  WHERE
    REGEXP_CONTAINS(url, r'(?i)^https?://')
    AND NOT REGEXP_CONTAINS(url, r'(?i)^https?://[^/?#]*@')
),
-- Match each URL to its newspaper
panel_rows AS (
  SELECT h.day, p.outlet, h.url, h.themes, h.locations
  FROM hosted AS h
  JOIN panel AS p
    ON h.host = p.domain OR ENDS_WITH(h.host, CONCAT('.', p.domain))
  WHERE NOT EXISTS (
    SELECT 1
    FROM UNNEST(['cincodias.elpais.com', 'leparticulier.lefigaro.fr']) AS excluded
    WHERE h.host = excluded OR ENDS_WITH(h.host, CONCAT('.', excluded))
  )
),
-- Check for a conflict theme and both country codes
classified_records AS (
  SELECT
    day, outlet, url,
    (
      REGEXP_CONTAINS(
        COALESCE(themes, ''),
        r'(^|;)(ARMEDCONFLICT|SLFID_MILITARY_BUILDUP|CEASEFIRE)(;|$)'
      )
      AND EXISTS (
        SELECT 1 FROM UNNEST(SPLIT(COALESCE(locations, ''), ';')) AS place
        WHERE SPLIT(place, '#')[SAFE_OFFSET(2)] = 'RS'
      )
      AND EXISTS (
        SELECT 1 FROM UNNEST(SPLIT(COALESCE(locations, ''), ';')) AS place
        WHERE SPLIT(place, '#')[SAFE_OFFSET(2)] = 'UP'
      )
    ) AS matches_conflict
  FROM panel_rows
),
-- Count each URL once per day
unique_daily_urls AS (
  SELECT day, outlet, url, LOGICAL_OR(matches_conflict) AS matches_conflict
  FROM classified_records
  GROUP BY day, outlet, url
),
daily_outlet_counts AS (
  SELECT day, outlet,
         COUNTIF(matches_conflict) AS conflict_docs,
         COUNT(*) AS all_gkg_docs
  FROM unique_daily_urls
  GROUP BY day, outlet
),
outlets AS (
  SELECT DISTINCT outlet FROM panel
),
-- Keep days with no reports
calendar_counts AS (
  SELECT
    c.day AS date,
    o.outlet,
    COALESCE(a.conflict_docs, 0) AS conflict_docs,
    COALESCE(a.all_gkg_docs, 0) AS all_gkg_docs
  FROM calendar AS c
  CROSS JOIN outlets AS o
  LEFT JOIN daily_outlet_counts AS a ON a.day = c.day AND a.outlet = o.outlet
)
SELECT
  date,
  outlet,
  conflict_docs,
  all_gkg_docs,
  100.0 * SAFE_DIVIDE(conflict_docs, all_gkg_docs) AS conflict_news_share_pct,
  IF(all_gkg_docs > 0, 'observed', 'no_outlet_observations') AS status
FROM calendar_counts
ORDER BY date, outlet;
