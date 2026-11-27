# Conception d'un pipeline de prévision de la consommation électrique sur Microsoft Azure

**État d’avancement au 27/11/2026 — ingestion, entraînement, évaluation et enregistrement du modèle validés.**

Le stockage ADLS Gen2 et la configuration Azure Data Factory ont été restaurés automatiquement après la réinitialisation. Le pipeline d'ingestion a été exécuté avec succès et le fichier cible a été vérifié par SHA-256. Le fichier brut `datalake/raw/2026/11/27/pjme-hourly.csv` est prêt pour Azure Machine Learning. Le workspace, le datastore, le dataset et le cluster CPU sont créés. Le pipeline d’entraînement est terminé, les métriques sont disponibles et le modèle est enregistré. L’inférence en temps réel reste à valider. Les sections relatives aux tests des 25 et 26 novembre conservent l'historique et renvoient aux résultats du 27 novembre.

## 1. Configuration de l'infrastructure Azure

### 1.1. Création du compte de stockage

Un compte de stockage Azure a été déployé afin de centraliser les données nécessaires au pipeline de prévision de la consommation électrique. Il constitue le point central de stockage des données destinées à Azure Data Factory et Azure Machine Learning.

![Déploiement initial du compte de stockage](screenshots/01-storage-account-deployment.png)

*Figure 1 — Déploiement initial du compte de stockage Azure.*

### 1.2. Configuration technique

| Paramètre | Valeur |
|---|---|
| Nom du compte | stconsumptionforecast |
| Région | North Europe |
| Type de compte | StorageV2 |
| Performance | Standard |
| Redondance | LRS |
| Espace de noms hiérarchique | Activé |
| Niveau d'accès | Hot |
| Transfert sécurisé | HTTPS |
| Version TLS minimale | 1.2 |
| Accès anonyme aux blobs | Désactivé |
| Chiffrement | Clés gérées par Microsoft |
| Suppression réversible des blobs et conteneurs | 7 jours |

### 1.3. Justification des choix techniques

- **North Europe :** respect des exigences géographiques du cahier des charges.
- **StorageV2 :** compatibilité avec les fonctionnalités nécessaires au stockage et au traitement des données.
- **Standard :** niveau de performance adapté au volume de données du projet.
- **LRS :** limitation des coûts grâce à une réplication locale des données.
- **Hierarchical Namespace :** activation des fonctionnalités Azure Data Lake Storage Gen2, notamment l'organisation hiérarchique des données et la gestion fine des droits d'accès.
- **Hot :** niveau d'accès adapté aux consultations fréquentes des données.
- **HTTPS et TLS 1.2 :** sécurisation des échanges entre les services.
- **Désactivation de l'accès anonyme :** prévention des accès anonymes aux blobs.
- **Suppression réversible :** protection contre certaines suppressions accidentelles de blobs et de conteneurs ; elle ne remplace pas une sauvegarde hors du compte.

### 1.4. Identification d'une anomalie de configuration

Lors de l'examen du template ARM, l'absence de la propriété `isHnsEnabled` a été identifiée. Une vérification dans Azure Portal a confirmé que l'espace de noms hiérarchique était désactivé. Cette configuration ne répondait pas aux exigences du cahier des charges concernant Azure Data Lake Storage Gen2.

![Espace de noms hiérarchique désactivé](screenshots/02-storage-account-hns-disabled.png)

*Figure 2 — Identification de l'anomalie de configuration.*

### 1.5. Correction et validation du template ARM

La propriété `"isHnsEnabled": true` a été ajoutée au template ARM du compte de stockage. Le template corrigé a été versionné sur GitHub, puis validé à l'aide de la commande `az deployment group validate`. Cette validation permet de détecter certaines erreurs de configuration avant le déploiement effectif des ressources.

![Validation du template ARM](screenshots/03-arm-template-validation-success.png)

*Figure 3 — Validation du template ARM avec Azure CLI.*

### 1.6. Redéploiement de l'infrastructure

Après avoir vérifié l'absence de conteneurs dans le compte de stockage initial, celui-ci a été supprimé puis recréé à partir du template ARM corrigé. Le redéploiement a été effectué avec Azure CLI en utilisant `az deployment group create` en mode incrémental. Cette opération constitue une première validation de la reproductibilité du déploiement de l'infrastructure.

![Redéploiement du compte de stockage](screenshots/04-storage-account-arm-redeployment.png)

*Figure 4 — Redéploiement du compte de stockage à partir du template ARM.*

### 1.7. Vérification de la configuration ADLS Gen2

Après le redéploiement, la configuration du compte de stockage a été vérifiée à l'aide d'Azure CLI. La propriété `isHnsEnabled` retourne la valeur `true`, confirmant l'activation de l'espace de noms hiérarchique.

![Activation de l'espace de noms hiérarchique](screenshots/05-storage-account-hns-enabled.png)

*Figure 5 — Vérification de l'activation des fonctionnalités ADLS Gen2.*

## 2. Automatisation et reproductibilité

### 2.1. Contrainte de l'environnement pédagogique

L'environnement Azure pédagogique est soumis à une réinitialisation quotidienne à 17h30. Cette contrainte nécessite une stratégie de sauvegarde et de restauration permettant de reprendre le développement sans reconfigurer manuellement l'ensemble des ressources.

### 2.2. Infrastructure as Code

Une approche Infrastructure as Code (IaC) a été adoptée afin de définir et de conserver les configurations de l'infrastructure Azure sous forme de fichiers versionnés :

- `infrastructure/storage-account/template.json`
- `infrastructure/storage-account/parameters.json`

Cette approche facilite la reproductibilité, la traçabilité et la maintenance de l'infrastructure.

### 2.3. Automatisation avec Azure CLI et PowerShell

Azure CLI a été installé et configuré afin de permettre la gestion des ressources Azure depuis un terminal. Un script PowerShell, disponible dans `scripts/deploy.ps1`, a été développé pour automatiser le déploiement du compte de stockage. Dans sa première version, le script assurait :

- La sélection de la souscription et la vérification de l'existence du groupe de ressources.
- La vérification de l'existence du compte de stockage.
- La validation du template ARM et le déploiement du compte s'il est absent.
- La vérification de la région, de la redondance et de l'espace de noms hiérarchique.
- La gestion des erreurs de déploiement.

Le script évite de recréer inutilement une ressource existante et interrompt son exécution lorsqu'une configuration non conforme est détectée.

### 2.4. Test initial du script de déploiement

Le 25/11/2026, le script PowerShell a été exécuté sur l'environnement Azure existant. Le test a vérifié la détection du compte de stockage existant ainsi que la conformité de sa configuration.

![Test initial du script de déploiement](screenshots/06-deployment-script-test.png)

*Figure 6 — Test du script PowerShell de déploiement et de vérification.*

Au moment de ce premier test, la restauration automatique après réinitialisation restait à valider. Le test réussi du 27/11 est présenté en section 8.

### 2.5. Versionnement et traçabilité

Git et GitHub sont utilisés pour conserver l'historique des modifications. Les templates ARM, scripts, documentation et preuves de réalisation sont versionnés afin de faciliter la reproduction du projet. Les données originales et les informations sensibles doivent être conservées séparément des fichiers versionnés.

| Document | Responsabilité |
|---|---|
| README.md | Présentation générale du projet |
| progress.md | Suivi des tâches et journal de bord |
| docs/report.md | Rapport technique du projet |
| docs/restore.md | Procédure de restauration |
| docs/azure-cli.md | Référence des commandes Azure CLI |
| docs/data_catalog.md | Catalogue et gouvernance des données |

## 3. Gestion des coûts

Dans le cadre de ce projet pédagogique, plusieurs décisions techniques ont été prises afin de limiter les coûts : utilisation du niveau de performance Standard et de la redondance LRS, déploiement progressif des ressources nécessaires, réutilisation des ressources existantes lorsqu'elles sont conformes et évitement des services supplémentaires non nécessaires.

L'accès à Azure Cost Management étant restreint par les permissions de la souscription pédagogique, les coûts réels n'ont pas pu être consultés. La stratégie repose donc sur la limitation de la consommation et l'optimisation de la configuration des ressources, sans garantie de gratuité.

## 4. Préparation du stockage et des données sources

### 4.1. Architecture des conteneurs

Le 26/11/2026, deux conteneurs ont été créés dans le compte ADLS Gen2 avec Azure CLI. Cette architecture sépare la source de données de la zone d'ingestion tout en évitant de créer un second compte de stockage.

| Conteneur | Fonction | État vérifié au 27/11 |
|---|---|---|
| source | Simuler la source externe et conserver le CSV original | Restauré ; CSV chargé et vérifié |
| datalake | Recevoir les données brutes ingérées par Azure Data Factory | Restauré ; CSV ingéré et vérifié |

Les conteneurs ont été créés sans activation de l'accès public et l'accès anonyme aux blobs est désactivé sur le compte. Les opérations de stockage sont effectuées avec l'authentification Microsoft Entra ID (`--auth-mode login`).

![Création des conteneurs](screenshots/07-storage-containers-created.png)

*Figure 7 — Vérification des conteneurs source et datalake avec Azure CLI.*

### 4.2. Organisation du Data Lake

```text
stconsumptionforecast/
├── source/
│   └── pjme-hourly.csv
└── datalake/
    └── raw/
        └── 2026/11/27/
            └── pjme-hourly.csv
```

Azure Data Factory copie le fichier original vers la zone brute selon le chemin dynamique `raw/YYYY/MM/DD/`, calculé à partir de la date UTC de déclenchement. Le chemin ci-dessus a été effectivement créé par le pipeline le 27/11, sans chargement manuel dans `datalake` (voir section 8).

### 4.3. Chargement du fichier CSV original

Le fichier local a été identifié dans `data/raw/` puis chargé avec `az storage blob upload` dans le conteneur `source`. Le nom de blob a été normalisé en `pjme-hourly.csv`, sans modifier le contenu du fichier. L'option `--overwrite false` empêche l'écrasement d'un blob existant.

| Paramètre / résultat | Valeur |
|---|---|
| Fichier local | `pjme-hourly-6951852bda3c4588058217-6b0301ed73529299939021.csv` |
| Nom du blob | `pjme-hourly.csv` |
| Conteneur | source |
| Taille locale | 4 070 265 octets |
| Taille Azure | 4 070 265 octets |
| Type de blob | BlockBlob |
| Type de contenu | text/csv |
| Niveau d'accès | Hot |
| Chiffrement côté serveur | Confirmé lors du chargement |
| Date du chargement | 26/11/2026 |

![Chargement du dataset source](screenshots/08-source-dataset-uploaded.png)

*Figure 8 — Chargement et vérification des propriétés du CSV source.*

### 4.4. Vérification de l'intégrité des données

La taille identique des fichiers local et Azure constitue un premier contrôle, mais ne suffit pas à prouver que leur contenu est identique. Une vérification SHA-256 a donc été mise en place dans le script PowerShell.

Le script télécharge une copie temporaire du blob, calcule son empreinte SHA-256 ainsi que celle du fichier original avec `Get-FileHash`, compare les valeurs et supprime la copie temporaire. Le test du 26/11/2026 a retourné deux empreintes identiques et le message `Dataset integrity verified successfully.`

Ce résultat fournit une preuve forte de l'identité des contenus du fichier local et du blob source. La validation structurelle du CSV a ensuite réussi le 26/11 (section 7.2) et l'intégrité du fichier ingéré par ADF a été vérifiée le 27/11 (section 8.3). L'analyse de la qualité métier reste nécessaire avant l'entraînement.

## 5. Extension du script de restauration

### 5.1. Nouvelles fonctionnalités

La version du 26/11/2026 de `scripts/deploy.ps1` conserve les opérations de déploiement ARM et ajoute :

- Vérification de la présence des templates et du fichier CSV local avant déploiement.
- Gestion centralisée des erreurs et des codes de sortie Azure CLI.
- Vérification de la désactivation de l'accès anonyme aux blobs au niveau du compte.
- Détection et création conditionnelle des conteneurs `source` et `datalake`.
- Détection et chargement conditionnel du blob source sans écrasement.
- Comparaison SHA-256 systématique et nettoyage du fichier temporaire.

Le script s'arrête en cas de configuration non conforme ou de divergence d'empreinte. Il ne supprime pas les ressources existantes et n'écrase pas le fichier source.

### 5.2. Résultats du test du 26/11/2026

| Contrôle | Résultat |
|---|---|
| Sélection de la souscription | Réussi |
| Détection du compte existant | Réussi |
| Vérification HNS, région, redondance et accès anonyme | Réussi |
| Détection du conteneur source | Réussi |
| Détection du conteneur datalake | Réussi |
| Détection du blob source | Réussi |
| Comparaison SHA-256 | Empreintes identiques |
| Création automatique en l'absence des ressources | Non testée le 26/11 ; réussie le 27/11 |
| Restauration du stockage après réinitialisation | Non testée le 26/11 ; réussie le 27/11 |

![Test du script de stockage étendu](screenshots/09-storage-automation-test.png)

*Figure 9 — Test de détection des ressources existantes et vérification SHA-256.*

### 5.3. Limites et procédure de reprise

Le script nécessite une souscription active, un groupe de ressources existant, les permissions de gestion et d'accès aux données, un nom de compte disponible si nécessaire et le CSV original conservé localement. Les branches de création et de chargement sont implémentées mais n'ont pas encore été exécutées automatiquement sur un environnement dépourvu des ressources lors du test présenté. Les opérations manuelles correspondantes avaient réussi. Le test automatique du stockage et d’ADF a ensuite réussi le 27/11 (section 8).

À ce stade du test de stockage, la restauration ADF et des ressources Azure ML n’avait pas encore été mise en œuvre. Les sections 7 et 8 décrivent respectivement la préparation puis la validation de la restauration ADF. La section 9 décrit la réalisation Azure ML. Les étapes détaillées sont décrites dans [restore.md](restore.md).

## 6. État du projet et gouvernance initiale

Le stockage ADLS Gen2 et l'ingestion sont opérationnels au 27/11. Le [catalogue de données](data_catalog.md) décrit le schéma validé du PJME, ses emplacements, sa traçabilité et les contrôles d'intégrité. L'authentification Entra ID, la désactivation de l'accès anonyme et le chiffrement contribuent à sécuriser le stockage, mais ne constituent pas à eux seuls une démonstration de conformité RGPD.

La section suivante présente la configuration ADF réalisée le 26/11/2026. Les résultats d’entraînement et les métriques sont présentés en section 9.

## 7. Configuration de l’ingestion avec Azure Data Factory

### 7.1. Déploiement et authentification

| Paramètre | Valeur |
|---|---|
| Factory | `adf-consumption-forecast-saibat` |
| Région | North Europe |
| État de provisionnement | Succeeded |
| Identité managée | SystemAssigned |
| Integration Runtime | AutoResolveIntegrationRuntime |
| Linked Service | `ls_adls_gen2` |
| Connecteur | Azure Data Lake Storage Gen2 |
| Authentification ADF | Clé de compte |

La factory a été créée avec l’extension `datafactory` d’Azure CLI et vérifiée le 26/11/2026.

![Déploiement ADF](screenshots/10-data-factory-deployment.png)

*Figure 10 — Création de la factory.*

L’attribution du rôle `Storage Blob Data Contributor` à l’identité managée a été refusée par la souscription pédagogique (`AuthorizationFailed` sur `Microsoft.Authorization/roleAssignments/write`). L’accès par clé de compte était activé ; l’utilisateur disposait de la permission de consulter les clés. Le Linked Service a été configuré par clé de compte dans ADF Studio, puis testé avec succès. Cette méthode donne des droits étendus sur le stockage ; elle doit respecter les règles de l’établissement et reste une alternative à l’identité managée avec des droits limités. Aucune valeur de clé ne doit être inscrite dans Git, les captures ou le rapport.

![Linked Service ADF](screenshots/11-adf-linked-service-created.png)

*Figure 11 — Linked Service ADLS Gen2.*

![Test de connexion](screenshots/12-adf-linked-service-connection-test.png)

*Figure 12 — Test de connexion au stockage.*

### 7.2. Validation de la structure du CSV

Le script `src/validation.py` analyse le fichier original avec la bibliothèque standard Python, sans le modifier. Il contrôle le schéma, la structure des lignes, les dates et les valeurs numériques.

| Contrôle | Résultat |
|---|---|
| Taille | 4 070 265 octets |
| Colonnes | Datetime, PJME_MW |
| Nombre de lignes hors en-tête | 145 366 |
| Lignes malformées | 0 |
| Valeurs manquantes | 0 |
| Dates invalides | 0 |
| Valeurs numériques invalides | 0 |
| Horodatages répétés (occurrences au-delà de la première) | 4 |
| Début de période | 2002-01-01 01:00:00 |
| Fin de période | 2018-08-03 00:00:00 |
| Validation structurelle | Réussie |

Les horodatages répétés devront être étudiés lors du prétraitement, notamment pour distinguer les doublons exacts, les mesures divergentes et les éventuels effets de changement d’heure. Le fuseau des observations et la régularité de la série ne sont pas établis par ce contrôle.

![Validation du CSV](screenshots/16-csv-structure-validation.png)

*Figure 13 — Résultat de la validation locale du CSV.*

### 7.3. Datasets et pipeline

| Élément | Configuration |
|---|---|
| Source | `ds_pjme_source` : `source/pjme-hourly.csv` |
| Destination | `ds_pjme_raw` : `datalake`, répertoire `@dataset().folderPath`, fichier `pjme-hourly.csv` |
| Format | Binary, sans compression |
| Paramètre destination | `folderPath` (String) |
| Pipeline | `pl_pjme_ingestion` |
| Activité | `copy_pjme_to_raw` (Copy Data) |
| Date de partitionnement | UTC, heure de déclenchement du pipeline |

Expression transmise au paramètre de destination :

```text
@concat('raw/', formatDateTime(pipeline().TriggerTime, 'yyyy/MM/dd'))
```

Une première configuration a mélangé la source et la destination dans `Binary1`, provoquant une erreur de validation sur `folderPath`. La correction consiste à disposer de deux datasets distincts, avec chemin fixe pour la source et paramètre uniquement sur la destination. L’export ARM final confirme les deux noms attendus ainsi que le pipeline et le Linked Service.

Le choix Binary évite la sérialisation et la transformation du fichier pendant la copie. La validation de structure est réalisée séparément. La copie ne doit pas supprimer le fichier source. Le chemin de destination dynamique est `datalake/raw/YYYY/MM/DD/pjme-hourly.csv` ; son fonctionnement a été vérifié le 27/11. Une relance à la même date cible le même fichier ; l’historisation de plusieurs versions le même jour n’est pas mise en œuvre.

### 7.4. Sauvegarde et reproductibilité ADF

L’export ARM local contient les quatre objets attendus. Le paramètre d’authentification `ls_adls_gen2_accountKey` est déclaré `secureString`, sans valeur par défaut. L’archive d’origine est à conserver dans un emplacement privé hors du dépôt ; son contenu intégral n’a pas été vérifié.

Un template autonome, `infrastructure/data-factory/template.json`, et ses paramètres sans secrets ont été préparés à partir de la configuration connue. Le template crée la factory et ses objets dépendants ; ARM récupère la clé actuelle avec `listKeys()` pendant le déploiement et la transmet au Linked Service sous forme `SecureString`. Aucun secret n’est renvoyé par les sorties du template. Le script `scripts/deploy.ps1` applique la configuration versionnée en mode incrémental après préparation du stockage. Ce template reconstruit ne constitue pas une copie exacte de l’export. Sa validation ARM, son déploiement et son fonctionnement ont été vérifiés le 27/11 ; voir section 8.

### 7.5. État des résultats

- Création ADF et test du Linked Service : réussis.
- Validation structurelle du CSV : réussie.
- Configuration du pipeline : exportée.
- Exécution réussie du pipeline : confirmée le 27/11.
- Intégrité SHA-256 du fichier cible : vérifiée le 27/11.
- Test du nouveau template et de la restauration automatique ADF : réussi le 27/11.
- Azure Machine Learning, entraînement et évaluation : validés le 27/11/2026 (voir section 9). Inférence en temps réel : à valider.

Références techniques : [format Binary](https://learn.microsoft.com/fr-fr/azure/data-factory/format-binary), [template ARM ADF](https://learn.microsoft.com/en-us/azure/data-factory/quickstart-create-data-factory-resource-manager-template), [fonctions ARM de ressources](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/template-functions-resource).

## 8. Validation de la restauration et de l’ingestion — 27/11/2026

### 8.1. Restauration après réinitialisation

Après réactivation de la souscription, le script `scripts/deploy.ps1` a restauré le compte de stockage, les conteneurs et le CSV source. Les empreintes SHA-256 du fichier local et du blob source sont identiques. Le script a validé et déployé le template ARM ADF, puis vérifié les quatre objets attendus. Une erreur initiale de stratégie d’exécution PowerShell (script téléchargé non signé) a été résolue avant l’exécution. La restauration du stockage et d’ADF est ainsi validée en conditions réelles ; Azure ML n’est pas encore couvert.

![Restauration automatique](screenshots/17-infrastructure-restoration-test.png)

*Figure 14 — Restauration du stockage et de la configuration ADF.*

### 8.2. Connexion et exécution du pipeline

Le test de connexion du Linked Service restauré `ls_adls_gen2` a réussi. Le pipeline `pl_pjme_ingestion` a ensuite été déclenché séparément par `az datafactory pipeline create-run` et suivi avec `az datafactory pipeline-run show`. Son état final est `Succeeded`.

![Connexion restaurée](screenshots/18-adf-restored-connection-test.png)

*Figure 15 — Test de connexion après restauration.*

![Exécution du pipeline](screenshots/19-adf-pipeline-run-success.png)

*Figure 16 — Exécution ADF réussie.*

### 8.3. Vérification du fichier ingéré

| Contrôle | Résultat |
|---|---|
| Date d’ingestion UTC | 27/11/2026 |
| Chemin cible | `datalake/raw/2026/11/27/pjme-hourly.csv` |
| Taille source et cible | 4 070 265 octets |
| Type MIME cible | `application/octet-stream` (copie Binary) |
| Nombre de lignes du fichier original | 145 366 |
| SHA-256 local / cible | Identique |

![Fichier ingéré](screenshots/20-adf-ingested-dataset.png)

*Figure 17 — Chemin daté et taille du fichier cible.*

Une copie temporaire du blob cible a été téléchargée avec Azure CLI et comparée au fichier original par `Get-FileHash -Algorithm SHA256`. Empreinte commune :

`4EB2B16D42BF07EC41AB55CB842191594CB69452725A6D3C0991658A628FDE84`

![Contrôle SHA-256](screenshots/21-adf-ingestion-integrity.png)

*Figure 18 — Vérification de l’intégrité du fichier ingéré.*

Ces résultats démontrent que la copie a conservé le contenu du fichier original et que le partitionnement par date de déclenchement fonctionne. Ils ne démontrent pas encore la qualité métier de la série ni la performance d’un modèle prédictif. La configuration Azure ML réalisée ensuite est décrite ci-dessous.


## 9. Azure ML — entraînement et résultats du 27/11/2026

### Infrastructure vérifiée

| Élément | Configuration / preuve |
|---|---|
| Workspace | `ml-consumption-forecast-saibat`, North Europe, provisionnement Succeeded |
| Services associés | Stockage de workspace, Key Vault, Application Insights, Log Analytics |
| Datastore | `ds_pjme_datalake`, Azure Blob Storage, `stconsumptionforecast/datalake`, clé de compte non versionnée |
| Dataset | `pjme_hourly_dataset`, version 1, Tabular (API v1), fichier brut daté du 27/11 |
| Compute | `cpu-cluster`, Standard_DS11_v2, CPU 2 vCPU / 14 Go, Dedicated, 0–1 nœud, délai 120 s |

### Pipeline Designer

Le pipeline Classic prebuilt `pl_pjme_forecasting` a été configuré et exécuté avec succès. Une branche indépendante `Summarize Data` produit les statistiques. La branche principale applique `Clean Missing Data` (suppression des lignes incomplètes, aucune valeur manquante détectée dans le CSV), `Remove Duplicate Rows` (toutes les colonnes), `Edit Metadata` (Datetime), `Execute Python Script` (tri chronologique et six variables calendaires), `Select Columns in Dataset` (Hour, Daysofweek, Month, Quarter, Year, Dayofyear, PJME_MW), puis `Split Data` (80/20 sans randomisation, configuration à vérifier dans le job). `Boosted Decision Tree Regression` alimente `Train Model` avec `PJME_MW` comme cible ; `Score Model` utilise la seconde partition ; `Evaluate Model` reçoit les prédictions. Le code Python est conservé dans `src/feature_engineering.py`.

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

![Workspace](screenshots/22-azure-ml-workspace-deployment.png)

*Figure 19 — Workspace et ressources associées.*

![Datastore](screenshots/23-azure-ml-datastore-created.png)

*Figure 20 — Datastore créé.*

![Dataset](screenshots/24-azure-ml-dataset-registered.png)

*Figure 21 — Dataset Tabular v1.*

![Compute](screenshots/25-azure-ml-compute-cluster.png)

*Figure 22 — Cluster CPU provisionné.*

![Validation](screenshots/26-azure-ml-training-pipeline-validation.png)

*Figure 23 — Validation du graphe.*

![Pipeline exécuté](screenshots/30-azure-ml-training-pipeline-success.png)

*Figure 24 — Exécution complète du pipeline (capture 30).*

![Métriques](screenshots/31-azure-ml-evaluation-metrics.png)

*Figure 25 — Métriques du modèle (capture 31).*

![Enregistrement](screenshots/32-azure-ml-model-registration.png)

*Figure 26 — Enregistrement du modèle version 1 (capture 32).*

![Sauvegarde](screenshots/33-azure-ml-model-backup.png)

*Figure 27 — Sauvegarde des artefacts (capture 33).*

## 10. Conclusion et périmètre validé

La chaîne Azure, de l'ingestion du CSV brut jusqu'au modèle entraîné, évalué et enregistré, est opérationnelle pour le traitement réalisé le 27/11. Le stockage et la configuration ADF ont fait l'objet d'une restauration réussie. Le modèle est conservé sous la forme ILearnerDotNet avec ses fichiers de scoring, de schéma et d'environnement. La création et le test d'un pipeline d'inférence temps réel, la vérification du contrat d'entrée sans la cible et la restauration complète de la chaîne ML restent des travaux à réaliser. La provenance, la licence et la conformité RGPD complète ne sont pas établies par les seuls contrôles techniques.
