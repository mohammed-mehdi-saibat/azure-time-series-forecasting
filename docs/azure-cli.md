# Référence des commandes Azure CLI

Référence actualisée le 27/11/2026 après validation de l’ingestion ADF, de l’entraînement et de l’enregistrement du modèle Azure ML. Les exemples multilignes sont destinés à Windows PowerShell (accent grave en fin de ligne). Sous Bash, utiliser la barre oblique inverse `\` à la place du caractère de continuation PowerShell et adapter les chemins et les variables.

## 1. Authentification et souscription

| Commande | Description |
|---|---|
| `az --version` | Vérifier l'installation d'Azure CLI |
| `az login` | S'authentifier auprès d'Azure |
| `az account show` | Consulter la souscription active |
| `az account set` | Sélectionner une souscription |

```powershell
az account set --subscription formation-devops-simplon
az account show --output table
```

## 2. Gestion des ressources

| Commande | Description |
|---|---|
| `az group show` | Consulter un groupe de ressources |
| `az resource list` | Lister les ressources Azure |
| `az storage account show` | Consulter un compte de stockage |
| `az storage account delete` | Supprimer un compte de stockage ; opération destructive |

```powershell
az resource list --resource-group saibat-mohammed-mehdi --output table
az storage account show `
    --name stconsumptionforecast `
    --resource-group saibat-mohammed-mehdi `
    --query isHnsEnabled --output tsv
```

## 3. Infrastructure as Code

| Commande | Description |
|---|---|
| `az deployment group validate` | Valider un template ARM sans déployer les ressources |
| `az deployment group create` | Déployer les ressources définies dans un template ARM |

```powershell
$template = (Resolve-Path "infrastructure/storage-account/template.json").Path
$parameters = (Resolve-Path "infrastructure/storage-account/parameters.json").Path

az deployment group validate `
    --resource-group saibat-mohammed-mehdi `
    --template-file "$template" --parameters "@$parameters"

az deployment group create `
    --name storage-account-deployment `
    --resource-group saibat-mohammed-mehdi `
    --template-file "$template" --parameters "@$parameters" `
    --mode Incremental
```

La validation ne garantit pas à elle seule le succès du déploiement. La création peut entraîner des coûts.

## 4. Gestion des conteneurs

| Commande | Description |
|---|---|
| `az storage container create` | Créer un conteneur |
| `az storage container exists` | Vérifier son existence |
| `az storage container list` | Lister les conteneurs |

```powershell
az storage container create `
    --account-name stconsumptionforecast --name source --auth-mode login

az storage container create `
    --account-name stconsumptionforecast --name datalake --auth-mode login

az storage container exists `
    --account-name stconsumptionforecast --name source `
    --auth-mode login --query exists --output tsv

az storage container list `
    --account-name stconsumptionforecast --auth-mode login --output table
```

## 5. Gestion des blobs

| Commande | Description |
|---|---|
| `az storage blob upload` | Charger un fichier local dans Azure Storage |
| `az storage blob list` | Lister les blobs d'un conteneur |
| `az storage blob exists` | Vérifier l'existence d'un blob |
| `az storage blob show` | Consulter ses propriétés |
| `az storage blob download` | Télécharger une copie d'un blob |

```powershell
$csvPath = (Resolve-Path "data/raw/pjme-hourly-6951852bda3c4588058217-6b0301ed73529299939021.csv").Path

az storage blob upload `
    --account-name stconsumptionforecast `
    --container-name source --name pjme-hourly.csv `
    --file "$csvPath" --content-type text/csv `
    --auth-mode login --overwrite false

az storage blob list `
    --account-name stconsumptionforecast `
    --container-name source --auth-mode login --output table

az storage blob exists `
    --account-name stconsumptionforecast `
    --container-name source --name pjme-hourly.csv `
    --auth-mode login --query exists --output tsv
```

Le chargement est effectué uniquement si le blob est absent par `scripts/deploy.ps1`. Pour les commandes manuelles, vérifier chaque code de sortie avant de poursuivre.

## 6. Vérification de l'intégrité avec PowerShell

```powershell
$tempFile = Join-Path ([System.IO.Path]::GetTempPath()) "$([guid]::NewGuid()).csv"
try {
    az storage blob download `
        --account-name stconsumptionforecast `
        --container-name source --name pjme-hourly.csv `
        --file "$tempFile" --auth-mode login --output none
    if ($LASTEXITCODE -ne 0) { throw "Échec du téléchargement." }
    $localHash = (Get-FileHash -LiteralPath $csvPath -Algorithm SHA256).Hash
    $azureHash = (Get-FileHash -LiteralPath $tempFile -Algorithm SHA256).Hash
    if ($localHash -ne $azureHash) { throw "Empreintes différentes." }
    Write-Host "Intégrité vérifiée : $localHash"
} finally {
    if (Test-Path -LiteralPath $tempFile) {
        Remove-Item -LiteralPath $tempFile -Force
    }
}
```

`Get-FileHash` est une commande PowerShell, pas une commande Azure CLI. Sous Linux Bash, l'équivalent pour calculer une empreinte SHA-256 est `sha256sum fichier.csv`.

## 7. Paramètres importants

| Paramètre | Description |
|---|---|
| `--resource-group` | Groupe de ressources cible |
| `--template-file` | Chemin du template ARM |
| `--parameters` | Paramètres du déploiement |
| `--output table` | Affichage sous forme de tableau |
| `--output json` | Affichage au format JSON |
| `--output tsv` | Valeurs séparées par des tabulations |
| `--output none` | Masquer la sortie normale |
| `--query` | Filtrage des résultats avec JMESPath |
| `--mode Incremental` | Déploiement incrémental |
| `--auth-mode login` | Authentification via Microsoft Entra ID |
| `--account-name` | Nom du compte de stockage |
| `--container-name` | Nom du conteneur d'un blob |
| `--name` | Nom de la ressource ciblée |
| `--file` | Chemin du fichier local |
| `--content-type` | Type MIME du blob |
| `--overwrite false` | Ne pas écraser un blob existant |

## 8. Problèmes rencontrés

- Blocage du script PowerShell téléchargé le 27/11 (`PSSecurityException`) : vérifier `Get-ExecutionPolicy -List` ; si la politique l’autorise et après vérification du fichier, utiliser `Unblock-File -LiteralPath ".\scripts\deploy.ps1"`. Ne pas contourner les politiques de l’administrateur.
- Variable PATH non actualisée dans PowerShell : rouvrir le terminal et vérifier `Get-Command az`.
- Erreur de lecture du template : vérification du JSON avec `ConvertFrom-Json`, puis réussite avec les chemins absolus ; cause exacte non isolée.
- Interprétation des parenthèses JMESPath par le lanceur Windows : utilisation de PowerShell pour compter les conteneurs.

```powershell
$containers = az storage container list `
    --account-name stconsumptionforecast --auth-mode login --output json |
    ConvertFrom-Json
$containers.Count
```

Ne pas interpréter un résultat vide comme une absence de ressources si la commande a échoué. Vérifier `$LASTEXITCODE`.

## 9. Automatisation et sécurité

```powershell
.\scripts\deploy.ps1
```

Le script vérifie les codes de sortie Azure CLI, détecte les ressources existantes, crée les ressources manquantes et compare les empreintes du CSV. Ne pas inclure de clés de stockage, de jetons ou de secrets dans Git. L'authentification Entra nécessite les permissions de données appropriées.

## 10. Azure Data Factory

```powershell
az extension add --name datafactory
az extension show --name datafactory --output table
az datafactory create `
    --resource-group saibat-mohammed-mehdi `
    --name adf-consumption-forecast-saibat --location northeurope
az datafactory show `
    --resource-group saibat-mohammed-mehdi `
    --name adf-consumption-forecast-saibat `
    --query provisioningState --output tsv
```

La création et le contrôle de la factory ont réussi le 26/11/2026. La commande `create` peut entraîner des coûts.

## 11. Authentification du Linked Service

```powershell
az storage account show --name stconsumptionforecast `
    --resource-group saibat-mohammed-mehdi `
    --query allowSharedKeyAccess --output tsv
az storage account keys list --account-name stconsumptionforecast `
    --resource-group saibat-mohammed-mehdi --query "[].keyName" --output table
```

La deuxième commande n’affiche que les noms des clés. Ne jamais supprimer le filtre pour partager la sortie. L’attribution du rôle RBAC à l’identité managée a été refusée (`AuthorizationFailed`). Le Linked Service a été créé par clé de compte dans Studio ; respecter la politique pédagogique et préférer une identité managée à droits limités lorsque possible. L’extension de restauration utilise `listKeys()` dans ARM, sans valeur de clé enregistrée dans Git ou passée en argument CLI.

## 12. Validation et déploiement ADF

Le template autonome et ses paramètres reconstruits se trouvent dans `infrastructure/data-factory/`. Ils ont été validés et déployés avec succès le 27/11 ; la validation locale JSON ne remplace pas la validation Azure. Ne pas versionner l’export brut non audité.

```powershell
$adfTemplate = (Resolve-Path "infrastructure/data-factory/template.json").Path
$adfParameters = (Resolve-Path "infrastructure/data-factory/parameters.json").Path
az deployment group validate `
    --resource-group saibat-mohammed-mehdi `
    --template-file "$adfTemplate" --parameters "@$adfParameters" --output none
```

Le script `deploy.ps1` valide et applique ensuite le template en mode incrémental. Utiliser `-SkipAdf` pour restaurer seulement le stockage sans modifier ADF. Le script ne déclenche pas le pipeline. La restauration de la configuration ADF puis l’exécution distincte du pipeline ont réussi le 27/11.

## 13. Validation CSV et vérification de l’ingestion

```powershell
python .\src\validation.py
az storage blob list --account-name stconsumptionforecast `
    --container-name datalake --auth-mode login --output table
```

Le contrôle Python est local. Vérifier les exécutions dans ADF Studio → Monitor → Pipeline runs. Le fichier attendu se trouve sous `raw/YYYY/MM/DD/pjme-hourly.csv`, selon la date UTC de l’exécution. Télécharger la copie cible dans un fichier temporaire et comparer son SHA-256 au fichier original avant de poursuivre. L’exécution et le contrôle SHA-256 cible ont réussi le 27/11/2026.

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

## 14. Stratégie d’exécution PowerShell

`Get-ExecutionPolicy -List` permet de diagnostiquer un blocage de script. Si le fichier téléchargé a été vérifié et que la politique l’autorise, `Unblock-File -LiteralPath ".\scripts\deploy.ps1"` retire son marquage Internet sans modifier la stratégie d’exécution. Ne pas contourner une stratégie imposée par l’administrateur.

## 15. Azure Machine Learning (CLI v2)

```powershell
$rg = "saibat-mohammed-mehdi"
$ws = "ml-consumption-forecast-saibat"
$jobId = "882c6469-6219-41f2-93f0-d716ae4034ee"
az extension add --name ml
az ml workspace create --name $ws -g $rg --location northeurope
az ml workspace show --name $ws -g $rg -o table
az ml compute create --name cpu-cluster --type amlcompute --size Standard_DS11_v2 --min-instances 0 --max-instances 1 --idle-time-before-scale-down 120 --tier dedicated -g $rg -w $ws
az ml compute show --name cpu-cluster -g $rg -w $ws -o json
az ml compute list-nodes --name cpu-cluster -g $rg -w $ws -o table
az ml job show --name $jobId -g $rg -w $ws --query status -o tsv
az ml job list --parent-job-name $jobId -g $rg -w $ws --query "[].{Component:display_name,Status:status}" -o table
```

Les commandes de création ne doivent être utilisées que si les ressources sont absentes. Un job `Queued` attend des ressources ; vérifier le quota et l'état des nœuds. Le dataset Tabular v1 et le graphe Classic prebuilt sont configurés via Studio. `scripts/backup-ml.ps1` conserve les métadonnées privées ; `scripts/deploy.ps1 -IncludeMl` restaure optionnellement le workspace et le cluster (non testé). Aucun secret ne doit être publié.

Références : [Workspace CLI](https://learn.microsoft.com/cli/azure/ml/workspace), [Compute CLI](https://learn.microsoft.com/cli/azure/ml/compute), [Jobs CLI](https://learn.microsoft.com/cli/azure/ml/job), [Designer](https://learn.microsoft.com/azure/machine-learning/concept-designer).

## 16. Vérification et sauvegarde du modèle

```powershell
$rg = "saibat-mohammed-mehdi"
$ws = "ml-consumption-forecast-saibat"
$jobId = "882c6469-6219-41f2-93f0-d716ae4034ee"
az ml job show --name $jobId -g $rg -w $ws --query status -o tsv
az ml model show --name forecastingmodelv1 --version 1 -g $rg -w $ws -o json
az ml model download --name forecastingmodelv1 --version 1 -g $rg -w $ws --download-path ".\models"
```

Le job de référence est `Completed`. Le téléchargement a été réalisé et les artefacts sont conservés ; il ne constitue pas un test d'inférence.
