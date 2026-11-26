$ErrorActionPreference = "Stop"

# ==========================================
# Azure configuration
# ==========================================

$subscription = "formation-devops-simplon"
$resourceGroup = "saibat-mohammed-mehdi"
$storageAccount = "stconsumptionforecast"

$sourceContainer = "source"
$datalakeContainer = "datalake"
$blobName = "pjme-hourly.csv"

# ==========================================
# Project paths
# ==========================================

$projectRoot = Split-Path -Parent $PSScriptRoot

$template = Join-Path $projectRoot "infrastructure/storage-account/template.json"

$parameters = Join-Path $projectRoot "infrastructure/storage-account/parameters.json"

$csvPath = Join-Path $projectRoot "data/raw/pjme-hourly-6951852bda3c4588058217-6b0301ed73529299939021.csv"

# ==========================================
# Helper function
# ==========================================

function Invoke-AzureCli {
    param(
        [string[]]$Arguments
    )

    $result = & az @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "Azure CLI command failed: $($Arguments -join ' ')"
    }

    return $result
}

# ==========================================
# Verify local files
# ==========================================

foreach ($file in @($template, $parameters, $csvPath)) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "Required file not found: $file"
    }
}

# ==========================================
# Select subscription
# ==========================================

Write-Host "Selecting Azure subscription..." -ForegroundColor Cyan

Invoke-AzureCli -Arguments @(
    "account", "set",
    "--subscription", $subscription
)

# ==========================================
# Verify resource group
# ==========================================

Invoke-AzureCli -Arguments @(
    "group", "show",
    "--name", $resourceGroup,
    "--output", "none"
)

# ==========================================
# Check existing resources
# ==========================================

$resources = Invoke-AzureCli -Arguments @(
    "resource", "list",
    "--resource-group", $resourceGroup,
    "--output", "json"
) | ConvertFrom-Json

$existingStorage = $resources | Where-Object {
    $_.name -eq $storageAccount -and
    $_.type -eq "Microsoft.Storage/storageAccounts"
}

# ==========================================
# Deploy storage account if missing
# ==========================================

if (-not $existingStorage) {

    Write-Host "Validating ARM template..." -ForegroundColor Cyan

    Invoke-AzureCli -Arguments @(
        "deployment", "group", "validate",
        "--resource-group", $resourceGroup,
        "--template-file", $template,
        "--parameters", "@$parameters",
        "--output", "none"
    )

    Write-Host "Deploying storage account..." -ForegroundColor Cyan

    Invoke-AzureCli -Arguments @(
        "deployment", "group", "create",
        "--name", "storage-account-deployment",
        "--resource-group", $resourceGroup,
        "--template-file", $template,
        "--parameters", "@$parameters",
        "--mode", "Incremental",
        "--output", "none"
    )

} else {
    Write-Host "Storage account already exists." -ForegroundColor Yellow
}

# ==========================================
# Verify storage configuration
# ==========================================

$storage = Invoke-AzureCli -Arguments @(
    "storage", "account", "show",
    "--name", $storageAccount,
    "--resource-group", $resourceGroup,
    "--output", "json"
) | ConvertFrom-Json

if (
    $storage.isHnsEnabled -ne $true -or
    $storage.location -ne "northeurope" -or
    $storage.sku.name -ne "Standard_LRS" -or
    $storage.allowBlobPublicAccess -ne $false
) {
    throw "Storage account configuration does not match requirements."
}

Write-Host "ADLS Gen2 verified successfully." -ForegroundColor Green

# ==========================================
# Create storage containers
# ==========================================

foreach ($container in @($sourceContainer, $datalakeContainer)) {

    $exists = Invoke-AzureCli -Arguments @(
        "storage", "container", "exists",
        "--account-name", $storageAccount,
        "--name", $container,
        "--auth-mode", "login",
        "--query", "exists",
        "--output", "tsv"
    )

    if ($exists -eq "true") {

        Write-Host "Container '$container' already exists." -ForegroundColor Yellow

    } elseif ($exists -eq "false") {

        Write-Host "Creating container '$container'..." -ForegroundColor Cyan

        Invoke-AzureCli -Arguments @(
            "storage", "container", "create",
            "--account-name", $storageAccount,
            "--name", $container,
            "--auth-mode", "login",
            "--output", "none"
        )

        Write-Host "Container '$container' created." -ForegroundColor Green

    } else {
        throw "Unable to determine container status."
    }
}

# ==========================================
# Upload original dataset if missing
# ==========================================

$blobExists = Invoke-AzureCli -Arguments @(
    "storage", "blob", "exists",
    "--account-name", $storageAccount,
    "--container-name", $sourceContainer,
    "--name", $blobName,
    "--auth-mode", "login",
    "--query", "exists",
    "--output", "tsv"
)

if ($blobExists -eq "true") {

    Write-Host "Source dataset already exists." -ForegroundColor Yellow

} elseif ($blobExists -eq "false") {

    Write-Host "Uploading original dataset..." -ForegroundColor Cyan

    Invoke-AzureCli -Arguments @(
        "storage", "blob", "upload",
        "--account-name", $storageAccount,
        "--container-name", $sourceContainer,
        "--name", $blobName,
        "--file", $csvPath,
        "--content-type", "text/csv",
        "--auth-mode", "login",
        "--overwrite", "false",
        "--output", "none"
    )

    Write-Host "Dataset uploaded successfully." -ForegroundColor Green

} else {
    throw "Unable to determine dataset status."
}

# ==========================================
# Verify dataset integrity using SHA-256
# ==========================================

Write-Host "Verifying dataset integrity..." -ForegroundColor Cyan

$tempFile = Join-Path ([System.IO.Path]::GetTempPath()) "$([guid]::NewGuid()).csv"

try {

    Invoke-AzureCli -Arguments @(
        "storage", "blob", "download",
        "--account-name", $storageAccount,
        "--container-name", $sourceContainer,
        "--name", $blobName,
        "--file", $tempFile,
        "--auth-mode", "login",
        "--output", "none"
    )

    $localHash = (Get-FileHash -LiteralPath $csvPath -Algorithm SHA256).Hash

    $azureHash = (Get-FileHash -LiteralPath $tempFile -Algorithm SHA256).Hash

    if ($localHash -ne $azureHash) {
        throw "Dataset integrity verification failed."
    }

    Write-Host "Local SHA256: $localHash"
    Write-Host "Azure SHA256: $azureHash"

    Write-Host "Dataset integrity verified successfully." -ForegroundColor Green

} finally {

    if (Test-Path -LiteralPath $tempFile) {
        Remove-Item -LiteralPath $tempFile -Force
    }
}

# ==========================================
# Deployment completed
# ==========================================

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "Storage infrastructure is ready." -ForegroundColor Green
Write-Host "ADLS Gen2: Verified" -ForegroundColor Green
Write-Host "Containers: Ready" -ForegroundColor Green
Write-Host "Source dataset: Ready" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green