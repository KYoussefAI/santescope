# SantéScope

Analyse des données de santé publique sur les accidents vasculaires cérébraux (AVC) en France, avec R.

## Objectif

Étudier les différences d'incidence hospitalière des AVC chez les adultes, selon les départements, l'âge et le sexe.

L'analyse est descriptive : il s'agit de comprendre les données et les écarts observés, sans chercher à établir des causes.

## Sources de données

- [Santé publique France — Incidence hospitalière des AVC](https://odisse.santepubliquefrance.fr/explore/assets/accident-vasculaire-cerebral-incidence-hospitaliere-dep/)
- [Santé publique France — Taux standardisés par département](https://odisse.santepubliquefrance.fr/explore/assets/maladies-cardio-neuro-vasculaires-taux-standardises-dep/)
- [Limites administratives des départements français](https://www.data.gouv.fr/datasets/departements-administratifs-au-1er-janvier-2024)

## Travail réalisé

Le fichier annuel couvre la période 2012-2023. Les scripts permettent de :

- examiner les colonnes, les années et les catégories présentes ;
- vérifier les taux d'incidence à partir des hospitalisations et des populations, ainsi que les doublons ;
- conserver les données des adultes (18 ans et plus) ;
- calculer les statistiques descriptives des taux départementaux en 2023, par tranche d'âge, sexe et type d'AVC ;
- tracer deux graphiques comparant les médianes départementales selon l'âge et le sexe, pour les AVC ischémiques et hémorragiques ;
- extraire les taux d'incidence standardisés par département pour la période 2021-2023 ;
- contrôler la correspondance entre les codes des départements et ceux du fond de carte de 2024 ;
- représenter les taux standardisés sur une carte, avec des encarts pour les départements d'outre-mer ;
- examiner l'évolution annuelle de l'incidence dans le Nord (2015-2023), séparément selon l'âge, le sexe et le type d'AVC ;
- classer les départements selon leur taux standardisé et représenter la distribution des taux pour 2021-2023 ;
- vérifier les principaux résultats descriptifs et préciser leurs limites d'interprétation.

La carte conserve Mayotte en données indisponibles, sans lui attribuer de taux. Le Nord est utilisé comme exemple local pour l'étude des évolutions, sans prétendre représenter l'ensemble du pays.

## Rapport final

Le rapport est rédigé en LaTeX dans [`rapport/rapport.tex`](rapport/rapport.tex).
Il rassemble les résultats et les six figures de l'étude dans un seul document.
Le PDF compilé est disponible dans les fichiers joints de [GitHub Actions](https://github.com/KYoussefAI/santescope/actions), sous le nom `rapport-santescope`.

## Résultats et interprétation

Les principaux chiffres, les comparaisons réalisées et leurs limites sont présentés dans [Résultats descriptifs et limites](docs/resultats_et_limites.md). Les valeurs du bilan sont contrôlées par `scripts/12_bilan.R`.

## Exécution

Les analyses utilisent R (sans bibliothèque supplémentaire pour les scripts actuels). Le contrôle géographique utilise Python 3 et sa bibliothèque standard. La carte nécessite `matplotlib` (version 3.10.7) et le rapport nécessite `pdflatex` avec les extensions courantes de LaTeX. Installer matplotlib avant l'exécution de `09_carte.py`.

Télécharger le [fichier CSV annuel de Santé publique France](https://odisse.santepubliquefrance.fr/api/explore/v2.1/catalog/datasets/accident-vasculaire-cerebral-incidence-hospitaliere-dep/exports/csv?lang=fr&use_labels=false) et l'enregistrer sous `data/avc_annual.csv`.

Télécharger également le [CSV des taux standardisés départementaux](https://odisse.santepubliquefrance.fr/api/explore/v2.1/catalog/datasets/maladies-cardio-neuro-vasculaires-taux-standardises-dep/exports/csv?lang=fr&use_labels=false) sous le nom `data/taux_standardises_dep.csv`.

Depuis le dossier du projet, exécuter dans cet ordre :

```bash
Rscript scripts/01_exploration.R
Rscript scripts/02_variables.R
Rscript scripts/03_verification_taux.R
Rscript scripts/04_preparation.R
Rscript scripts/05_statistiques.R
Rscript scripts/06_graphiques.R
Rscript scripts/07_taux_standardises.R
Rscript scripts/10_evolution.R
Rscript scripts/11_repartition.R
Rscript scripts/12_bilan.R
python3 scripts/08_geographie.py
python3 scripts/09_carte.py
pdflatex -interaction=nonstopmode -halt-on-error -output-directory=rapport rapport/rapport.tex
python3 scripts/13_verification.py
```

Les tableaux préparés sont enregistrés dans `data/processed/`. Les graphiques sont créés dans `figures/` :

- `avc_ischemique_2023.png`
- `avc_hemorragique_2023.png`
- `carte_avc_2021_2023.png`
- `evolution_nord_ischemique_2015_2023.png`
- `evolution_nord_hemorragique_2015_2023.png`
- `repartition_taux_standardises_2021_2023.png`

Le bilan récapitulatif est enregistré dans `data/processed/bilan_resultats.txt`. Le classement des taux standardisés est enregistré dans `data/processed/classement_avc_2021_2023.csv`. Le contrôle des départements produit `data/processed/avc_jointure_departements.csv`. Le fond de carte provient du [référentiel départemental 2024](https://www.data.gouv.fr/datasets/departements-administratifs-au-1er-janvier-2024) et est téléchargé lors de l'exécution.

Les six images, le rapport PDF et les tableaux de vérification sont aussi disponibles dans les fichiers joints aux exécutions de [GitHub Actions](https://github.com/KYoussefAI/santescope/actions).

## Limites

Les taux étudiés concernent les hospitalisations pour 100 000 habitants des groupes considérés. Les taux standardisés de 2021-2023 sont des indicateurs distincts des taux annuels par âge et sexe. Les médianes et les classements des taux départementaux ne sont pas des taux nationaux : chaque département a le même poids dans ces résumés. Certains groupes peuvent ne pas être présents dans les données : leur absence ne signifie pas un taux nul. Mayotte ne dispose pas d'un taux standardisé dans ce fichier ; elle ne doit pas être assimilée à un taux nul. Pour les évolutions annuelles, les groupes d'âge, de sexe et de type d'AVC ne sont pas regroupés : les cellules absentes ne peuvent pas être remplacées par des zéros.

Les fichiers CSV, les figures et le PDF sont produits par les scripts et ne sont pas stockés dans le dépôt. Les fichiers joints aux exécutions sont conservés pendant 30 jours.

Ce projet est destiné à l'apprentissage et ne constitue pas un outil clinique.
