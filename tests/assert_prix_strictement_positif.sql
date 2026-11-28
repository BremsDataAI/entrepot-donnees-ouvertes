-- Un prix de marché nul ou négatif est une erreur de saisie
SELECT date_releve, marche, produit, prix
FROM {{ ref('stg_pam__prix') }}
WHERE prix <= 0