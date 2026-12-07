# Résultats descriptifs et limites

## Champ de l'étude

L'étude porte sur l'incidence **hospitalière** des accidents vasculaires cérébraux (AVC) chez les adultes en France. Deux jeux de données de Santé publique France sont utilisés :

- les données annuelles par département, tranche d'âge, sexe et type d'AVC, de 2012 à 2023 ;
- les **taux départementaux standardisés** d'incidence hospitalière, correspondant à la moyenne 2021-2023.

Les taux sont exprimés pour **100 000 habitants**. Il faut distinguer les taux annuels propres à un groupe et les taux standardisés publiés pour comparer les territoires.

## Différences territoriales, 2021-2023

Le fichier des taux standardisés fournit des valeurs pour **100 départements** : 96 en métropole et quatre départements d'outre-mer. Mayotte (976) ne possède pas de valeur dans ce fichier ; l'absence de donnée n'est pas assimilée à un taux nul.

| Indicateur | Taux pour 100 000 habitants |
| --- | ---: |
| Premier quartile des départements | 215,67 |
| Médiane des départements | 224,43 |
| Troisième quartile des départements | 237,93 |
| Minimum : Haute-Corse (2B) | 187,41 |
| Maximum : La Réunion (974) | 383,76 |

La distribution et la carte mettent en évidence des différences entre départements. Ces chiffres décrivent la situation observée, sans en expliquer les causes. **La médiane est calculée sur les 100 départements avec le même poids pour chacun : ce n'est pas un taux national.**

Les résultats peuvent être vérifiés dans le [workflow du 6 décembre 2026](https://github.com/KYoussefAI/santescope/actions/runs/47589144841), qui exécute les scripts sur les fichiers officiels et conserve les tableaux et figures.

## Comparaisons selon l'âge, le sexe et le type d'AVC

Pour 2023, **20 groupes** sont étudiés séparément : cinq tranches d'âge adultes, deux sexes et deux types d'AVC (ischémique et hémorragique).

Pour chaque groupe, les statistiques portent sur les taux des départements disponibles. Le nombre de départements peut varier d'un groupe à l'autre. Les graphiques présentent les **médianes départementales**, et non une incidence nationale par âge ou par sexe.

L'étude annuelle réalisée pour le **Nord (59)** comporte **72 observations** de 2015 à 2023 : deux tranches d'âge (65-74 et 75-84 ans), deux sexes et deux types d'AVC. Les huit séries sont conservées distinctes. Ce département illustre une lecture des évolutions dans le temps ; il n'est pas considéré comme représentatif de l'ensemble de la France.

## Limites et précautions

- **Champ hospitalier :** les indicateurs portent sur les AVC pris en charge à l'hôpital. Ils ne décrivent pas l'ensemble des AVC survenant dans la population ni nécessairement les premiers AVC de chaque personne.
- **Groupes incomplets :** des combinaisons d'âge, de sexe, de type et de département peuvent manquer. Leur absence ne signifie pas qu'aucun événement n'a eu lieu. Les effectifs faibles doivent être interprétés avec prudence.
- **Indicateurs différents :** les taux standardisés de 2021-2023 ne sont pas interchangeables avec les taux annuels de 2023 par âge, sexe et type d'AVC. Les taux et les populations ne sont pas additionnés entre les types d'AVC.
- **Couverture géographique :** Mayotte ne dispose pas d'un taux standardisé dans l'export retenu. Les encarts d'outre-mer sur la carte ne sont pas représentés à la même échelle que la métropole.
- **Interprétation :** la répartition géographique ne permet pas d'attribuer les écarts observés à l'environnement, au mode de vie, à l'accès aux soins ou à d'autres facteurs. Aucune conclusion causale ni test de significativité n'est proposé.
- **Reproductibilité :** les scripts téléchargent les fichiers officiels au moment de leur exécution. Une modification ultérieure des données par la source peut modifier les résultats ; les chiffres de ce document doivent alors être revérifiés.

## Fichiers à consulter

Les résultats sont produits avec les scripts suivants :

- `scripts/05_statistiques.R` et `scripts/06_graphiques.R` : description par âge, sexe et type d'AVC en 2023 ;
- `scripts/07_taux_standardises.R`, `scripts/09_carte.py` et `scripts/11_repartition.R` : description territoriale des taux standardisés ;
- `scripts/10_evolution.R` : exemple d'évolution dans le Nord ;
- `scripts/12_bilan.R` : contrôle des chiffres principaux de ce document.

Les fichiers sources proviennent de [Santé publique France](https://odisse.santepubliquefrance.fr/) et les limites départementales du [référentiel 2024](https://www.data.gouv.fr/datasets/departements-administratifs-au-1er-janvier-2024).

Ce travail est une étude descriptive et ne constitue pas un outil clinique.
