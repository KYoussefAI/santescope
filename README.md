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
- extraire les taux d'incidence standardisés par département pour la période 2021-2023.

La représentation des différences géographiques et la cartographie sont les prochaines étapes.

## Exécution

Le projet utilise R, sans bibliothèque supplémentaire pour les scripts actuels.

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
```

Les tableaux préparés sont enregistrés dans `data/processed/`. Les graphiques sont créés dans `figures/` :

- `avc_ischemique_2023.png`
- `avc_hemorragique_2023.png`

Les deux images sont aussi disponibles dans les fichiers joints aux exécutions de [GitHub Actions](https://github.com/KYoussefAI/santescope/actions).

## Limites

Les taux étudiés concernent les hospitalisations pour 100 000 habitants des groupes considérés. Les taux standardisés de 2021-2023 sont des indicateurs distincts des taux annuels par âge et sexe. Les médianes des taux départementaux ne sont pas des taux nationaux. Certains groupes peuvent ne pas être présents dans les données : leur absence ne signifie pas un taux nul.

Ce projet est destiné à l'apprentissage et ne constitue pas un outil clinique.
