# Liste des modèles pour chaque source
---

## Dimensions conformes

Les dimensions conformes sont partagées entre plusieurs sources.
Elles permettent de croiser les faits de différentes sources sur les mêmes attributs.

### dim_date

Utilisée par les trois sources (PAM, ANSD, World Bank).

- **Grain** : une ligne par date (jour)
- **Période couverte** : 2000-01-01 à 2026-12-31
- **Attributs** :
  - `date` (clé) : date au format YYYY-MM-DD
  - `annee` : année (ex: 2024)
  - `mois` : nom du mois (ex: janvier)
  - `num_mois` : position du mois dans l'année (1 à 12)
  - `soudure` : période de soudure (juin-septembre) ou hors_soudure




## Analyse de la table des prix du PAM
---

Méthodologie : choisir une mesure, déclarer le grain, identifier les dimensions, identifier les faits. 

## 1. Choisir une mesure
---
La mesure est le prix relevé d'un produit

## 2. Déclarer le grain 
---
Le grain représente ce qu'est une ligne de la table de fait. 
Nous définissons ici le grain comme : *le prix d'un produit, dans une unité, pour un type (détail ou gros), dans un marché, sur un mois.*

La requête sql permettant de vérifier que le grain choisi est correct, c'est à dire qu'il ne contient pas de doublons et ne mélange pas plusieurs grain est la suivante : 
```sql
SELECT price, commodity, unit, pricetype, market, date, count(*) AS n
FROM pam_prices
GROUP BY all
HAVING count(*) > 1;
```

## 3. Identification des faits, des dimensions et de leurs attributs
---
Cette partie concerne l'identification des tables de faits, des tables de dimensions ainsi que leurs attributs.
- Identification des faits
  * fct_prix (le prix d'un produit) : price, usdprice
- Identification des dimensions 
  * dim_product (produit) : commodity, commodity_id, category, unit
  * dim_market (marche) : market, market_id, admin1, admin2, latitude, longitude
  * dim_date (date) : date
- *Cas particulier* : attributs du relevé
Les attributs 'priceflag', 'pricetype', et 'currency' sont des attributs du relevé. Ils peuvent être rattachés à la table de faits. 

### 4. Modélisation dimensionnelle

Le schéma suivant représente le modèle en étoile retenu.
Il présente la table de faits centrale et les dimensions qui permettent d'analyser les observations.
```mermaid

erDiagram
    DIM_PRODUCT ||--o{ FCT_PRIX : "concerne"
    DIM_MARKET ||--o{ FCT_PRIX : "est releve sur"
    DIM_DATE ||--o{ FCT_PRIX : "est releve a"

    DIM_PRODUCT {
        int product_key PK
        string commodity
        string commodity_id
        string category
        string unit
    }

    DIM_MARKET {
        int market_key PK
        string market
        string market_id
        string admin1
        string admin2
        float latitude
        float longitude
    }

    DIM_DATE {
        int date_key PK
        date    date
        string  mois
        int     annee
        int     num_mois
        string  soudure   
    }

    FCT_PRIX {
        int product_key FK
        int market_key FK
        int date_key FK
        float price
        float usdprice
        string priceflag
        string pricetype
        string currency
    }
```



## Analyse de la table de l'IHPC (Indice Harmonisé des Prix à la Consommation) de l'ANSD
---

Méthodologie : choisir une mesure, déclarer le grain, identifier les dimensions, identifier les faits.

## 1. Choisir une mesure
---
La mesure est la valeur de l'indice des prix calculé pour les produits alimentaires.

## 2. Déclarer le grain
---
Le grain dit exactement ce qu'est une ligne de la table de fait. 
Nous définissons le grain ici comme : la valeur de l'indice des produits alimentaires sur un mois. 

La requête SQL permettant de vérifier que le grain choisi est correct, donc qu'il n'y a pas de doublons et pas de mélange de plusieurs grains est la suivante : 
```sql
SELECT indicateurs, Unit, Date, Value, count(*) AS N
FROM ansd_ihpc
GROUP BY all
HAVING count(*) > 1
ORDER BY count(*) DESC;
```

## 3. Identification des faits, des dimensions et de leurs attributs
---
Cette partie concerne l'identification des tables de faits, des tables de dimensions ainsi que leurs attributs.
- Identification des faits
  * fct_indice (la valeur de l'indice des produits alimentaires) : Value
- Identification des dimensions
  * dim_date (date) : Date

### 4. Modélisation dimensionnelle

Le schéma suivant représente le modèle en étoile retenu.
Il présente la table de faits centrale et les dimensions qui permettent d'analyser les observations.
```mermaid

erDiagram
    DIM_DATE ||--o{ FCT_INDICE : "correspond a"

    DIM_DATE {
        int date_key PK
        date date
        int annee
        int mois
    }

    FCT_INDICE {
        int date_key FK
        float valeur
    }
```


## Analyse de la table de l'inflation des prix à la consommation (Inflation, Consumer Prices) de la Banque Mondiale
---

Méthodologie : choisir une mesure, déclarer le grain, identifier les dimensions, identifier les faits.

## 1. Choisir une mesure
---
La mesure est la valeur d'un indicateur.

## 2. Déclarer le grain
---
Le grain dit exactement ce que représente une ligne.
Nous définissons le grain ici comme : la valeur du taux d'inflation des prix à la consommation pour un pays, sur une année.

La requête SQL permettant de vérifier que le grain choisi est correct, c'est-à-dire qu'il n'y a pas de doublon ou que plusieurs grains n'ont pas été mélangés est la suivante : 
```sql
SELECT "Country Name", "Indicator Name", Value, count(*) AS N
FROM wb_cpi_annual
GROUP BY ALL
HAVING count(*) > 1
ORDER BY count(*) DESC;
```

Aucun doublon n'a été retourné. 

## 3. Identification des faits, des dimensions et de leurs attributs
---
Cette partie concerne l'identification des tables de faits, des tables de dimensions ainsi que leurs attributs.
- Identification des faits
* fct_inflation (la valeur de l'inflation) : Value
- Identification des dimensions
* dim_indicator (indicateur) : Indicator Name, Indicator Code
* dim_country (pays) : Country Name, Country Code
* dim_date (année) : Year 

### 4. Modélisation dimensionnelle

Le schéma suivant représente le modèle en étoile retenu.
Il présente la table de faits centrale et les dimensions qui permettent d'analyser les observations.
```mermaid

erDiagram
    DIM_DATE ||--o{ FCT_INFLATION : "correspond a"
    DIM_INDICATEUR ||--o{ FCT_INFLATION : "identifie"
    DIM_COUNTRY ||--o{ FCT_INFLATION : "appartient a"

    DIM_DATE {
        int date_key PK
        date date
        int annee
    }

    DIM_INDICATEUR {
        int indicateur_key PK
        string indicateur_name
        string indicateur_code
    }

    DIM_COUNTRY {
        int country_key PK
        string country_name
        string country_code
    }

    FCT_INFLATION {
        int date_key FK
        int indicateur_key FK
        int country_key FK
        float valeur
    }
```




## Synthèse du modèle en étoile
---

Cette section présente la vue globale du modèle dimensionnel, en montrant comment les trois sources de données (PAM, ANSD, Banque Mondiale) sont articulées autour de dimensions conformées partagées.

Un modèle en étoile repose sur l'idée de dimensions conformées : des tables de dimension uniques qui servent de point d'entrée commun à plusieurs tables de faits. Dans notre cas, `dim_date` est la dimension conformed qui relie les trois sources. Cela permet d'interroger les prix alimentaires, les indices IHPC et les taux d'inflation dans une même requête, en les alignant temporellement.

### Dimensions conformées

Les dimensions conformées sont des tables de dimension uniques, utilisées par plusieurs sources :

| Dimension | Description | Utilisée par |
|-----------|-------------|--------------|
| `dim_date` | Calendrier complet avec attributs temporels et saisonniers (soudure) | PAM, ANSD, WB |

Les autres dimensions sont spécifiques à une source :

| Dimension | Source | Description |
|-----------|--------|-------------|
| `dim_product` | PAM | Produits alimentaires |
| `dim_market` | PAM | Marchés géographiques |
| `dim_indicator` | WB | Indicateurs statistiques |
| `dim_country` | WB | Pays |

*Note : ANSD ne possède pas de dimension propre au-delà de `dim_date`, l'indice IHPC est mesuré au niveau national.*

### Schéma unifié

Le schéma ci-dessous représente la vue d'ensemble du modèle, avec les trois tables de faits connectées à `dim_date` :

```mermaid
erDiagram
    DIM_DATE ||--o{ FCT_PRIX : "date du relevé"
    DIM_DATE ||--o{ FCT_INDICE : "date de l'indice"
    DIM_DATE ||--o{ FCT_INFLATION : "année de l'indicateur"

    DIM_DATE {
        int date_key PK
        date date
        int annee
        string mois
        int num_mois
        string soudure
    }

    FCT_PRIX {
        int product_key FK
        int market_key FK
        int date_key FK
        float price
        float usdprice
        string priceflag
        string pricetype
        string currency
    }

    FCT_INDICE {
        int date_key FK
        float valeur
    }

    FCT_INFLATION {
        int date_key FK
        int indicateur_key FK
        int country_key FK
        float valeur
    }