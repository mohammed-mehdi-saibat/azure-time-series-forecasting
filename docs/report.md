# Conception d'un pipeline de prévision de la consommation électrique sur Microsoft Azure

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

La restauration automatique après une réinitialisation complète de l'environnement reste à valider.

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

| Conteneur | Fonction | État au 26/11 |
|---|---|---|
| source | Simuler la source externe et conserver le CSV original | Créé ; CSV chargé |
| datalake | Recevoir les données brutes ingérées par Azure Data Factory | Créé ; ingestion à réaliser |

Les conteneurs ont été créés sans activation de l'accès public et l'accès anonyme aux blobs est désactivé sur le compte. Les opérations de stockage sont effectuées avec l'authentification Microsoft Entra ID (`--auth-mode login`).

![Création des conteneurs](screenshots/07-storage-containers-created.png)

*Figure 7 — Vérification des conteneurs source et datalake avec Azure CLI.*

### 4.2. Organisation prévue du Data Lake

```text
stconsumptionforecast/
├── source/
│   └── pjme-hourly.csv                 [disponible]
└── datalake/                          [conteneur disponible]
    └── raw/                           [prévu]
        └── YYYY/MM/DD/
            └── pjme-hourly.csv         [prévu]
```

Azure Data Factory devra copier le fichier original vers la zone brute dans un répertoire correspondant à la date d'ingestion. Aucun chargement manuel n'a été réalisé dans `datalake` à cette étape. La création et l'alimentation du chemin daté seront effectuées par le pipeline ADF.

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

Ce résultat fournit une preuve forte de l'identité des contenus du fichier local et du blob source. La validation du schéma, la qualité métier et l'intégrité des données après leur ingestion par ADF restent à vérifier.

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
| Création automatique en l'absence des ressources | À tester |
| Restauration complète après réinitialisation | À tester |

![Test du script de stockage étendu](screenshots/09-storage-automation-test.png)

*Figure 9 — Test de détection des ressources existantes et vérification SHA-256.*

### 5.3. Limites et procédure de reprise

Le script nécessite une souscription active, un groupe de ressources existant, les permissions de gestion et d'accès aux données, un nom de compte disponible si nécessaire et le CSV original conservé localement. Les branches de création et de chargement sont implémentées mais n'ont pas encore été exécutées automatiquement sur un environnement dépourvu des ressources lors du test présenté. Les opérations manuelles correspondantes ont réussi.

La restauration du pipeline ADF, des données ingérées, des ressources Azure ML, du modèle et des résultats reste à mettre en œuvre. Les étapes détaillées sont décrites dans [restore.md](restore.md).

## 6. État du projet et gouvernance initiale

Le stockage ADLS Gen2 et la source du pipeline sont préparés. Une première version du [catalogue de données](data_catalog.md) décrit le schéma attendu du PJME, ses emplacements, sa traçabilité et les premiers contrôles d'intégrité. L'authentification Entra ID, la désactivation de l'accès anonyme et le chiffrement contribuent à sécuriser le stockage, mais ne constituent pas à eux seuls une démonstration de conformité RGPD.

Les prochaines étapes sont le déploiement d'Azure Data Factory, la configuration des Linked Services et des datasets, la validation du CSV, puis l'ingestion dans la zone brute datée. Azure Machine Learning, l'évaluation du modèle et l'inférence seront réalisés ensuite. Aucun résultat d'entraînement ni aucune métrique de prévision n'est encore disponible.
