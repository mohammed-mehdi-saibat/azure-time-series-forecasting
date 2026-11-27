# Azure Time Series Forecasting

Projet individuel — YouCode, spécialisation intelligence artificielle. Du 23 au 27 novembre 2026.

## Objectif

Construire une chaîne de données et de Machine Learning sur Microsoft Azure pour estimer la consommation électrique horaire PJME (MW), à partir de variables calendaires disponibles à l'avance.

## Architecture

```mermaid
flowchart TD
    A[CSV local PJME] --> B[ADLS Gen2 - source]
    B --> C[Azure Data Factory - Copy Data]
    C --> D[ADLS Gen2 - raw/YYYY/MM/DD]
    D --> E[Azure ML - Datastore / Tabular v1]
    E --> F[Prétraitement et feature engineering]
    F --> G[Split temporel 80/20]
    G --> H[Boosted Decision Tree Regression]
    H --> I[Score Model / Evaluate Model]
    I --> J[Modèle forecastingmodelv1:1]
    J -. à valider .-> K[Inférence en temps réel]
```

## Données et environnement

- 145 366 observations, deux colonnes (`Datetime`, `PJME_MW`), période 2002–2018.
- Stockage ADLS Gen2, compte `stconsumptionforecast`, conteneurs `source` et `datalake`.
- ADF `adf-consumption-forecast-saibat`, pipeline `pl_pjme_ingestion`.
- Azure ML `ml-consumption-forecast-saibat`, cluster `cpu-cluster` : Standard_DS11_v2, 2 vCPU, 14 Go, 0–1 nœud, North Europe.
- Designer Classic prebuilt : nettoyage, tri, six variables calendaires, séparation 80/20 sans randomisation, entraînement et évaluation.

## Résultats Azure ML

Job `pjme_training_v2` : **Completed** le 27/11/2026. Modèle `forecastingmodelv1:1` enregistré et téléchargé.

| Indicateur | Résultat |
|---|---:|
| R² (coefficient de détermination) | 0,5917901 |
| MAE | 3 095,192 MW |
| RMSE | 4 145,899 MW |
| Erreur absolue relative (RAE) | 0,6141362 |
| Erreur quadratique relative (RSE) | 0,4082099 |

Le modèle explique environ 59,18 % de la variance de la consommation sur le jeu de test évalué. L'écart absolu moyen est d'environ 3 095 MW et la RMSE d'environ 4 146 MW, ce qui montre une marge d'amélioration. Les variables calendaires seules permettent d'établir un premier modèle de référence ; l'ajout de retards de consommation, de statistiques glissantes calculées sans fuite temporelle et de données météorologiques constitue une piste d'amélioration. Les métriques ne constituent pas une validation de production.

## Reproductibilité

Prérequis : Azure CLI, PowerShell, extension `ml`, accès autorisé à la souscription et CSV original conservé localement. Depuis la racine du dépôt :

```powershell
az login
.\scripts\deploy.ps1
```

Le stockage et ADF ont été restaurés avec succès après réinitialisation ; l'ingestion est déclenchée séparément. L'option `-IncludeMl` ajoute la création conditionnelle du workspace et du cluster, mais n'a pas été testée sur un environnement réinitialisé. Datastore, dataset v1 et Designer nécessitent une reconstruction manuelle documentée. Le fichier de spécification n'est pas un pipeline exécutable. Ne jamais publier de clés ou d'exports de configuration privés.

## Organisation

- `infrastructure/` : templates ARM et configuration ML.
- `scripts/` : déploiement, restauration et sauvegarde.
- `src/` : validation CSV et feature engineering.
- `pipelines/` : spécification d'entraînement et procédure d'inférence.
- `models/` : artefacts sauvegardés du modèle ; vérifier les règles de partage.
- `docs/` : [rapport](docs/report.md), [catalogue](docs/data_catalog.md), [restauration](docs/restore.md), [référence CLI](docs/azure-cli.md), preuves et [métriques](docs/results/evaluation-metrics.json).
- [Suivi du projet](progress.md).

## État final vérifié

Infrastructure, ingestion, intégrité SHA-256, entraînement, scoring, évaluation et enregistrement du modèle validés. L'inférence temps réel, le test de restauration complète et la livraison du rapport PDF restent à finaliser. Les données locales ne sont pas incluses dans le dépôt.
