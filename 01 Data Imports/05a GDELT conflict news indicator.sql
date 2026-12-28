-- Calculate the daily conflict-news share across eligible GDELT sources
DECLARE start_date DATE DEFAULT DATE '2018-01-01';
DECLARE end_date_exclusive DATE DEFAULT DATE '2025-01-01';

WITH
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
eligible_urls AS (
  SELECT day, url, themes, locations
  FROM source_rows
  WHERE
    REGEXP_CONTAINS(url, r'(?i)^https?://')
    AND NOT REGEXP_CONTAINS(url, r'(?i)^https?://[^/?#]*@')
    AND NULLIF(RTRIM(NET.HOST(url), '.'), '') IS NOT NULL
),
-- Check for a conflict theme and both country codes
classified_records AS (
  SELECT
    day, url,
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
  FROM eligible_urls
),
-- Count each URL once per day
unique_daily_urls AS (
  SELECT day, url, LOGICAL_OR(matches_conflict) AS matches_conflict
  FROM classified_records
  GROUP BY day, url
),
daily_counts AS (
  SELECT day,
         COUNTIF(matches_conflict) AS conflict_docs,
         COUNT(*) AS all_gkg_docs
  FROM unique_daily_urls
  GROUP BY day
),
-- Keep days with no reports
calendar_counts AS (
  SELECT
    c.day AS date,
    COALESCE(a.conflict_docs, 0) AS conflict_docs,
    COALESCE(a.all_gkg_docs, 0) AS all_gkg_docs
  FROM calendar AS c
  LEFT JOIN daily_counts AS a ON a.day = c.day
)
SELECT
  date,
  conflict_docs,
  all_gkg_docs,
  100.0 * SAFE_DIVIDE(conflict_docs, all_gkg_docs) AS conflict_news_share_pct,
  IF(all_gkg_docs > 0, 'observed', 'no_web_observations') AS status
FROM calendar_counts
ORDER BY date;
