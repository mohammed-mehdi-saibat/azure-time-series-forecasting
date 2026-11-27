param([string]$JobId = "882c6469-6219-41f2-93f0-d716ae4034ee")
$ErrorActionPreference = "Stop"
$rg = "saibat-mohammed-mehdi"
$ws = "ml-consumption-forecast-saibat"
$root = Split-Path -Parent $PSScriptRoot
$backup = Join-Path (Split-Path -Parent $root) ("azure-ml-private-backup-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
New-Item -ItemType Directory -Path $backup -Force | Out-Null
function Save-AzJson {
    param([string]$File, [string[]]$Arguments)
    $output = & az @Arguments --output json
    if ($LASTEXITCODE -ne 0) { Write-Warning "Export failed: $File"; return }
    $raw = $output -join "`n"
    try { $null = ConvertFrom-Json -InputObject $raw -ErrorAction Stop } catch { Write-Warning "Invalid JSON: $File"; return }
    [IO.File]::WriteAllText((Join-Path $backup $File), $raw, [Text.UTF8Encoding]::new($false))
}
Save-AzJson -File "workspace.json" -Arguments @("ml","workspace","show","--name",$ws,"-g",$rg)
Save-AzJson -File "compute.json" -Arguments @("ml","compute","show","--name","cpu-cluster","-g",$rg,"-w",$ws)
Save-AzJson -File "datastore.json" -Arguments @("ml","datastore","show","--name","ds_pjme_datalake","-g",$rg,"-w",$ws)
Save-AzJson -File "dataset.json" -Arguments @("ml","data","show","--name","pjme_hourly_dataset","--version","1","-g",$rg,"-w",$ws)
Save-AzJson -File "training-job.json" -Arguments @("ml","job","show","--name",$JobId,"-g",$rg,"-w",$ws)
Save-AzJson -File "training-components.json" -Arguments @("ml","job","list","--parent-job-name",$JobId,"-g",$rg,"-w",$ws)
Write-Host "Private backup: $backup"
Get-ChildItem -LiteralPath $backup | Select-Object Name,Length
