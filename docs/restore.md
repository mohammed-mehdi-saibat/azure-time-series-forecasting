# Procédure de restauration de l'environnement Azure

**État au 27/11/2026 :** la restauration du stockage et de la configuration ADF a été testée avec succès après réinitialisation. La connexion et l’ingestion déclenchée séparément ont également réussi, avec contrôle SHA-256 du fichier cible. Une extension optionnelle pour le workspace et le cluster est fournie, mais reste à tester ; les autres éléments Azure ML se restaurent manuellement.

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

Le template ADF et le script étendu ont été validés et déployés avec succès le 27/11/2026 après réactivation. Le script ne déclenche pas automatiquement l’ingestion.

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
| Configuration ADF | Template ARM autonome ; restauration testée le 27/11 |

## 5. Ressources et opérations non couvertes par le script

- Exécution de l’ingestion : opération séparée par choix, documentée en section 9 et validée le 27/11.
- Datastore et Dataset Azure ML ; workspace et cluster sont couverts par l’extension optionnelle non testée (`-IncludeMl`).
- Pipelines d'entraînement et d'inférence, modèle et résultats.

## 6. Dépannage

| Symptôme | Action |
|---|---|
| Souscription désactivée ou groupe inaccessible | Vérifier auprès de l'administrateur ; ne pas contourner les permissions |
| Script PowerShell téléchargé non signé | Vérifier `Get-ExecutionPolicy -List` ; si la politique le permet et après contrôle du fichier, `Unblock-File -LiteralPath ".\scripts\deploy.ps1"` ; ne pas contourner une politique administrateur |
| `az` non reconnu | Vérifier `Get-Command az`, ouvrir un nouveau terminal et contrôler PATH |
| Template introuvable ou illisible | Vérifier les chemins absolus et la validité JSON |
| Erreur d'autorisation sur les blobs | Vérifier les rôles de données Entra ID et attendre leur propagation si récemment attribués |
| Nom du compte indisponible | Arrêter le déploiement et vérifier la disponibilité avec l'administrateur |
| CSV local manquant | Restaurer la copie originale hors d'Azure |
| Empreintes différentes | Ne pas écraser le blob ; identifier la divergence avant toute correction |

## 7. État des tests et limites

- 25/11/2026 : redéploiement manuel ARM réussi ; premier script testé sur le compte existant.
- 26/11/2026 : script étendu testé sur le compte, les deux conteneurs et le blob existants ; vérification SHA-256 réussie.
- 26/11/2026 : export ADF et préparation du template autonome ; sa validation était prévue pour le lendemain.
- 27/11/2026 : branches de création et de chargement testées avec succès après réinitialisation.
- 27/11/2026 : restauration ADF réussie, connexion vérifiée, pipeline déclenché séparément avec succès et SHA-256 cible identique. La restauration automatique complète d’Azure ML n’a pas été testée ; la reproductibilité complète du projet reste à démontrer.

## 8. Sauvegarde avant la réinitialisation

Conserver une copie indépendante du CSV original, enregistrer les configurations et scripts, actualiser les documents et conserver les captures. Vérifier l'absence de secrets dans les fichiers versionnés avant tout commit et push. Le dépôt GitHub seul ne remplace pas une sauvegarde des données et des résultats.

## 9. Vérification et reprise de l’ingestion ADF

Conserver le ZIP d’export ADF original et ses JSON dans un dossier privé exclu de Git, avec une copie de sauvegarde indépendante hors du dépôt. Ne versionner que `infrastructure/data-factory/template.json` et `parameters.json` après contrôle. Le template reconstruit est autonome (factory incluse), contrairement à l’export inspecté qui liste uniquement les objets enfants. En cas de divergence, utiliser l’archive originale comme référence et corriger le template avant application.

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

### Exécution et suivi via Azure CLI

```powershell
$runId = az datafactory pipeline create-run `
    --resource-group saibat-mohammed-mehdi `
    --factory-name adf-consumption-forecast-saibat `
    --name pl_pjme_ingestion --query runId --output tsv
if ($LASTEXITCODE -ne 0 -or -not $runId) { throw "Échec du déclenchement." }

az datafactory pipeline-run show `
    --resource-group saibat-mohammed-mehdi `
    --factory-name adf-consumption-forecast-saibat `
    --run-id $runId --query status --output tsv
```

Répéter uniquement la commande de suivi jusqu’à `Succeeded`, `Failed` ou `Cancelled`. En cas d’échec, examiner le détail de l’exécution. Le 27/11, le statut final était `Succeeded`.

### Contrôle SHA-256 du fichier ingéré

Adapter `$blobPath` au chemin réellement observé dans le conteneur `datalake` après chaque exécution.

```powershell
$localFile = (Resolve-Path "data/raw/pjme-hourly-6951852bda3c4588058217-6b0301ed73529299939021.csv").Path
$blobPath = "raw/2026/11/27/pjme-hourly.csv"
$tempFile = Join-Path $env:TEMP "$([guid]::NewGuid()).csv"
try {
    az storage blob download `
        --account-name stconsumptionforecast --container-name datalake `
        --name $blobPath --file "$tempFile" --auth-mode login --output none
    if ($LASTEXITCODE -ne 0) { throw "Échec du téléchargement." }
    $localHash = (Get-FileHash -LiteralPath $localFile -Algorithm SHA256).Hash
    $ingestedHash = (Get-FileHash -LiteralPath $tempFile -Algorithm SHA256).Hash
    Write-Host "Local SHA256: $localHash"
    Write-Host "Ingested SHA256: $ingestedHash"
    if ($localHash -ne $ingestedHash) { throw "Empreintes différentes." }
    Write-Host "INGESTION INTEGRITY VERIFIED"
} finally {
    if (Test-Path -LiteralPath $tempFile) { Remove-Item -LiteralPath $tempFile -Force }
}
```

## 10. Restauration Azure ML (extension non testée)

Ne pas relancer le déploiement pendant un job actif. Après réinitialisation, installer l'extension `az extension add --name ml` si nécessaire, puis exécuter `./scripts/deploy.ps1 -IncludeMl` depuis la racine. Sans option, le script conserve le comportement stockage + ADF déjà testé. L'option crée le workspace et le cluster seulement s'ils sont absents et vérifie leurs paramètres. Ne lance aucun entraînement.

1. Exécuter ADF séparément et vérifier le chemin daté réel et le SHA-256 cible (section 9).
2. Dans Studio, recréer `ds_pjme_datalake` (Azure Blob Storage, `stconsumptionforecast`, conteneur `datalake`, clé de compte autorisée). Ne jamais afficher, versionner ou exporter la clé. Récupération via `az storage account keys list --account-name stconsumptionforecast --resource-group saibat-mohammed-mehdi --query "[0].value" -o tsv | Set-Clipboard` ; coller dans Studio puis `Set-Clipboard -Value ""`.
3. Créer `pjme_hourly_dataset` en Tabular v1 depuis ce datastore. Sélectionner le fichier de la date d'ingestion réelle (27/11/2026 pour le test documenté), CSV délimité par virgules, UTF-8, mêmes en-têtes, aucune ligne ignorée, inclure Datetime (format `%Y-%m-%d %H:%M:%S`) et PJME_MW (Decimal), exclure Path. Ne pas désactiver la validation.
4. Reconstituer Classic prebuilt dans Designer avec `pipelines/training/pipeline-spec.json` et `src/feature_engineering.py`. Valider, choisir `cpu-cluster`, soumettre et contrôler les résultats. Les exports CLI ne constituent pas une définition Designer portable garantie.
5. Le script `scripts/backup-ml.ps1` permet de sauvegarder les métadonnées dans un dossier privé voisin du dépôt. Vérifier les fichiers non vides et les garder hors Git. Télécharger les résultats et artefacts du modèle séparément une fois disponibles.

Le quota régional peut empêcher l'allocation d'un nœud malgré un provisionnement réussi. Ne pas modifier les ressources d'autres étudiants. La restauration complète et l'inférence restent à valider.

## 11. Sauvegarde et reprise du modèle entraîné

Le modèle `forecastingmodelv1:1` est enregistré et sauvegardé dans `models/forecastingmodelv1/trained_model_outputs/`. Le format est ILearnerDotNet (`data.ilearner`), accompagné de `score.py`, `conda_env.yaml`, `_schema.json` et des métadonnées. Conserver l'arborescence complète et vérifier que les fichiers sont non vides.

Pour récupérer le modèle tant que le workspace existe :

```powershell
az ml model download --name forecastingmodelv1 --version 1 `
    --resource-group saibat-mohammed-mehdi `
    --workspace-name ml-consumption-forecast-saibat `
    --download-path ".\models"
Get-ChildItem .\models -Recurse -File | Select-Object Name,Length
```

Après réinitialisation, recréer le workspace et vérifier les droits. Dans Studio, enregistrer les artefacts locaux comme modèle personnalisé uniquement si la version n'existe pas ; conserver le dossier parent contenant `trained_model_outputs` afin de respecter le chemin attendu par `score.py`. Contrôler l'environnement et le contrat de scoring. Cette procédure de réenregistrement local et de déploiement n'a pas été testée. Ne pas assimiler un modèle enregistré à un endpoint fonctionnel.
