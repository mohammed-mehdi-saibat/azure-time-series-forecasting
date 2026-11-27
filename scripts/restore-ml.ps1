$ErrorActionPreference = "Stop"
$rg = "saibat-mohammed-mehdi"
$ws = "ml-consumption-forecast-saibat"
$cluster = "cpu-cluster"
function Invoke-CheckedAz {
    param([string[]]$Arguments)
    $result = & az @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Azure CLI failed: $($Arguments -join ' ')" }
    return $result
}
Invoke-CheckedAz -Arguments @("account","set","--subscription","formation-devops-simplon")
Invoke-CheckedAz -Arguments @("extension","show","--name","ml","--output","none")
$workspaces = Invoke-CheckedAz -Arguments @("ml","workspace","list","-g",$rg,"-o","json") | ConvertFrom-Json
if (-not ($workspaces | Where-Object { $_.name -eq $ws })) {
    Invoke-CheckedAz -Arguments @("ml","workspace","create","--name",$ws,"-g",$rg,"--location","northeurope","-o","none")
}
$workspace = Invoke-CheckedAz -Arguments @("ml","workspace","show","--name",$ws,"-g",$rg,"-o","json") | ConvertFrom-Json
if ($workspace.location -ne "northeurope") { throw "Unexpected workspace region." }
$clusters = Invoke-CheckedAz -Arguments @("ml","compute","list","-g",$rg,"-w",$ws,"-o","json") | ConvertFrom-Json
if (-not ($clusters | Where-Object { $_.name -eq $cluster })) {
    Invoke-CheckedAz -Arguments @("ml","compute","create","--name",$cluster,"--type","amlcompute","--size","Standard_DS11_v2","--min-instances","0","--max-instances","1","--idle-time-before-scale-down","120","--tier","dedicated","-g",$rg,"-w",$ws,"-o","none")
}
$c = Invoke-CheckedAz -Arguments @("ml","compute","show","--name",$cluster,"-g",$rg,"-w",$ws,"-o","json") | ConvertFrom-Json
if ($c.provisioning_state -ne "Succeeded" -or $c.size -ne "Standard_DS11_v2" -or $c.min_instances -ne 0 -or $c.max_instances -ne 1 -or $c.tier -ne "dedicated" -or $c.location -ne "northeurope" -or $c.idle_time_before_scale_down -ne 120) { throw "Compute configuration does not match requirements." }
Write-Host "Workspace and compute verified (node allocation depends on quota)." -ForegroundColor Green
Write-Host "Manual steps remain: run ADF ingestion and verify SHA256; restore datastore, v1 Tabular dataset and Designer pipeline as documented. No job submitted." -ForegroundColor Yellow
