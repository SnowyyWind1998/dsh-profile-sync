<#
.SYNOPSIS
  在一台（新）机器上按本仓库统一配置 DSH profile：插件依赖 + 配置层 + skills。

.DESCRIPTION
  脚本会：
    1. 备份目标机上将被覆盖的 profile 文件
    2. 把本地插件与 tarball 复制到 %USERPROFILE%\.dsh 下的固定位置
    3. 渲染 profile/package.json、pnpm-lock.yaml、cordis.patch.yml（把 __HOME__ 换成本机路径）
    4. 在 profile 目录执行 pnpm install 重建 node_modules
    5. 把 skills/ 部署到 %USERPROFILE%\.dsh\skills
  完成后需要重启 DSH 才生效。

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1
  powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -SkipInstall
#>
[CmdletBinding()]
param(
  [string]$DshHome = (Join-Path $env:USERPROFILE '.dsh'),
  [string]$ProfileName = 'desktop',
  [switch]$SkipInstall,
  [switch]$Force
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$homeSlash = $env:USERPROFILE.Replace('\', '/')
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Read-Utf8([string]$path) { return [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) }
function Write-Utf8([string]$path, [string]$text) { [IO.File]::WriteAllText($path, $text, $utf8NoBom) }
function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Warn($msg) { Write-Host "!!  $msg" -ForegroundColor Yellow }

# ---------------------------------------------------------------- 0. 前置检查
Write-Step "仓库根目录: $repoRoot"
if (-not (Test-Path (Join-Path $repoRoot 'profile\package.json'))) {
  throw "找不到 profile/package.json，请在仓库内运行本脚本。"
}
$profileDir = Join-Path $DshHome "profiles\$ProfileName"
if (-not (Test-Path $profileDir)) {
  New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
  Write-Warn "profile 目录不存在，已创建空目录: $profileDir"
}

# -------------------------------------------------- 1. 本地插件与 tarball 落位
Write-Step '复制本地插件与 tarball'
$localPlugins = Join-Path $DshHome 'local-plugins'
$tarballDir = Join-Path $DshHome 'tarballs'
New-Item -ItemType Directory -Path $localPlugins, $tarballDir -Force | Out-Null
if (Test-Path (Join-Path $repoRoot 'plugins')) {
  Get-ChildItem (Join-Path $repoRoot 'plugins') -Directory | ForEach-Object {
    $dst = Join-Path $localPlugins $_.Name
    if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
    Copy-Item $_.FullName $dst -Recurse -Force
    Write-Host "    plugin -> $dst"
  }
}
if (Test-Path (Join-Path $repoRoot 'tarballs')) {
  Get-ChildItem (Join-Path $repoRoot 'tarballs') -File | ForEach-Object {
    Copy-Item $_.FullName (Join-Path $tarballDir $_.Name) -Force
    Write-Host "    tarball -> $tarballDir\$($_.Name)"
  }
}

# --------------------------------------------------- 2. 渲染并写入 profile 文件
Write-Step '渲染 profile 文件'
$localPluginsSlash = $localPlugins.Replace('\', '/')
foreach ($name in @('package.json', 'pnpm-lock.yaml', 'cordis.patch.yml', 'pnpm-workspace.yaml')) {
  $src = Join-Path $repoRoot "profile\$name"
  if (-not (Test-Path $src)) { continue }
  $text = Read-Utf8 $src

  # 本仓库中的 link 插件固定在 __HOME__/Documents/.../plugins，目标机改放 ~/.dsh/local-plugins
  $text = $text.Replace('__HOME__/Documents/deepseek-harness/default-workspace/plugins', $localPluginsSlash)
  # 其余 __HOME__ 还原为本机路径（先处理正斜杠形式，避免混合分隔符）
  $text = $text.Replace('__HOME__/', ($homeSlash + '/'))
  $text = $text.Replace('__HOME__', $env:USERPROFILE)

  $dst = Join-Path $profileDir $name
  if (Test-Path $dst) { Copy-Item $dst "$dst.bak-$stamp" -Force }
  Write-Utf8 $dst $text
  Write-Host "    $name -> $dst"
}

# ------------------------------------------------------------ 3. pnpm 安装依赖
if ($SkipInstall) {
  Write-Warn '已跳过 pnpm install（-SkipInstall）'
} else {
  Write-Step 'pnpm install'
  $pnpm = (Get-Command pnpm -ErrorAction SilentlyContinue).Source
  if (-not $pnpm) {
    throw '找不到 pnpm。请先 npm i -g pnpm，或加 -SkipInstall 后手动在 profile 目录执行 pnpm install。'
  }
  Push-Location $profileDir
  try {
    & $pnpm install --no-frozen-lockfile
    if ($LASTEXITCODE -ne 0) { throw "pnpm install 失败（退出码 $LASTEXITCODE）" }
  } finally {
    Pop-Location
  }
}

# -------------------------------------------------------------- 4. 部署 skills
Write-Step '部署 skills'
$skillDst = Join-Path $DshHome 'skills'
New-Item -ItemType Directory -Path $skillDst -Force | Out-Null
Get-ChildItem (Join-Path $repoRoot 'skills') -Directory | ForEach-Object {
  $dst = Join-Path $skillDst $_.Name
  if (Test-Path $dst) {
    if ($Force) {
      Remove-Item $dst -Recurse -Force
    } else {
      $bak = "$dst.old-$stamp"
      Move-Item $dst $bak -Force
      Write-Warn "已存在 $($_.Name)，旧版备份为 $(Split-Path -Leaf $bak)"
    }
  }
  Copy-Item $_.FullName $dst -Recurse -Force
  Write-Host "    skill -> $dst"
}

Write-Host ''
Write-Step '完成。请重启 DSH 让插件与配置生效。'
Write-Host "    skills 部署在 $skillDst"
Write-Host "    如需回滚：profile 目录内的 *.bak-$stamp"
