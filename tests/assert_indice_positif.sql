-- L'indice des prix ne peut pas être nul ou négatif
SELECT date, valeur
FROM {{ ref('stg_ansd__ihpc') }}
WHERE valeur <= 0