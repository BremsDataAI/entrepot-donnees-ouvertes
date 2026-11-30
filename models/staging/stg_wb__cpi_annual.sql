WITH source AS (
    SELECT * FROM {{ source('raw', 'wb_cpi_annual') }}
    WHERE "Country Name" = 'Senegal'
),

pivote AS (
  UNPIVOT source
  ON COLUMNS(* EXCLUDE (
    "Country Name",
    "Country Code",
    "Indicator Name",
    "Indicator Code",
    charge_le
  ))
  INTO NAME annee VALUE valeur
),

renomme AS (
  SELECT
    charge_le                AS charge_le,
    "Country Name"           AS pays,
    "Indicator Name"         AS indicateur,
    cast(annee AS integer)   AS annee,
    cast(valeur AS double)   AS valeur
  FROM pivote
  WHERE cast(annee AS integer) >= 2000
),

avec_date AS (
  SELECT
    d.date_key,
    r.*
  FROM renomme r
  JOIN {{ ref('dim_date') }} d ON d.date = MAKE_DATE(r.annee, 1, 1)
)

SELECT * FROM avec_date