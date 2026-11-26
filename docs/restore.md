# Procédure de restauration de l'environnement Azure

## 1. Contexte

L'environnement Azure pédagogique est soumis à une réinitialisation quotidienne à 17h30. Les configurations, les scripts de déploiement et les preuves sont conservés localement et versionnés sur GitHub. Les données originales doivent être conservées séparément hors d'Azure.

## 2. Prérequis

- Windows PowerShell et Azure CLI installés et accessibles.
- Accès à la souscription `formation-devops-simplon`, active.
- Groupe de ressources `saibat-mohammed-mehdi` existant et accessible.
- Permissions de gestion des ressources et de lecture/écriture des données de stockage (par exemple Storage Blob Data Contributor, selon les droits attribués).
- Disponibilité du nom de compte `stconsumptionforecast` si une recréation est nécessaire.
- Templates ARM et fichiers de paramètres du stockage et d’ADF présents dans le projet.
- Pour ADF : autorisation d’utiliser la clé de compte dans le cadre du projet, Shared Key autorisé et droit `Microsoft.Storage/storageAccounts/listKeys/action`.
- Copie locale du fichier original `data/raw/pjme-hourly-6951852bda3c4588058217-6b0301ed73529299939021.csv` (4 070 265 octets). Ce fichier n'est pas restauré par Git si les CSV sont ignorés.

## 3. Restauration quotidienne

Exécuter les commandes suivantes depuis la racine du projet, après réactivation de la souscription par l'administrateur.

### 3.1. Authentification et sélection de la souscription

```powershell
az login
az account set --subscription formation-devops-simplon
az account show --output table
```

### 3.2. Mise à jour du projet

Après sauvegarde des éventuelles modifications locales, récupérer la dernière version :

```powershell
git pull origin main
```

Vérifier la disponibilité du CSV original :

```powershell
Get-ChildItem -Path .\data\raw -Filter "*.csv" -File
```

En cas d'absence, récupérer le fichier original depuis la sauvegarde locale avant de poursuivre.

### 3.3. Vérification du groupe de ressources

```powershell
az group show --name saibat-mohammed-mehdi --output table
az resource list --resource-group saibat-mohammed-mehdi --output table
```

Si le groupe est absent ou inaccessible, demander sa restauration ou les permissions nécessaires à l'administrateur. Le script ne crée pas le groupe de ressources.

### 3.4. Restauration du stockage et de la configuration ADF

```powershell
.\scripts\deploy.ps1
```

Le script sélectionne la souscription, vérifie les fichiers locaux et le groupe, déploie le compte de stockage via ARM s'il manque, vérifie HNS, la région, la redondance et l'interdiction de l'accès anonyme. Il crée les conteneurs manquants et charge le CSV source uniquement s'il est absent. Il télécharge ensuite une copie temporaire du blob et compare les empreintes SHA-256. La copie temporaire est supprimée en fin de vérification.

Si une configuration existante est incorrecte ou si les empreintes diffèrent, le script s'arrête. Il ne supprime aucune ressource et n'écrase pas le blob source.

Le script applique ensuite le template ADF reconstruit en mode incrémental : factory, Linked Service, deux datasets et pipeline. Il obtient la clé via ARM `listKeys()` sans valeur statique. Il peut mettre à jour les objets ADF existants portant ces noms ; sauvegarder les modifications locales et celles effectuées dans Studio avant de le lancer. Aucun pipeline n’est déclenché automatiquement. Pour ne restaurer que le stockage :

```powershell
.\scripts\deploy.ps1 -SkipAdf
```

Le nouveau template ADF et le script étendu sont préparés mais non testés dans Azure. Après réactivation, valider le template avant le déploiement et comparer les paramètres avec la configuration exportée d’origine.

### 3.5. Vérification finale

```powershell
az storage account show `
    --name stconsumptionforecast `
    --resource-group saibat-mohammed-mehdi `
    --query isHnsEnabled --output tsv

az storage container list `
    --account-name stconsumptionforecast `
    --auth-mode login --output table

az storage blob list `
    --account-name stconsumptionforecast `
    --container-name source `
    --auth-mode login --output table
```

Résultats attendus : HNS `true`, conteneurs `source` et `datalake`, blob `pjme-hourly.csv` de 4 070 265 octets et message de réussite de la vérification SHA-256 dans le script.

## 4. Ressources prises en charge

| Élément | Mécanisme |
|---|---|
| Compte ADLS Gen2 | Template ARM et script PowerShell |
| Conteneurs source et datalake | Création conditionnelle Azure CLI |
| CSV original | Chargement conditionnel depuis le fichier local |
| Intégrité du CSV | Comparaison SHA-256 local/Azure |
| Configuration ADF | Template ARM autonome ; restauration à tester |

## 5. Ressources à intégrer progressivement

- Données ingérées dans `datalake/raw/YYYY/MM/DD/`.
- Azure Machine Learning Workspace, Compute Cluster, Datastore et Dataset.
- Pipelines d'entraînement et d'inférence, modèle et résultats.

## 6. Dépannage

| Symptôme | Action |
|---|---|
| Souscription désactivée ou groupe inaccessible | Vérifier auprès de l'administrateur ; ne pas contourner les permissions |
| `az` non reconnu | Vérifier `Get-Command az`, ouvrir un nouveau terminal et contrôler PATH |
| Template introuvable ou illisible | Vérifier les chemins absolus et la validité JSON |
| Erreur d'autorisation sur les blobs | Vérifier les rôles de données Entra ID et attendre leur propagation si récemment attribués |
| Nom du compte indisponible | Arrêter le déploiement et vérifier la disponibilité avec l'administrateur |
| CSV local manquant | Restaurer la copie originale hors d'Azure |
| Empreintes différentes | Ne pas écraser le blob ; identifier la divergence avant toute correction |

## 7. État des tests et limites

- 25/11/2026 : redéploiement manuel ARM réussi ; premier script testé sur le compte existant.
- 26/11/2026 : script étendu testé sur le compte, les deux conteneurs et le blob existants ; vérification SHA-256 réussie.
- Les branches automatiques de création des ressources et de chargement en cas d'absence restent à tester lors d'une restauration réelle.
- 26/11/2026 : export ADF et préparation du template autonome ; validation et exécution de la restauration ADF non réalisées. Le script ne relance pas l’ingestion ni ne restaure Azure ML. Une réinitialisation complète du projet reste à tester.

## 8. Sauvegarde avant la réinitialisation

Conserver une copie indépendante du CSV original, enregistrer les configurations et scripts, actualiser les documents et conserver les captures. Vérifier l'absence de secrets dans les fichiers versionnés avant tout commit et push. Le dépôt GitHub seul ne remplace pas une sauvegarde des données et des résultats.

## 9. Vérification et reprise de l’ingestion ADF

Conserver le ZIP d’export ADF original et ses JSON dans un dossier privé hors Git. Ne versionner que `infrastructure/data-factory/template.json` et `parameters.json` après contrôle. Le template reconstruit est autonome (factory incluse), contrairement à l’export inspecté qui liste uniquement les objets enfants. En cas de divergence, utiliser l’archive originale comme référence et corriger le template avant application.

```powershell
$adfTemplate = (Resolve-Path "infrastructure/data-factory/template.json").Path
$adfParameters = (Resolve-Path "infrastructure/data-factory/parameters.json").Path
az deployment group validate `
    --resource-group saibat-mohammed-mehdi `
    --template-file "$adfTemplate" --parameters "@$adfParameters" `
    --output none
```

Le stockage doit déjà être disponible. Vérifier le code de sortie. En cas de refus de `listKeys`, de Shared Key désactivé ou de restriction de politique, arrêter et contacter l’administrateur ; ne pas contourner les droits. Une fois la restauration réussie, ouvrir ADF Studio et tester `ls_adls_gen2`, vérifier les deux datasets et la configuration de `pl_pjme_ingestion`. Dans Monitor → Pipeline runs, vérifier les exécutions disponibles. S’il n’y a pas de copie réussie, déclencher manuellement le pipeline, puis comparer l’empreinte du fichier cible à celle du CSV original. Le partitionnement utilise la date UTC de déclenchement, donc la date du lendemain en cas de nouvelle ingestion le lendemain.

```powershell
az storage blob list `
    --account-name stconsumptionforecast `
    --container-name datalake --auth-mode login --output table
```

Vérifier le chemin exact renvoyé, la taille et le contenu (SHA-256) avant de créer le Dataset Azure ML. Ne pas déclarer l’ingestion réussie sans résultat de Monitor et contrôle du fichier.
