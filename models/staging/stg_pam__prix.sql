WITH source AS (
    SELECT * FROM {{ source('raw', 'pam_prix') }}
    WHERE date <> '#date'
),

renomme AS (
  SELECT
    charge_le             AS charge_le,
    cast(date as date)    AS date_releve,
    admin1                AS region,
    admin2                AS departement,
    market                AS marche,
    category              AS categorie,
    commodity             AS produit,
    unit                  AS unite,
    pricetype             AS type_prix,
    currency              AS devise,
    cast(price as double) AS prix
  FROM source
),

avec_date AS (
  SELECT
    d.date_key,
    r.*
  FROM renomme r
  JOIN {{ ref('dim_date') }} d ON r.date_releve = d.date
)

SELECT * FROM avec_date