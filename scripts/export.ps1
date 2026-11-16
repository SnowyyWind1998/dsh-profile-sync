<#
.SYNOPSIS
  从当前机器的 DSH profile 重新导出本仓库内容（插件清单 / 配置层 / skills）。

.DESCRIPTION
  在本机把 DSH 的插件与 skill 状态当成“真源”，覆盖仓库里的 profile/、skills/、
  plugins/、tarballs/ 与 manifest.json 的 bundles 段，然后由你 git commit 推送。
  所有本机绝对路径都会被规范成 __HOME__ 占位符，供 setup.ps1 在目标机还原。

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\export.ps1
  git add -A; git commit -m "sync: update plugins"; git push
#>
[CmdletBinding()]
param(
  [string]$DshHome = (Join-Path $env:USERPROFILE '.dsh'),
  [string]$ProfileName = 'desktop'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$profileDir = Join-Path $DshHome "profiles\$ProfileName"
$homeSlash = $env:USERPROFILE.Replace('\', '/')
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Read-Utf8([string]$path) {
  return [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8)
}
function Write-Utf8([string]$path, [string]$text) {
  [IO.File]::WriteAllText($path, $text, $utf8NoBom)
}
function Normalize-Path([string]$text) {
  $t = $text
  $t = $t.Replace($homeSlash, '__HOME__')
  $t = $t.Replace($env:USERPROFILE, '__HOME__')
  return $t
}

if (-not (Test-Path (Join-Path $profileDir 'package.json'))) {
  throw "找不到 profile package.json：$profileDir"
}

Write-Host "==> 导出 profile 文件" -ForegroundColor Cyan
foreach ($name in @('package.json', 'pnpm-lock.yaml', 'cordis.patch.yml', 'pnpm-workspace.yaml')) {
  $src = Join-Path $profileDir $name
  if (-not (Test-Path $src)) { continue }
  $text = Normalize-Path (Read-Utf8 $src)
  Write-Utf8 (Join-Path $repoRoot "profile\$name") $text
  Write-Host "    $name"
}

Write-Host "==> 导出 skills（解析符号链接后取真实内容）" -ForegroundColor Cyan
$skillOut = Join-Path $repoRoot 'skills'
if (Test-Path $skillOut) { Remove-Item $skillOut -Recurse -Force }
New-Item -ItemType Directory -Path $skillOut -Force | Out-Null
$skillSrc = Join-Path $DshHome 'skills'
if (Test-Path $skillSrc) {
  Get-ChildItem $skillSrc -Force | Where-Object { $_.PSIsContainer } | ForEach-Object {
    $real = $_.FullName
    if ($_.LinkType -and $_.Target) { $real = $_.Target }
    if (-not (Test-Path $real)) { Write-Host "    跳过失效链接: $($_.Name)"; return }
    Copy-Item $real (Join-Path $skillOut $_.Name) -Recurse -Force
    Write-Host "    $($_.Name)"
  }
}

Write-Host "==> 导出本地插件与 tarball 依赖" -ForegroundColor Cyan
$pkg = (Read-Utf8 (Join-Path $profileDir 'package.json')) | ConvertFrom-Json
$pluginOut = Join-Path $repoRoot 'plugins'
$tarballOut = Join-Path $repoRoot 'tarballs'
foreach ($prop in $pkg.dependencies.PSObject.Properties) {
  $spec = [string]$prop.Value
  if ($spec -like 'link:*') {
    $src = $spec.Substring(5)
    if (-not (Test-Path $src)) { Write-Host "    跳过失效 link: $($prop.Name)"; continue }
    $dst = Join-Path $pluginOut (Split-Path $src -Leaf)
    if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
    New-Item -ItemType Directory -Path $pluginOut -Force | Out-Null
    Copy-Item $src $dst -Recurse -Force
    Write-Host "    link  $($prop.Name) <- $src"
  } elseif ($spec -like 'file:*.tgz') {
    $src = $spec.Substring(5)
    if (-not (Test-Path $src)) { Write-Host "    跳过失效 file: $($prop.Name)"; continue }
    New-Item -ItemType Directory -Path $tarballOut -Force | Out-Null
    Copy-Item $src (Join-Path $tarballOut (Split-Path $src -Leaf)) -Force
    Write-Host "    file  $($prop.Name) <- $src"
  }
}

Write-Host "==> 更新 manifest.json 的 bundles 段" -ForegroundColor Cyan
$manifestPath = Join-Path $repoRoot 'manifest.json'
if (Test-Path $manifestPath) {
  $manifest = (Read-Utf8 $manifestPath) | ConvertFrom-Json
  $manifest.exportedAt = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK')
  $basePkg = Join-Path $profileDir 'node_modules\@deepseek-ai\dsh-base\package.json'
  if (Test-Path $basePkg) {
    $manifest.exportedFrom.dshVersion = ((Read-Utf8 $basePkg) | ConvertFrom-Json).version
  }
  $prev = @{}
  foreach ($e in $manifest.bundles.enabled) { $prev[[string]$e.name] = $e }
  $enabled = @()
  foreach ($b in $pkg.dsh.profile.bundles) {
    $ver = 'unknown'
    if ($prev.ContainsKey($b) -and $prev[$b].version) { $ver = [string]$prev[$b].version }
    $p = Join-Path $profileDir "node_modules\$b\package.json"
    if (Test-Path $p) { $ver = ((Read-Utf8 $p) | ConvertFrom-Json).version }
    $row = [ordered]@{ name = $b; version = $ver }
    if ($prev.ContainsKey($b)) {
      if ($prev[$b].source) { $row.source = [string]$prev[$b].source }
      if ($prev[$b].note) { $row.note = [string]$prev[$b].note }
    }
    $enabled += [pscustomobject]$row
  }
  $manifest.bundles.enabled = $enabled
  Write-Utf8 $manifestPath ($manifest | ConvertTo-Json -Depth 10)
  Write-Host "    $($enabled.Count) 个 bundle"
}

Write-Host ''
Write-Host '完成。检查 diff 后执行：' -ForegroundColor Green
Write-Host '    git add -A; git commit -m "sync: <说明>"; git push'
