WITH source AS (
    SELECT * FROM {{ source('raw', 'ansd_ihpc') }}
),

renomme AS (
  SELECT 
    charge_le                                AS charge_le,
    indicateurs                              AS indice,
    cast(
        strptime(replace("Date", 'M', '-'), '%Y-%m')
        AS date
    )                                        AS date,
    cast(Value AS double)                    AS valeur
   FROM source
),

avec_date AS (
  SELECT
    d.date_key,
    r.*
  FROM renomme r
  JOIN {{ ref('dim_date') }} d ON r.date = d.date
)

SELECT * FROM avec_date