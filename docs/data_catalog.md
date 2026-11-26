# Catalogue de données — PJME Hourly

**Version initiale : 26/11/2026**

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
| Type MIME | `text/csv` |
| Origine | Jeu de données PJME fourni pour le projet ; URL d'origine et licence à confirmer |
| Fréquence nominale | Horaire |
| État | Source chargée et intégrité vérifiée ; ingestion ADF non réalisée |

## 2. Schéma de référence

| Champ | Type logique attendu | Description | Rôle |
|---|---|---|---|
| Datetime | Date/heure | Horodatage de l'observation | Index temporel et source des variables calendaires |
| PJME_MW | Numérique | Mesure de consommation électrique en mégawatts (MW) | Variable cible |

Les noms proviennent de l'inspection initiale. Le schéma, la précision des valeurs numériques, le format des dates, la période couverte, le fuseau horaire et la fréquence effective devront être confirmés par la validation du CSV. Ne pas assimiler les MW à des MWh ni supposer une série régulièrement espacée sans contrôle.

## 3. Emplacements et cycle de vie

| Zone | Emplacement | Statut |
|---|---|---|
| Original local | `data/raw/` | Disponible |
| Source cloud | `source/pjme-hourly.csv` | Disponible, vérifiée |
| Zone brute ADLS Gen2 | `datalake/raw/YYYY/MM/DD/pjme-hourly.csv` | Prévue, non ingérée |
| Dataset Azure ML | À définir après ingestion | Prévu |

Compte de stockage : `stconsumptionforecast` (North Europe).

URI logique de la source : `abfss://source@stconsumptionforecast.dfs.core.windows.net/pjme-hourly.csv`.

URI cible prévue : `abfss://datalake@stconsumptionforecast.dfs.core.windows.net/raw/YYYY/MM/DD/pjme-hourly.csv`.

`YYYY/MM/DD` correspond à la date d'ingestion, et non à la date des observations. Le fuseau utilisé pour ce partitionnement sera défini lors de la configuration ADF. La zone brute doit conserver le CSV sans transformation.

## 4. Intégrité et qualité

| Contrôle | Résultat / état |
|---|---|
| Présence du fichier local et du blob | Vérifiée le 26/11/2026 |
| Taille locale et cloud | Identique : 4 070 265 octets |
| Empreinte SHA-256 local/cloud | Identique, vérifiée le 26/11/2026 |
| En-têtes et nombre de colonnes | À valider formellement |
| Nombre de lignes et période couverte | À confirmer et documenter |
| Valeurs manquantes | À mesurer |
| Doublons et horodatages répétés | À mesurer et analyser |
| Types de données et format des dates | À valider |
| Régularité de la série et ruptures temporelles | À contrôler |
| Valeurs aberrantes | À analyser |
| Intégrité après ingestion ADF | À vérifier après exécution |

Le script `scripts/deploy.ps1` télécharge une copie temporaire du blob source, compare les empreintes SHA-256 et supprime cette copie. Un résultat identique confirme avec une très forte confiance l'identité des contenus. Cela ne prouve pas la qualité métier ni la validité du schéma.

## 5. Sécurité et gouvernance

- Accès anonyme aux blobs désactivé au niveau du compte.
- Authentification Microsoft Entra ID pour les opérations Azure CLI ; permissions de données nécessaires.
- Chiffrement côté serveur confirmé lors du chargement du CSV.
- Transfert sécurisé HTTPS et TLS 1.2 configurés dans le template du compte.
- Aucun identifiant secret dans le catalogue ni dans les scripts.
- Conservation d'une copie originale hors d'Azure pour la restauration quotidienne ; ne pas confondre cette sauvegarde avec la suppression réversible des blobs.
- Les champs de référence décrivent des mesures électriques horodatées, sans identifiant direct de personne dans le schéma connu. La provenance, la licence, les métadonnées, la présence éventuelle de données personnelles et la conformité RGPD restent à examiner avant tout usage ou partage au-delà du projet.

## 6. Traçabilité

```text
CSV local original
  -> Azure CLI upload (réalisé)
  -> source/pjme-hourly.csv (vérifié par SHA-256)
  -> Azure Data Factory / Copy Data (prévu)
  -> datalake/raw/YYYY/MM/DD/pjme-hourly.csv (prévu)
  -> Azure ML Datastore et Dataset (prévus)
  -> Prétraitement, entraînement et évaluation (prévus)
  -> forecastingmodelv1 et inférence (prévus)
```

Preuves : [création des conteneurs](screenshots/07-storage-containers-created.png), [chargement du fichier](screenshots/08-source-dataset-uploaded.png) et [test d'intégrité](screenshots/09-storage-automation-test.png).

Le catalogue sera complété après la validation du CSV, l'ingestion ADF et l'analyse de qualité dans Azure Machine Learning.
