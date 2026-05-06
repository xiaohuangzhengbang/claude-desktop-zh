# Claude Desktop 中文语言包安装脚本
# 以管理员身份运行: 右键 -> 以 PowerShell 运行

$ErrorActionPreference = "Stop"

# 配置
$AppName = "Claude"
$Publisher = "pzs8sxrjxfjjc"
$AppVersion = "1.5354.0.0"  # 如果版本不同，需要修改这里
$AppPath = "C:\Program Files\WindowsApps\${AppName}_${AppVersion}_x64__${Publisher}"
$ZhJsonSource = Join-Path $PSScriptRoot "translations"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Claude Desktop 中文语言包安装程序" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查管理员权限
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "错误: 请以管理员身份运行此脚本!" -ForegroundColor Red
    Write-Host "右键点击 install.ps1 -> 以 PowerShell 运行" -ForegroundColor Yellow
    pause
    exit 1
}

# 检查路径
if (-not (Test-Path $AppPath)) {
    Write-Host "检测 Claude Desktop 安装路径..." -ForegroundColor Yellow
    # 尝试查找正确的路径
    $packages = Get-ChildItem "C:\Program Files\WindowsApps" -Directory | Where-Object { $_.Name -like "Claude_*" }
    if ($packages.Count -eq 0) {
        Write-Host "错误: 未找到 Claude Desktop 安装!" -ForegroundColor Red
        pause
        exit 1
    }
    $AppPath = $packages[0].FullName
    Write-Host "找到: $AppPath" -ForegroundColor Green
}

# 关闭 Claude Desktop
Write-Host "正在关闭 Claude Desktop..." -ForegroundColor Yellow
Get-Process claude -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

Write-Host ""

# 步骤1: 取所有权
Write-Host "[1/5] 获取文件所有权..." -ForegroundColor Yellow
takeown /f "$AppPath" /r /d y 2>$null
if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne 1) {
    Write-Host "  takeown 警告: $LASTEXITCODE" -ForegroundColor Gray
}

# 步骤2: 授予写入权限
Write-Host "[2/5] 授予写入权限..." -ForegroundColor Yellow
icacls "$AppPath" /grant "$($env:USERNAME):(OI)(CI)F" /t 2>$null

# 步骤3: 复制翻译文件
Write-Host "[3/5] 复制翻译文件..." -ForegroundColor Yellow

# resources/zh-CN.json
$resDest = "$AppPath\app\resources\zh-CN.json"
if (Test-Path "$ZhJsonSource\resources\zh-CN.json") {
    Copy-Item -Path "$ZhJsonSource\resources\zh-CN.json" -Destination $resDest -Force
    Write-Host "  resources/zh-CN.json -> OK" -ForegroundColor Green
}

# ion-dist/i18n/zh-CN.json
$i18nDest = "$AppPath\app\resources\ion-dist\i18n\zh-CN.json"
if (Test-Path "$ZhJsonSource\ion-dist\i18n\zh-CN.json") {
    Copy-Item -Path "$ZhJsonSource\ion-dist\i18n\zh-CN.json" -Destination $i18nDest -Force
    Write-Host "  ion-dist/i18n/zh-CN.json -> OK" -ForegroundColor Green
}

# zh-CN.overrides.json
$overridesDest = "$AppPath\app\resources\ion-dist\i18n\zh-CN.overrides.json"
if (Test-Path "$ZhJsonSource\ion-dist\i18n\zh-CN.overrides.json") {
    Copy-Item -Path "$ZhJsonSource\ion-dist\i18n\zh-CN.overrides.json" -Destination $overridesDest -Force
    Write-Host "  zh-CN.overrides.json -> OK" -ForegroundColor Green
}

# statsig/zh-CN.json
$statsigDir = "$AppPath\app\resources\ion-dist\i18n\statsig"
if (Test-Path "$ZhJsonSource\ion-dist\i18n\statsig\zh-CN.json") {
    if (-not (Test-Path $statsigDir)) { New-Item -ItemType Directory -Path $statsigDir -Force | Out-Null }
    Copy-Item -Path "$ZhJsonSource\ion-dist\i18n\statsig\zh-CN.json" -Destination "$statsigDir\zh-CN.json" -Force
    Write-Host "  statsig/zh-CN.json -> OK" -ForegroundColor Green
}

# 步骤4: 修改 JS 语言列表
Write-Host "[4/5] 修改语言列表..." -ForegroundColor Yellow
$v1Dir = "$AppPath\app\resources\ion-dist\assets\v1"
$jsFiles = Get-ChildItem $v1Dir -Filter "index-*.js" | Where-Object { $_.Length -gt 1000 }
foreach ($jsFile in $jsFiles) {
    $content = Get-Content $jsFile.FullName -Raw
    if ($content -match 'HP=\["en-US"') {
        $newContent = $content -replace 'HP=\["en-US","de-DE","fr-FR","ko-KR","ja-JP","es-419","es-ES","it-IT","hi-IN","pt-BR","id-ID"\]',
                                       'HP=["en-US","de-DE","fr-FR","ko-KR","ja-JP","es-419","es-ES","it-IT","hi-IN","pt-BR","id-ID","zh-CN"]'
        Set-Content -Path $jsFile.FullName -Value $newContent -Encoding UTF8 -NoNewline
        Write-Host "  $($jsFile.Name) -> OK" -ForegroundColor Green

        # 更新 .zst 压缩文件
        try {
            $zstFile = $jsFile.FullName + ".zst"
            if (Test-Path $zstFile) {
                Remove-Item $zstFile -Force
                Write-Host "  已移除旧 .zst（应用会自动重新压缩）" -ForegroundColor Gray
            }
        } catch {}
        break
    }
}

# 步骤5: 修改 locale 配置
Write-Host "[5/5] 配置语言设置..." -ForegroundColor Yellow
$configPaths = @(
    "$env:LOCALAPPDATA\Claude-3p\config.json",
    "$env:LOCALAPPDATA\Packages\Claude_${Publisher}\LocalCache\Roaming\Claude\config.json"
)
foreach ($cfg in $configPaths) {
    if (Test-Path $cfg) {
        $config = Get-Content $cfg -Raw | ConvertFrom-Json
        $config.locale = "zh-CN"
        $config | ConvertTo-Json -Depth 10 | Set-Content $cfg -Encoding UTF8
        Write-Host "  config.json locale=zh-CN -> OK" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  安装完成!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "请重新打开 Claude Desktop" -ForegroundColor Yellow
Write-Host "进入 Settings -> Language -> 选择 中文" -ForegroundColor Yellow
Write-Host ""
pause
