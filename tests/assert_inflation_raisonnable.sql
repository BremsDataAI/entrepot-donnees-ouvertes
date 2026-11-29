-- Un taux d'inflation hors bornes [-100, 10000] % est suspect
SELECT annee, pays, valeur
FROM {{ ref('stg_wb__cpi_annual') }}
WHERE valeur < -100 OR valeur > 10000