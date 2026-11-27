# Suivi du projet — Azure Time Series Forecasting

## Informations générales

- Date de début : 23/11/2026
- Date de livraison : 27/11/2026 à 17h30
- Type de projet : Individuel
- Objectif : Prévision de la consommation électrique sur Microsoft Azure
- Contrainte : Réinitialisation quotidienne de l'environnement Azure à 17h30
- Région de déploiement : North Europe

---

## État actuel — 27/11/2026, entraînement et modèle validés

Suivi : **91/104 tâches** réalisées selon la checklist (les contrôles d’exécution non exportés restent à confirmer). Infrastructure Azure et ingestion validées. Workspace, datastore, dataset Tabular v1 et cluster CPU créés. Le job `pjme_training_v2` est terminé ; ses métriques sont relevées et le modèle `forecastingmodelv1:1` est enregistré et sauvegardé. Inférence en temps réel, restauration complète et livraison finale restent à valider.

## Phase 1 — Infrastructure Azure

- [x] Analyse du cahier des charges
- [x] Inspection initiale du jeu de données
- [x] Création de la structure du projet
- [x] Initialisation du dépôt Git
- [x] Création du dépôt GitHub
- [x] Création du groupe de ressources
- [x] Déploiement initial du compte de stockage
- [x] Téléchargement des informations de déploiement
- [x] Export du template ARM réutilisable
- [x] Identification de l'anomalie liée à l'espace de noms hiérarchique
- [x] Correction du template ARM
- [x] Installation et configuration d'Azure CLI
- [x] Authentification auprès d'Azure
- [x] Vérification de la souscription et du groupe de ressources
- [x] Validation du template ARM avec Azure CLI
- [x] Vérification de l'absence de conteneurs
- [x] Suppression du compte de stockage initial
- [x] Redéploiement du compte de stockage avec ARM
- [x] Vérification de la configuration ADLS Gen2
- [x] Développement du script PowerShell de restauration
- [x] Test du script sur l'infrastructure existante
- [x] Documentation de la procédure de restauration
- [x] Documentation des commandes Azure CLI
- [x] Documentation de la configuration du compte de stockage
- [x] Sauvegarde des preuves de réalisation
- [x] Test de restauration après réinitialisation quotidienne
- [x] Création du conteneur source
- [x] Création du conteneur datalake
- [x] Chargement du fichier CSV original
- [x] Vérification de la taille du fichier source dans Azure
- [x] Automatisation de la création des conteneurs
- [x] Automatisation du chargement des données
- [x] Test du script étendu sur les ressources existantes
- [x] Vérification de l'intégrité du fichier source avec SHA-256
- [x] Création d'Azure Data Factory
- [x] Sauvegarde de la configuration Azure Data Factory

## Phase 2 — Ingestion des données

- [x] Configuration des Linked Services
- [x] Test de connexion au stockage
- [x] Identification de la restriction RBAC et configuration alternative par clé de compte
- [x] Configuration des datasets ADF
- [x] Correction des références source/destination et du paramètre folderPath
- [x] Validation de la structure du fichier CSV
- [x] Création du pipeline Copy Data
- [x] Configuration dynamique du chemin /raw/YYYY/MM/DD/
- [x] Exécution du pipeline d'ingestion
- [x] Vérification de l'intégrité des données ingérées
- [x] Supervision de l'exécution du pipeline
- [x] Sauvegarde du pipeline
- [x] Préparation du template ARM ADF sans clé statique et intégration au script
- [x] Validation et test de la restauration du pipeline
- [x] Documentation du processus d'ingestion

## Phase 3 — Azure Machine Learning

- [x] Création du workspace Azure ML
- [x] Configuration du Datastore
- [x] Création du Compute Cluster
- [x] Vérification du type de compute CPU
- [x] Vérification de la machine Standard_DS11_v2
- [x] Configuration du nombre minimum de nœuds à 0
- [x] Configuration du nombre maximum de nœuds à 1
- [x] Vérification de l'autoscaling
- [x] Enregistrement du Dataset
- [ ] Sauvegarde des configurations Azure ML
- [x] Documentation de l'environnement Azure ML

## Phase 4 — Pipeline Machine Learning

- [x] Création du pipeline dans Azure ML Designer
- [x] Analyse descriptive — Summarize Data
- [x] Traitement des valeurs manquantes — Clean Missing Data
- [x] Traitement des doublons — Remove Duplicate Rows
- [x] Correction des types de données — Edit Metadata
- [x] Feature engineering — Execute Python Script
- [x] Extraction de la variable Hour
- [ ] Extraction de la variable Daysofweek
- [x] Extraction de la variable Month
- [x] Extraction de la variable Quarter
- [x] Extraction de la variable Year
- [x] Extraction de la variable Dayofyear
- [x] Sélection des variables — Select Columns in Dataset
- [x] Tri chronologique des observations
- [x] Split temporel 80/20 — Split Data
- [x] Sélection de l'algorithme de régression
- [x] Entraînement du modèle — Train Model
- [x] Prédiction sur les données de test — Score Model
- [x] Évaluation du modèle — Evaluate Model
- [x] Analyse et interprétation des métriques
- [ ] Sauvegarde des configurations et des résultats
- [x] Documentation du pipeline Machine Learning

## Phase 5 — Modèle et inférence

- [x] Enregistrement du modèle forecastingmodelv1
- [x] Sauvegarde locale du modèle entraîné
- [ ] Création du pipeline d'inférence en temps réel
- [ ] Vérification du feature engineering lors de l'inférence
- [ ] Test du pipeline d'inférence
- [ ] Sauvegarde des configurations d'inférence
- [ ] Documentation du processus d'inférence

## Phase 6 — Gouvernance et documentation

- [x] Création du catalogue de données (actualisé après entraînement)
- [x] Documentation de la qualité des données
- [x] Documentation de la sécurité
- [x] Documentation de la traçabilité
- [ ] Analyse de la conformité RGPD
- [ ] Documentation de l'architecture complète
- [x] Documentation des résultats du modèle
- [x] Documentation de la gestion des coûts
- [x] Développement du script de sauvegarde
- [ ] Validation de la reproductibilité complète
- [x] Finalisation du README.md
- [ ] Finalisation du rapport de projet
- [ ] Livraison du projet

---

## Configuration technique de référence

| Ressource / Paramètre | Configuration |
|---|---|
| Souscription | formation-devops-simplon |
| Groupe de ressources | saibat-mohammed-mehdi |
| Région des ressources du projet | North Europe |
| Compte de stockage | stconsumptionforecast |
| Type de stockage | StorageV2 |
| Performance | Standard |
| Redondance | LRS |
| Espace de noms hiérarchique | Activé |
| Niveau d'accès | Hot |
| Transfert sécurisé | HTTPS |
| Version TLS minimale | 1.2 |
| Accès anonyme aux blobs | Désactivé |
| Conteneur source | source |
| Conteneur de destination | datalake |
| Blob source | source/pjme-hourly.csv |
| Taille du fichier | 4 070 265 octets |
| Intégrité du fichier source | SHA-256 identique au fichier local |
| Chemin d'ingestion configuré | datalake/raw/YYYY/MM/DD/pjme-hourly.csv (UTC) |
| Fichier ingéré vérifié | datalake/raw/2026/11/27/pjme-hourly.csv |
| Intégrité après ingestion | SHA-256 identique au fichier original |
| Data Factory | adf-consumption-forecast-saibat |
| Linked Service | ls_adls_gen2 (clé de compte ; RBAC restreint) |
| Datasets ADF | ds_pjme_source / ds_pjme_raw (Binary) |
| Pipeline | pl_pjme_ingestion |
| Activité | copy_pjme_to_raw |
| Lignes du CSV | 145 366 |
| Horodatages répétés | 4 occurrences supplémentaires |
| Compute Cluster | Standard_DS11_v2 |
| Type de compute | CPU |
| Nombre de vCPU | 2 |
| Mémoire RAM | 14 Go |
| Nombre minimum de nœuds | 0 |
| Nombre maximum de nœuds | 1 |
| Autoscaling configuré | Activé |
| Stratégie de séparation des données | Temporelle |
| Données d'entraînement | 80 % |
| Données de test | 20 % |

Le 27/11, le stockage et les quatre objets ADF ont été restaurés automatiquement. La connexion, l’exécution du pipeline, le chemin daté et l’intégrité SHA-256 du fichier cible ont été vérifiés. Azure ML est décrit dans le point de situation suivant.

---

## Journal de bord

### 25/11/2026 — Infrastructure Azure, automatisation et reproductibilité

#### Travail réalisé

- Analyse des exigences fonctionnelles et techniques du cahier des charges.
- Inspection initiale du dataset PJME.
- Création de la structure locale du projet, initialisation de Git et publication sur GitHub.
- Création du groupe de ressources Azure et déploiement initial du compte de stockage.
- Téléchargement des informations de déploiement et export du template ARM et du fichier de paramètres.
- Identification de l'absence de la propriété `isHnsEnabled` dans le template ARM et confirmation de la désactivation de l'espace de noms hiérarchique dans Azure Portal.
- Correction du template ARM.
- Installation et configuration d'Azure CLI, authentification auprès de la souscription et vérification du groupe de ressources.
- Validation du template ARM corrigé avec Azure CLI.
- Vérification de l'absence de conteneurs, suppression du compte de stockage initial et redéploiement à partir du template ARM corrigé.
- Vérification de l'activation des fonctionnalités ADLS Gen2.
- Développement et test du script PowerShell sur l'infrastructure existante.
- Rédaction de la procédure de restauration, de la référence Azure CLI et de la documentation technique.
- Conservation des captures d'écran comme preuves de réalisation.
- Versionnement et publication des modifications sur GitHub.

#### Décisions techniques

- Région North Europe, performance Standard et redondance locale LRS pour respecter les exigences et limiter les coûts.
- Activation de l'espace de noms hiérarchique pour bénéficier des fonctionnalités ADLS Gen2.
- Niveau d'accès Hot et désactivation de l'accès anonyme aux blobs.
- Utilisation de Git, GitHub, des templates ARM, d'Azure CLI et de PowerShell pour la traçabilité et la reproductibilité.
- Déploiement des ressources uniquement lorsqu'elles sont nécessaires ; vérification des ressources existantes avant toute nouvelle création.

#### Difficultés rencontrées et solutions

| Difficulté | Solution apportée |
|---|---|
| Accès refusé à Azure Cost Management | Limitation de la consommation et documentation de la restriction |
| Réinitialisation quotidienne de l'environnement Azure | Conservation des configurations et développement d'une procédure de restauration |
| Espace de noms hiérarchique désactivé | Correction du template ARM et redéploiement du compte de stockage |
| Azure CLI non reconnu dans PowerShell | Actualisation de la variable d'environnement PATH |
| Erreur de lecture du template ARM | Vérification du JSON et utilisation des chemins absolus ; cause exacte non isolée |
| Erreur d'interprétation de la requête JMESPath sous Windows | Utilisation de PowerShell pour compter les conteneurs |

#### Preuves de réalisation

- `docs/screenshots/01-storage-account-deployment.png`
- `docs/screenshots/02-storage-account-hns-disabled.png`
- `docs/screenshots/03-arm-template-validation-success.png`
- `docs/screenshots/04-storage-account-arm-redeployment.png`
- `docs/screenshots/05-storage-account-hns-enabled.png`
- `docs/screenshots/06-deployment-script-test.png`

### 26/11/2026 — Préparation du stockage et intégrité des données

#### Travail réalisé

- Vérification de la disponibilité du compte de stockage ADLS Gen2.
- Création des conteneurs privés `source` et `datalake` avec Azure CLI.
- Localisation du fichier CSV original dans `data/raw/` (4 070 265 octets).
- Chargement du fichier original dans `source/pjme-hourly.csv`, sans transformation des données.
- Vérification du nom du blob, de sa taille, de son type `BlockBlob` et du type de contenu `text/csv`.
- Extension de `scripts/deploy.ps1` : vérification des fichiers locaux, gestion centralisée des erreurs, contrôle de l'accès anonyme, création conditionnelle des conteneurs et chargement conditionnel du CSV.
- Téléchargement temporaire du blob et comparaison de son empreinte SHA-256 avec celle du fichier local.
- Test réussi du script étendu sur le compte, les conteneurs et le blob existants ; empreintes identiques.
- Rédaction de la mise à jour des documents de projet et de la première version du catalogue de données.

#### Décisions techniques

- Deux conteneurs dans un même compte de stockage : `source` simule la source de données ; `datalake` reçoit les données ingérées par ADF.
- Authentification Microsoft Entra ID (`--auth-mode login`) pour les commandes de stockage, sans clé intégrée dans le script.
- Conservation du fichier original sous un nom cloud stable : `pjme-hourly.csv`.
- Interdiction de l'écrasement automatique du blob source ; en cas de divergence d'empreinte, arrêt du script.
- Aucun chargement manuel dans le conteneur `datalake` : l'ingestion datée sera réalisée par Azure Data Factory.

#### Preuves de réalisation

- `docs/screenshots/07-storage-containers-created.png`
- `docs/screenshots/08-source-dataset-uploaded.png`
- `docs/screenshots/09-storage-automation-test.png`

#### Fichiers de configuration et d'automatisation

- `infrastructure/storage-account/template.json`
- `infrastructure/storage-account/parameters.json`
- `scripts/deploy.ps1`
- `docs/restore.md`
- `docs/azure-cli.md`
- `docs/report.md`
- `docs/data_catalog.md`
- `progress.md`

#### État de la reproductibilité

Le redéploiement manuel du compte de stockage à partir du template ARM a réussi le 25/11. Le script étendu a réussi son test sur l'infrastructure existante le 26/11 et a vérifié l'intégrité du blob source. Il inclut des branches de création conditionnelle du compte et des conteneurs ainsi que de chargement du CSV ; leur exécution automatique en l'absence des ressources n'avait pas encore été testée le 26/11. Ce test a réussi le 27/11 (voir l’entrée correspondante). La restauration exige une souscription active, un groupe de ressources accessible, les permissions nécessaires et une copie locale du CSV.

### 26/11/2026 — Configuration de l’ingestion ADF et préparation de la restauration

#### Travail réalisé

- Installation de l’extension Azure CLI `datafactory`, création de la factory `adf-consumption-forecast-saibat` en North Europe et vérification de l’état `Succeeded`.
- Identité managée système créée avec la factory. La tentative d’attribution de `Storage Blob Data Contributor` a échoué (`AuthorizationFailed`, permission `Microsoft.Authorization/roleAssignments/write` manquante).
- Vérification de `allowSharedKeyAccess=true` et de l’accès aux clés (noms uniquement). Configuration du Linked Service `ls_adls_gen2` par clé de compte et test de connexion réussi. Alternative à réserver au cadre pédagogique autorisé ; privilégier l’identité managée si l’administrateur peut attribuer les droits.
- Choix de deux datasets Binary pour copier le CSV sans transformation. Correction d’une configuration initiale unique `Binary1` mélangeant source et destination ; séparation en `ds_pjme_source` et `ds_pjme_raw`.
- Validation locale de la structure avec `src/validation.py` : 145 366 lignes, colonnes `Datetime`, `PJME_MW`, aucune ligne malformée ni valeur manquante, date ou valeur numérique invalide ; quatre occurrences supplémentaires d’horodatages répétés. Période : 2002-01-01 01:00:00 à 2018-08-03 00:00:00.
- Configuration de `pl_pjme_ingestion` et de l’activité `copy_pjme_to_raw`, avec répertoire dynamique UTC `raw/YYYY/MM/DD` et préservation du fichier source.
- Export ARM de la factory. Inspection locale : présence du Linked Service, des deux datasets et du pipeline. Le paramètre `ls_adls_gen2_accountKey` est de type `secureString`, sans valeur par défaut. Le contenu intégral de l’export n’a pas été audité pour les secrets.
- Préparation d’un template ARM autonome recréé à partir de la configuration connue, avec récupération de la clé via `listKeys()` pendant le déploiement. Il ne constitue pas une copie exacte de l’export ; conserver l’archive d’origine séparément. Extension du script de restauration, dont la validation Azure a réussi le 27/11.

#### Difficultés et solutions

| Difficulté | Solution |
|---|---|
| Attribution du rôle RBAC refusée | Linked Service par clé de compte ; test de connexion réussi |
| `No value provided for parameter folderPath` | Séparation des datasets ; source fixe et paramètre uniquement sur la destination |
| Risque de perte lors de la réinitialisation | Export de la configuration publiée et conservation locale ; préparation d’un template sans valeur de clé |

#### Preuves

- `docs/screenshots/10-data-factory-deployment.png`
- `docs/screenshots/11-adf-linked-service-created.png`
- `docs/screenshots/12-adf-linked-service-connection-test.png`
- `docs/screenshots/16-csv-structure-validation.png`
- Conserver les captures 13 à 15 si elles montrent les configurations finales corrigées. Les captures 17 à 21 documentent les tests du 27/11.

#### État à la clôture du 26/11

Le 26/11, la configuration ADF était exportée, mais l’exécution du pipeline et la restauration automatisée n’étaient pas encore confirmées. Ces deux vérifications ont réussi le 27/11 (voir l’entrée suivante). Aucun modèle n’était encore entraîné.

#### Étapes prévues à la clôture du 26/11 (historique)

1. Conserver les exports d’origine hors du dépôt et publier les fichiers sans secrets.
2. Après réactivation, valider puis déployer la configuration de restauration si nécessaire.
3. Vérifier les datasets, le Linked Service et le pipeline dans ADF Studio.
4. Consulter les exécutions du pipeline ; déclencher une ingestion si aucune exécution réussie n’est disponible.
5. Vérifier le chemin daté, la taille et l’empreinte SHA-256 du fichier ingéré.
6. Créer l’environnement Azure Machine Learning et poursuivre l’entraînement.

---

### 27/11/2026 — Restauration et validation de l’ingestion

- Après réactivation de la souscription, le script téléchargé a initialement été bloqué par la stratégie d’exécution PowerShell (PSSecurityException). Après résolution du blocage, `scripts/deploy.ps1` a été exécuté avec succès.
- Validation et redéploiement ARM du compte ADLS Gen2, restauration des conteneurs, chargement du CSV source et contrôle SHA-256 réussi.
- Validation et déploiement du template ADF reconstruit ; vérification du Linked Service, des deux datasets et du pipeline.
- Test de connexion du Linked Service restauré réussi, avec authentification par clé de compte.
- Exécution de `pl_pjme_ingestion` via Azure CLI : état final `Succeeded` (run ID : `3a4d4ba5-ea48-11f1-b72c-80c01e6ad5f0`).
- Vérification du chemin `datalake/raw/2026/11/27/pjme-hourly.csv` et de la taille de 4 070 265 octets.
- Téléchargement temporaire du fichier ingéré et comparaison SHA-256 avec le fichier original : empreintes identiques (`4EB2B16D42BF07EC41AB55CB842191594CB69452725A6D3C0991658A628FDE84`).
- Les phases Infrastructure Azure et Ingestion des données sont terminées. La restauration automatique des configurations de stockage et ADF est testée ; l’exécution de l’ingestion reste une opération séparée. Azure ML et la reproductibilité complète du projet restent à réaliser.

#### Preuves

- `docs/screenshots/17-infrastructure-restoration-test.png`
- `docs/screenshots/18-adf-restored-connection-test.png`
- `docs/screenshots/19-adf-pipeline-run-success.png`
- `docs/screenshots/20-adf-ingested-dataset.png`
- `docs/screenshots/21-adf-ingestion-integrity.png`

#### Prochaine étape

Créer le workspace Azure Machine Learning, le datastore, le dataset et le cluster CPU conformément au cahier des charges, puis construire le pipeline d’entraînement.

---


## Azure ML — résultats du 27/11/2026

### Infrastructure vérifiée

| Élément | Configuration / preuve |
|---|---|
| Workspace | `ml-consumption-forecast-saibat`, North Europe, provisionnement Succeeded |
| Services associés | Stockage de workspace, Key Vault, Application Insights, Log Analytics |
| Datastore | `ds_pjme_datalake`, Azure Blob Storage, `stconsumptionforecast/datalake`, clé de compte non versionnée |
| Dataset | `pjme_hourly_dataset`, version 1, Tabular (API v1), fichier brut daté du 27/11 |
| Compute | `cpu-cluster`, Standard_DS11_v2, CPU 2 vCPU / 14 Go, Dedicated, 0–1 nœud, délai 120 s |

### Pipeline Designer

Le pipeline Classic prebuilt `pl_pjme_forecasting` est configuré et soumis. Une branche indépendante `Summarize Data` produit les statistiques. La branche principale applique `Clean Missing Data` (suppression des lignes incomplètes, aucune valeur manquante détectée dans le CSV), `Remove Duplicate Rows` (toutes les colonnes), `Edit Metadata` (Datetime), `Execute Python Script` (tri chronologique et six variables calendaires), `Select Columns in Dataset` (Hour, Daysofweek, Month, Quarter, Year, Dayofyear, PJME_MW), puis `Split Data` (80/20 sans randomisation, configuration à vérifier dans le job). `Boosted Decision Tree Regression` alimente `Train Model` avec `PJME_MW` comme cible ; `Score Model` utilise la seconde partition ; `Evaluate Model` reçoit les prédictions. Le code Python est conservé dans `src/feature_engineering.py`.

Les quatre horodatages répétés ne sont pas nécessairement des lignes identiques ; il faut vérifier la frontière des partitions et la régularité temporelle. Les variables calendaires sont disponibles à l'avance : le modèle est une régression temporelle à partir du calendrier, pas un modèle autorégressif.

### Exécution et limites

Expérience `pjme-forecasting`, job `pjme_training_v2` (`882c6469-6219-41f2-93f0-d716ae4034ee`) : statut **Completed** le 27/11/2026. Les onze composants de traitement, de configuration de l'algorithme, d'entraînement, de scoring et d'évaluation sont terminés. Le modèle `forecastingmodelv1`, version 1, a été enregistré depuis Train Model et ses artefacts ont été téléchargés puis versionnés (commit `889792d`). L'inférence en temps réel reste à créer et à tester. La restauration complète Azure ML n'a pas été validée.

| Indicateur | Résultat |
|---|---:|
| R² (coefficient de détermination) | 0,5917901 |
| MAE | 3 095,192 MW |
| RMSE | 4 145,899 MW |
| Erreur absolue relative (RAE) | 0,6141362 |
| Erreur quadratique relative (RSE) | 0,4082099 |

Le modèle explique environ 59,18 % de la variance de la consommation sur le jeu de test évalué. L'écart absolu moyen est d'environ 3 095 MW et la RMSE d'environ 4 146 MW, ce qui montre une marge d'amélioration. Les variables calendaires seules permettent d'établir un premier modèle de référence ; l'ajout de retards de consommation, de statistiques glissantes calculées sans fuite temporelle et de données météorologiques constitue une piste d'amélioration. Les métriques ne constituent pas une validation de production.

Un contrôle complémentaire local du CSV (SHA-256 identique au fichier ingéré) confirme 145 366 lignes après suppression des lignes strictement identiques et des valeurs manquantes. Quatre horodatages sont répétés avec des mesures différentes. Après tri stable et séparation locale à `int(0.8 * n)`, on obtient 116 292 lignes d'entraînement et 29 074 lignes de test, avec une frontière entre le 09/04/2015 à 14:00 et à 15:00 (horodatages tels que fournis, fuseau métier non confirmé). Aucun horodatage n'est commun aux deux partitions de ce contrôle local. Ce résultat ne remplace pas la vérification des partitions effectivement produites par Azure ML, dont les tailles exactes n'ont pas été exportées.

### Reproductibilité

Le stockage et ADF sont restaurables par le script déjà testé. `scripts/deploy.ps1 -IncludeMl` ajoute une restauration optionnelle du workspace et du cluster ; cette extension n'a pas été testée sur Azure. Le datastore, le dataset v1 et le graphe Designer restent à reconstruire via Studio si les ressources disparaissent. Les fichiers `infrastructure/machine-learning/configuration.json` et `pipelines/training/pipeline-spec.json` documentent les paramètres, sans constituer des templates déployables. Les exports bruts doivent rester privés hors du dépôt.

---

## Procédure de fin de journée

- [ ] Sauvegarder les nouvelles configurations Azure.
- [ ] Sauvegarder les scripts et les définitions des pipelines.
- [ ] Sauvegarder les données et les résultats disponibles hors d'Azure, notamment le CSV original.
- [ ] Conserver les captures d'écran importantes.
- [ ] Actualiser progress.md.
- [ ] Actualiser docs/report.md.
- [ ] Actualiser docs/restore.md.
- [ ] Actualiser docs/azure-cli.md.
- [ ] Actualiser docs/data_catalog.md.
- [ ] Vérifier l'absence d'informations sensibles dans les fichiers versionnés.
- [ ] Effectuer un commit Git.
- [ ] Publier les modifications sur GitHub.
- [ ] Vérifier la disponibilité des sauvegardes locales.

---

## Procédure de reprise quotidienne

1. Vérifier que la souscription Azure est active.
2. S'authentifier avec Azure CLI.
3. Récupérer la dernière version du projet depuis GitHub et vérifier la disponibilité du CSV local.
4. Vérifier les ressources Azure existantes.
5. Exécuter le script `scripts/deploy.ps1`.
6. Vérifier la conformité des ressources, l’intégrité du fichier source et la connexion ADF. Exécuter l’ingestion séparément si nécessaire.
7. Effectuer les opérations de restauration manuelles encore nécessaires.
8. Reprendre le développement à partir de la dernière tâche validée.

La procédure détaillée est disponible dans [docs/restore.md](docs/restore.md).
