-- Aucune ligne de staging ne doit avoir une date_key nulle après le JOIN avec dim_date
SELECT 'stg_pam__prix' AS source, date_key
FROM {{ ref('stg_pam__prix') }}
WHERE date_key IS NULL

UNION ALL

SELECT 'stg_ansd__ihpc' AS source, date_key
FROM {{ ref('stg_ansd__ihpc') }}
WHERE date_key IS NULL

UNION ALL

SELECT 'stg_wb__cpi_annual' AS source, date_key
FROM {{ ref('stg_wb__cpi_annual') }}
WHERE date_key IS NULL