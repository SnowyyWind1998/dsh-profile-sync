<#
.SYNOPSIS
  对比仓库与本机 DSH profile 的差异（不修改任何东西）。

.EXAMPLE
  pwsh -File .\scripts\check.ps1
#>
[CmdletBinding()]
param(
  [string]$DshHome = (Join-Path $env:USERPROFILE '.dsh'),
  [string]$ProfileName = 'desktop'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$profileDir = Join-Path $DshHome "profiles\$ProfileName"

$repoPkg = Get-Content (Join-Path $repoRoot 'profile\package.json') -Raw | ConvertFrom-Json
$livePkg = Get-Content (Join-Path $profileDir 'package.json') -Raw | ConvertFrom-Json

Write-Host '=== bundles ===' -ForegroundColor Cyan
$repoB = @($repoPkg.dsh.profile.bundles)
$liveB = @($livePkg.dsh.profile.bundles)
$diff = Compare-Object $repoB $liveB
if ($diff) {
  $diff | ForEach-Object {
    $mark = if ($_.SideIndicator -eq '<=') { '仅仓库有' } else { '仅本机有' }
    Write-Host "  $mark: $($_.InputObject)"
  }
} else {
  Write-Host '  一致'
}

Write-Host '=== 版本 ===' -ForegroundColor Cyan
foreach ($b in $repoB) {
  $p = Join-Path $profileDir "node_modules\$b\package.json"
  if (-not (Test-Path $p)) { Write-Host "  未安装: $b"; continue }
  $live = (Get-Content $p -Raw | ConvertFrom-Json).version
  $declared = $repoPkg.dependencies.$b
  if ($declared -and ($declared -notlike $live) -and ($declared -notlike "*$live*")) {
    Write-Host "  版本差异: $b 仓库声明 $declared / 本机 $live"
  }
}

Write-Host '=== skills ===' -ForegroundColor Cyan
$repoS = Get-ChildItem (Join-Path $repoRoot 'skills') -Directory | Select-Object -ExpandProperty Name
$liveS = Get-ChildItem (Join-Path $DshHome 'skills') -Force | Where-Object { $_.PSIsContainer } | Select-Object -ExpandProperty Name
$sdiff = Compare-Object @($repoS) @($liveS)
if ($sdiff) {
  $sdiff | ForEach-Object {
    $mark = if ($_.SideIndicator -eq '<=') { '仅仓库有' } else { '仅本机有' }
    Write-Host "  $mark: $($_.InputObject)"
  }
} else {
  Write-Host "  一致（$($repoS.Count) 个）"
}
Write-Host ''
Write-Host '提示：本机有增量时运行 scripts/export.ps1 反向导出。' -ForegroundColor Green
