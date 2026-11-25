$ErrorActionPreference = "Stop"

# Azure configuration
$subscription = "formation-devops-simplon"
$resourceGroup = "saibat-mohammed-mehdi"
$storageAccount = "stconsumptionforecast"

# Resolve project paths
$projectRoot = Split-Path -Parent $PSScriptRoot

$template = Join-Path $projectRoot "infrastructure/storage-account/template.json"
$parameters = Join-Path $projectRoot "infrastructure/storage-account/parameters.json"

# Select subscription
Write-Host "Selecting Azure subscription..." -ForegroundColor Cyan

az account set --subscription $subscription

if ($LASTEXITCODE -ne 0) {
    throw "Failed to select subscription."
}

# Verify resource group
az group show --name $resourceGroup --output none

if ($LASTEXITCODE -ne 0) {
    throw "Resource group is missing or inaccessible."
}

# List existing resources
$resourcesJson = az resource list `
    --resource-group $resourceGroup `
    --output json

if ($LASTEXITCODE -ne 0) {
    throw "Failed to list resources."
}

$resources = $resourcesJson | ConvertFrom-Json

$existingStorage = $resources | Where-Object {
    $_.name -eq $storageAccount -and
    $_.type -eq "Microsoft.Storage/storageAccounts"
}

# Deploy storage account only if missing
if (-not $existingStorage) {

    Write-Host "Validating ARM template..." -ForegroundColor Cyan

    az deployment group validate `
        --resource-group $resourceGroup `
        --template-file "$template" `
        --parameters "@$parameters" `
        --output none

    if ($LASTEXITCODE -ne 0) {
        throw "ARM template validation failed."
    }

    Write-Host "Deploying storage account..." -ForegroundColor Cyan

    az deployment group create `
        --name storage-account-deployment `
        --resource-group $resourceGroup `
        --template-file "$template" `
        --parameters "@$parameters" `
        --mode Incremental `
        --output none

    if ($LASTEXITCODE -ne 0) {
        throw "Storage account deployment failed."
    }

} else {
    Write-Host "Storage account already exists." -ForegroundColor Yellow
}

# Verify storage configuration
$storageJson = az storage account show `
    --name $storageAccount `
    --resource-group $resourceGroup `
    --output json

if ($LASTEXITCODE -ne 0) {
    throw "Storage account verification failed."
}

$storage = $storageJson | ConvertFrom-Json

if (
    $storage.isHnsEnabled -ne $true -or
    $storage.location -ne "northeurope" -or
    $storage.sku.name -ne "Standard_LRS"
) {
    throw "Storage account configuration does not match requirements."
}

Write-Host "ADLS Gen2 verified successfully." -ForegroundColor Green
Write-Host "Infrastructure restoration completed." -ForegroundColor Green