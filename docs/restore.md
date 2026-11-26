# Procédure de restauration de l'environnement Azure

## 1. Contexte

L'environnement Azure pédagogique est soumis à une réinitialisation quotidienne à 17h30. Les configurations, les scripts de déploiement et les preuves sont conservés localement et versionnés sur GitHub. Les données originales doivent être conservées séparément hors d'Azure.

## 2. Prérequis

- Windows PowerShell et Azure CLI installés et accessibles.
- Accès à la souscription `formation-devops-simplon`, active.
- Groupe de ressources `saibat-mohammed-mehdi` existant et accessible.
- Permissions de gestion des ressources et de lecture/écriture des données de stockage (par exemple Storage Blob Data Contributor, selon les droits attribués).
- Disponibilité du nom de compte `stconsumptionforecast` si une recréation est nécessaire.
- Templates ARM et fichier de paramètres présents dans le projet.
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

### 3.4. Restauration du stockage

```powershell
.\scripts\deploy.ps1
```

Le script sélectionne la souscription, vérifie les fichiers locaux et le groupe, déploie le compte de stockage via ARM s'il manque, vérifie HNS, la région, la redondance et l'interdiction de l'accès anonyme. Il crée les conteneurs manquants et charge le CSV source uniquement s'il est absent. Il télécharge ensuite une copie temporaire du blob et compare les empreintes SHA-256. La copie temporaire est supprimée en fin de vérification.

Si une configuration existante est incorrecte ou si les empreintes diffèrent, le script s'arrête. Il ne supprime aucune ressource et n'écrase pas le blob source.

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

## 5. Ressources à intégrer progressivement

- Azure Data Factory, Linked Services, datasets et pipeline Copy Data.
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
- Le script ne restaure pas encore les données ingérées ni ADF ou Azure ML. Une réinitialisation complète du projet ne peut donc pas encore être considérée comme maîtrisée.

## 8. Sauvegarde avant la réinitialisation

Conserver une copie indépendante du CSV original, enregistrer les configurations et scripts, actualiser les documents et conserver les captures. Vérifier l'absence de secrets dans les fichiers versionnés avant tout commit et push. Le dépôt GitHub seul ne remplace pas une sauvegarde des données et des résultats.
