param([switch]$SkipAdf, [switch]$IncludeMl)
if ($SkipAdf -and $IncludeMl) { throw "Use -IncludeMl without -SkipAdf." }
$ErrorActionPreference = "Stop"

# Azure configuration
$subscription = "formation-devops-simplon"
$resourceGroup = "saibat-mohammed-mehdi"
$storageAccount = "stconsumptionforecast"
$factoryName = "adf-consumption-forecast-saibat"
$sourceContainer = "source"
$datalakeContainer = "datalake"
$blobName = "pjme-hourly.csv"

# Project paths
$projectRoot = Split-Path -Parent $PSScriptRoot
$template = Join-Path $projectRoot "infrastructure/storage-account/template.json"
$parameters = Join-Path $projectRoot "infrastructure/storage-account/parameters.json"
$adfTemplate = Join-Path $projectRoot "infrastructure/data-factory/template.json"
$adfParameters = Join-Path $projectRoot "infrastructure/data-factory/parameters.json"
$csvPath = Join-Path $projectRoot "data/raw/pjme-hourly-6951852bda3c4588058217-6b0301ed73529299939021.csv"

function Invoke-AzureCli {
    param([string[]]$Arguments)
    $result = & az @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Azure CLI command failed: $($Arguments -join ' ')"
    }
    return $result
}

function Deploy-ArmTemplate {
    param([string]$Name, [string]$TemplatePath, [string]$ParametersPath)
    Write-Host "Validating $Name..." -ForegroundColor Cyan
    Invoke-AzureCli -Arguments @(
        "deployment", "group", "validate", "--resource-group", $resourceGroup,
        "--template-file", $TemplatePath, "--parameters", "@$ParametersPath", "--output", "none"
    )
    Write-Host "Deploying $Name..." -ForegroundColor Cyan
    Invoke-AzureCli -Arguments @(
        "deployment", "group", "create", "--name", $Name, "--resource-group", $resourceGroup,
        "--template-file", $TemplatePath, "--parameters", "@$ParametersPath",
        "--mode", "Incremental", "--output", "none"
    )
}

$requiredFiles = @($template, $parameters, $csvPath)
if (-not $SkipAdf) { $requiredFiles += @($adfTemplate, $adfParameters) }
foreach ($file in $requiredFiles) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "Required file not found: $file" }
}

Write-Host "Selecting Azure subscription..." -ForegroundColor Cyan
Invoke-AzureCli -Arguments @("account", "set", "--subscription", $subscription)
Invoke-AzureCli -Arguments @("group", "show", "--name", $resourceGroup, "--output", "none")
$resources = Invoke-AzureCli -Arguments @("resource", "list", "--resource-group", $resourceGroup, "--output", "json") | ConvertFrom-Json
$existingStorage = $resources | Where-Object {
    $_.name -eq $storageAccount -and $_.type -eq "Microsoft.Storage/storageAccounts"
}
if (-not $existingStorage) {
    Deploy-ArmTemplate -Name "storage-account-deployment" -TemplatePath $template -ParametersPath $parameters
} else { Write-Host "Storage account already exists." -ForegroundColor Yellow }

$storage = Invoke-AzureCli -Arguments @(
    "storage", "account", "show", "--name", $storageAccount, "--resource-group", $resourceGroup, "--output", "json"
) | ConvertFrom-Json
if ($storage.isHnsEnabled -ne $true -or $storage.location -ne "northeurope" -or
    $storage.sku.name -ne "Standard_LRS" -or $storage.allowBlobPublicAccess -ne $false) {
    throw "Storage account configuration does not match requirements."
}
Write-Host "ADLS Gen2 verified successfully." -ForegroundColor Green

foreach ($container in @($sourceContainer, $datalakeContainer)) {
    $exists = Invoke-AzureCli -Arguments @(
        "storage", "container", "exists", "--account-name", $storageAccount,
        "--name", $container, "--auth-mode", "login", "--query", "exists", "--output", "tsv"
    )
    if ($exists -eq "true") { Write-Host "Container '$container' already exists." -ForegroundColor Yellow }
    elseif ($exists -eq "false") {
        Invoke-AzureCli -Arguments @(
            "storage", "container", "create", "--account-name", $storageAccount,
            "--name", $container, "--auth-mode", "login", "--output", "none"
        )
        Write-Host "Container '$container' ready." -ForegroundColor Green
    } else { throw "Unable to determine container status." }
}

$blobExists = Invoke-AzureCli -Arguments @(
    "storage", "blob", "exists", "--account-name", $storageAccount, "--container-name", $sourceContainer,
    "--name", $blobName, "--auth-mode", "login", "--query", "exists", "--output", "tsv"
)
if ($blobExists -eq "true") { Write-Host "Source dataset already exists." -ForegroundColor Yellow }
elseif ($blobExists -eq "false") {
    Invoke-AzureCli -Arguments @(
        "storage", "blob", "upload", "--account-name", $storageAccount, "--container-name", $sourceContainer,
        "--name", $blobName, "--file", $csvPath, "--content-type", "text/csv",
        "--auth-mode", "login", "--overwrite", "false", "--output", "none"
    )
    Write-Host "Dataset uploaded successfully." -ForegroundColor Green
} else { throw "Unable to determine dataset status." }

Write-Host "Verifying dataset integrity..." -ForegroundColor Cyan
$tempFile = Join-Path ([System.IO.Path]::GetTempPath()) "$([guid]::NewGuid()).csv"
try {
    Invoke-AzureCli -Arguments @(
        "storage", "blob", "download", "--account-name", $storageAccount, "--container-name", $sourceContainer,
        "--name", $blobName, "--file", $tempFile, "--auth-mode", "login", "--output", "none"
    )
    $localHash = (Get-FileHash -LiteralPath $csvPath -Algorithm SHA256).Hash
    $azureHash = (Get-FileHash -LiteralPath $tempFile -Algorithm SHA256).Hash
    if ($localHash -ne $azureHash) { throw "Dataset integrity verification failed." }
    Write-Host "Local SHA256: $localHash"
    Write-Host "Azure SHA256: $azureHash"
    Write-Host "Dataset integrity verified successfully." -ForegroundColor Green
} finally {
    if (Test-Path -LiteralPath $tempFile) { Remove-Item -LiteralPath $tempFile -Force }
}
Write-Host "Storage infrastructure is ready." -ForegroundColor Green

# ADF restore: the versioned template retrieves the account key within ARM.
# Incremental deployment can update the named ADF objects; it never runs the pipeline.
if ($SkipAdf) {
    Write-Host "ADF restoration skipped." -ForegroundColor Yellow
    return
}
if ($storage.allowSharedKeyAccess -eq $false) { throw "Shared Key authentication is disabled; contact the administrator." }
Write-Host "Applying the versioned ADF configuration (no pipeline execution)..." -ForegroundColor Cyan
Deploy-ArmTemplate -Name "data-factory-deployment" -TemplatePath $adfTemplate -ParametersPath $adfParameters

# Confirm that each required resource exists; do not display linked service properties.
$factory = Invoke-AzureCli -Arguments @(
    "resource", "show", "--resource-group", $resourceGroup, "--name", $factoryName,
    "--resource-type", "Microsoft.DataFactory/factories", "--api-version", "2018-06-01", "--output", "json"
) | ConvertFrom-Json
if ($factory.location -ne "northeurope" -or $factory.properties.provisioningState -ne "Succeeded") {
    throw "ADF provisioning or region verification failed."
}
foreach ($child in @("linkedservices/ls_adls_gen2", "datasets/ds_pjme_source", "datasets/ds_pjme_raw", "pipelines/pl_pjme_ingestion")) {
    Invoke-AzureCli -Arguments @(
        "resource", "show", "--ids", "$($factory.id)/$child", "--api-version", "2018-06-01", "--output", "none"
    )
    Write-Host "ADF resource verified: $child" -ForegroundColor Green
}
Write-Host "ADF configuration restored. Test the connection and execute ingestion separately." -ForegroundColor Green

# Optional ML provisioning: never launches training, never touches an existing cluster.
if ($IncludeMl) {
    & (Join-Path $PSScriptRoot "restore-ml.ps1")
}
