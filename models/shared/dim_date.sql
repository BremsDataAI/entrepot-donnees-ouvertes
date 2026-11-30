WITH dates AS (
  SELECT DATE '2000-01-01' + INTERVAL (row_number() OVER ()) DAY AS date
  FROM GENERATE_SERIES(1, 10958)  -- ~30 ans
)

SELECT
  CAST(REPLACE(strftime(date, '%Y%m%d'), '-', '') AS INTEGER) AS date_key,
  date,
  EXTRACT(YEAR FROM date) AS annee,
  strftime(date, '%B') AS mois,
  EXTRACT(MONTH FROM date) AS num_mois,
  CASE WHEN EXTRACT(MONTH FROM date) BETWEEN 7 AND 10 THEN 'soudure'
       ELSE 'hors_soudure' END AS soudure
FROM dates