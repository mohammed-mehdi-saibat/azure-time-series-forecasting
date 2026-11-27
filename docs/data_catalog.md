# Catalogue de données — PJME Hourly

**Mise à jour : 27/11/2026 — ingestion, entraînement et enregistrement vérifiés**

## 1. Identification du jeu de données

| Propriété | Description |
|---|---|
| Nom logique | PJME Hourly |
| Identifiant proposé | pjme_hourly_raw |
| Domaine | Consommation électrique |
| Objectif | Prévision de la consommation électrique horaire |
| Format | CSV |
| Fichier local | `data/raw/pjme-hourly-6951852bda3c4588058217-6b0301ed73529299939021.csv` |
| Nom du blob source | `pjme-hourly.csv` |
| Taille vérifiée | 4 070 265 octets |
| Type MIME | Source : `text/csv` ; cible : `application/octet-stream` (copie Binary) |
| Origine | Jeu de données PJME fourni pour le projet ; URL d'origine et licence à confirmer |
| Fréquence nominale | Horaire |
| État | Source et fichier ingéré vérifiés ; exécution ADF réussie |

## 2. Schéma de référence

| Champ | Type logique attendu | Description | Rôle |
|---|---|---|---|
| Datetime | Date/heure | Horodatage de l'observation | Index temporel et source des variables calendaires |
| PJME_MW | Numérique | Mesure de consommation électrique en mégawatts (MW) | Variable cible |

Les noms, le format des dates et la période couverte ont été validés par `src/validation.py`. La précision métier des mesures, le fuseau horaire des observations et la fréquence effective restent à confirmer. Ne pas assimiler les MW à des MWh ni supposer une série régulièrement espacée sans contrôle.

## 3. Emplacements et cycle de vie

| Zone | Emplacement | Statut |
|---|---|---|
| Original local | `data/raw/` | Disponible |
| Source cloud | `source/pjme-hourly.csv` | Disponible, vérifiée |
| Zone brute ADLS Gen2 | `datalake/raw/2026/11/27/pjme-hourly.csv` | Ingestion et SHA-256 vérifiés le 27/11 |
| Dataset Azure ML | `pjme_hourly_dataset:1` (Tabular v1) | Enregistré |

Compte de stockage : `stconsumptionforecast` (North Europe).

URI logique de la source : `abfss://source@stconsumptionforecast.dfs.core.windows.net/pjme-hourly.csv`.

URI cible générique : `abfss://datalake@stconsumptionforecast.dfs.core.windows.net/raw/YYYY/MM/DD/pjme-hourly.csv`.

`YYYY/MM/DD` correspond à la date d'ingestion, et non à la date des observations. Le partitionnement utilise la date UTC de déclenchement du pipeline. La zone brute doit conserver le CSV sans transformation.

## 4. Intégrité et qualité

| Contrôle | Résultat / état |
|---|---|
| Présence du fichier local et du blob source | Vérifiée le 26/11 et après restauration le 27/11/2026 |
| Taille locale et cloud | Identique : 4 070 265 octets |
| Empreinte SHA-256 local/source cloud | Identique, vérifiée les 26 et 27/11/2026 |
| En-têtes et nombre de colonnes | Validés : Datetime, PJME_MW (2 colonnes) |
| Nombre de lignes et période couverte | 145 366 lignes ; 2002-01-01 01:00:00 à 2018-08-03 00:00:00 |
| Valeurs manquantes | 0 |
| Doublons et horodatages répétés | 4 occurrences supplémentaires d’horodatages répétés ; à analyser |
| Types de données et format des dates | Dates YYYY-MM-DD HH:MM:SS ; 0 dates ou valeurs numériques invalides |
| Lignes malformées | 0 |
| Régularité de la série et ruptures temporelles | À contrôler |
| Valeurs aberrantes | À analyser |
| Intégrité après ingestion ADF | SHA-256 identique au fichier original, 27/11/2026 |

Le script `scripts/deploy.ps1` télécharge une copie temporaire du blob source, compare les empreintes SHA-256 et supprime cette copie. Un résultat identique confirme avec une très forte confiance l'identité des contenus. Ce contrôle ne suffit pas à prouver la qualité métier ni la validité du schéma ; le schéma a fait l'objet d'une validation séparée réussie le 26/11.

## 5. Sécurité et gouvernance

- Accès anonyme aux blobs désactivé au niveau du compte.
- Authentification Microsoft Entra ID pour les opérations Azure CLI ; permissions de données nécessaires.
- Chiffrement côté serveur confirmé lors du chargement du CSV.
- Transfert sécurisé HTTPS et TLS 1.2 configurés dans le template du compte.
- Linked Service ADF `ls_adls_gen2` configuré par clé de compte après refus RBAC ; connexion testée le 26/11 et de nouveau après restauration le 27/11. Privilégier l’identité managée si autorisée. Le template reconstruit récupère la clé via ARM `listKeys()` sans valeur statique. Ne pas versionner l’export brut non audité.
- Conservation d'une copie originale hors d'Azure pour la restauration quotidienne ; ne pas confondre cette sauvegarde avec la suppression réversible des blobs.
- Les champs de référence décrivent des mesures électriques horodatées, sans identifiant direct de personne dans le schéma connu. La provenance, la licence, les métadonnées, la présence éventuelle de données personnelles et la conformité RGPD restent à examiner avant tout usage ou partage au-delà du projet.

## 6. Traçabilité

```text
CSV local original
  -> Azure CLI upload (réalisé)
  -> source/pjme-hourly.csv (vérifié par SHA-256)
  -> Azure Data Factory / pl_pjme_ingestion / copy_pjme_to_raw (exécuté avec succès)
  -> datalake/raw/YYYY/MM/DD/pjme-hourly.csv (copie vérifiée le 27/11)
  -> Azure ML Datastore et Dataset (validés)
  -> Prétraitement, entraînement et évaluation (terminés)
  -> forecastingmodelv1:1 (enregistré) -> inférence (à valider)
```

Preuves : [création des conteneurs](screenshots/07-storage-containers-created.png), [chargement du fichier](screenshots/08-source-dataset-uploaded.png) et [test d'intégrité](screenshots/09-storage-automation-test.png).

Validation structurelle : [preuve](screenshots/16-csv-structure-validation.png). Les datasets ADF `ds_pjme_source` et `ds_pjme_raw` sont de type Binary ; le second utilise le paramètre `folderPath`. Le fichier brut ne doit subir aucune transformation. Le catalogue sera complété après l’analyse de qualité dans Azure Machine Learning.

## 7. Instance ingérée et contrôles du 27/11/2026

| Propriété | Résultat |
|---|---|
| Chemin exact | `datalake/raw/2026/11/27/pjme-hourly.csv` |
| Taille | 4 070 265 octets |
| Type MIME du blob cible | `application/octet-stream` |
| État de l’exécution ADF | Succeeded |
| SHA-256 commun | `4EB2B16D42BF07EC41AB55CB842191594CB69452725A6D3C0991658A628FDE84` |

URI : `abfss://datalake@stconsumptionforecast.dfs.core.windows.net/raw/2026/11/27/pjme-hourly.csv`.

Preuves : [restauration](screenshots/17-infrastructure-restoration-test.png), [connexion](screenshots/18-adf-restored-connection-test.png), [exécution](screenshots/19-adf-pipeline-run-success.png), [blob cible](screenshots/20-adf-ingested-dataset.png), [intégrité](screenshots/21-adf-ingestion-integrity.png).

Le fichier cible a été référencé par Azure ML le 27/11. Les quatre horodatages répétés sont des mesures distinctes ; leur cause métier reste à confirmer.

## 8. Dataset Azure ML enregistré

| Propriété | Valeur |
|---|---|
| Datastore | ds_pjme_datalake (Azure Blob Storage, conteneur datalake) |
| Dataset | pjme_hourly_dataset, version 1, Tabular v1 |
| Chemin | raw/2026/11/27/pjme-hourly.csv |
| Taille | 4 070 265 octets (environ 3,882 MiB) |
| Parsing | CSV UTF-8, virgules, en-têtes, aucun saut |
| Schéma | Datetime (Date), PJME_MW (Decimal), Path exclu |
| Variables dérivées configurées | Hour, Daysofweek, Month, Quarter, Year, Dayofyear |
| Cible | PJME_MW (MW) |
| Évaluation configurée | 80/20 temporel, MAE, RMSE, R² |

La création du dataset et l’exécution des transformations sont validées. Les données d’origine restent intactes dans la zone brute. Les métriques sont conservées dans `docs/results/evaluation-metrics.json`. La frontière exacte dans les sorties Azure reste à vérifier.

Un contrôle complémentaire local du CSV (SHA-256 identique au fichier ingéré) confirme 145 366 lignes après suppression des lignes strictement identiques et des valeurs manquantes. Quatre horodatages sont répétés avec des mesures différentes. Après tri stable et séparation locale à `int(0.8 * n)`, on obtient 116 292 lignes d'entraînement et 29 074 lignes de test, avec une frontière entre le 09/04/2015 à 14:00 et à 15:00 (horodatages tels que fournis, fuseau métier non confirmé). Aucun horodatage n'est commun aux deux partitions de ce contrôle local. Ce résultat ne remplace pas la vérification des partitions effectivement produites par Azure ML, dont les tailles exactes n'ont pas été exportées.
