WITH dates AS (
  SELECT DATE '2000-01-01' + INTERVAL (row_number() OVER ()) DAY AS date
  FROM GENERATE_SERIES(1, 10958)  -- ~30 ans
)

SELECT
  CAST(REPLACE(TO_VARCHAR(date, 'yyyyMMdd'), '-', '') AS INT) AS date_key,
  date,
  EXTRACT(YEAR FROM date) AS annee,
  TO_VARCHAR(date, 'MMMM') AS mois,  -- nom complet en français
  EXTRACT(MONTH FROM date) AS num_mois,
  CASE WHEN EXTRACT(MONTH FROM date) BETWEEN 7 AND 10 THEN 'soudure'
       ELSE 'hors_soudure' END AS soudure
FROM dates