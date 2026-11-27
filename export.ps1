<#
熊罗斯转盘：在 Windows 上导出正式终端包，并打成 zip。

用法（在项目根目录）：
  双击 export.bat
  或在 PowerShell 里运行：  .\export.ps1
  指定 Godot 和输出目录：    .\export.ps1 -Godot "D:\godot\Godot_v4.7.1-stable_win64.exe" -OutDir "D:\export-game"

做的事：
  1. 检查 Godot 4.7.1、Windows 导出模板、终端密钥 scripts\terminal\sign_secret.gd、读卡控件 ChedunGameLauncher.exe 都在；
  2. 重新导入一次资源（Syncthing 刚同步过来的新文件也会被导入）；
  3. 按导出预设 "Windows Desktop" 导出 exe 和 pck 到 <输出目录>\熊罗斯转盘\，再把 ChedunGameLauncher.exe 复制进去；
  4. 把这个文件夹打成 <输出目录>\熊罗斯转盘-<日期时间>.zip。
输出目录默认是项目上两级的 export-game（和导出预设里的路径一致，比如 C:\export-game），不在同步目录里。
#>
param(
    [string]$Godot = "",
    [string]$OutDir = ""
)

$ErrorActionPreference = "Stop"
$Project = $PSScriptRoot
$GameName = "熊罗斯转盘"
$Preset = "Windows Desktop"
$TemplateVersion = "4.7.1.stable"

function Fail([string]$Message) {
    Write-Host ""
    Write-Host "导出失败：$Message" -ForegroundColor Red
    exit 1
}

function Step([string]$Message) {
    Write-Host ""
    Write-Host "== $Message" -ForegroundColor Cyan
}

# ---- 1. 检查工具和文件 ----
Step "检查 Godot、导出模板、终端密钥和读卡控件"
if (-not $Godot) { $Godot = $env:GODOT }
if (-not $Godot) { $Godot = "C:\software\godot\Godot_v4.7.1-stable_win64.exe" }
if (-not (Test-Path -LiteralPath $Godot)) {
    Fail "找不到 Godot：$Godot`n用 -Godot 指定 Godot 4.7.1 的 exe 路径，或设置环境变量 GODOT。"
}
# 带 _console 的那个 exe 会把输出打到当前窗口、等导出结束才返回，脚本才拿得到退出码
$ConsoleGodot = $Godot -replace '\.exe$', '_console.exe'
if (Test-Path -LiteralPath $ConsoleGodot) { $Godot = $ConsoleGodot }
$GodotVersion = (& $Godot --version | Select-Object -First 1)
Write-Host "Godot：$Godot（$GodotVersion）"
if ("$GodotVersion" -notlike "4.7.1.stable*") {
    Write-Warning "项目在 Godot 4.7.1 上验证过，你用的是 $GodotVersion。"
}

$Template = Join-Path $env:APPDATA "Godot\export_templates\$TemplateVersion\windows_release_x86_64.exe"
if (-not (Test-Path -LiteralPath $Template)) {
    Fail "没装 Godot $TemplateVersion 的导出模板。`n打开 Godot 编辑器 → 菜单「编辑器」→「管理导出模板」→「下载并安装」，装好后再运行这个脚本。"
}

$Secret = Join-Path $Project "scripts\terminal\sign_secret.gd"
if (-not (Test-Path -LiteralPath $Secret)) {
    Fail "缺少终端密钥文件 scripts\terminal\sign_secret.gd。`n照这个格式新建一行：const VALUE := `"你的终端密钥`"`n没有它，导出的游戏会被后台拒绝。"
}
if (-not (Select-String -LiteralPath $Secret -Pattern 'const\s+VALUE\s*:?=\s*"[^"]+"' -Quiet)) {
    Fail "sign_secret.gd 里没有填密钥，应该是这样一行：const VALUE := `"你的终端密钥`""
}

$Launcher = Join-Path $Project "ChedunGameLauncher.exe"
if (-not (Test-Path -LiteralPath $Launcher)) {
    Fail "项目根目录没有 ChedunGameLauncher.exe（读卡控件，由 chedun-device-server.exe 改名而来）。"
}

# ---- 2. 准备输出目录 ----
if (-not $OutDir) { $OutDir = Join-Path $Project "..\..\export-game" }
$OutDir = [System.IO.Path]::GetFullPath($OutDir)
$PackDir = Join-Path $OutDir $GameName
if (Test-Path -LiteralPath $PackDir) {
    # 只清掉上一次导出的这个子文件夹，免得旧文件混进新包
    Remove-Item -LiteralPath $PackDir -Recurse -Force
}
New-Item -ItemType Directory -Path $PackDir -Force | Out-Null
Write-Host "输出目录：$PackDir"

# ---- 3. 导入资源并导出 ----
Step "导入资源"
& $Godot --headless --path $Project --import
if ($LASTEXITCODE -ne 0) { Fail "导入资源失败（退出码 $LASTEXITCODE），看上面 Godot 的报错。" }

Step "导出 $Preset"
$Exe = Join-Path $PackDir "$GameName.exe"
& $Godot --headless --path $Project --export-release $Preset $Exe
$Pck = [System.IO.Path]::ChangeExtension($Exe, ".pck")
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $Exe) -or -not (Test-Path -LiteralPath $Pck)) {
    Fail "Godot 导出失败（退出码 $LASTEXITCODE），看上面 Godot 的报错。"
}
Copy-Item -LiteralPath $Launcher -Destination $PackDir

# ---- 4. 打 zip ----
Step "打包 zip"
$Stamp = Get-Date -Format "yyyyMMdd-HHmm"
$Zip = Join-Path $OutDir "$GameName-$Stamp.zip"
if (Test-Path -LiteralPath $Zip) { Remove-Item -LiteralPath $Zip -Force }
Compress-Archive -LiteralPath $PackDir -DestinationPath $Zip

Step "完成"
Get-ChildItem -LiteralPath $PackDir | ForEach-Object {
    Write-Host ("  {0,-34} {1,8:N1} MB" -f $_.Name, ($_.Length / 1MB))
}
Write-Host ""
Write-Host "zip：$Zip（$([math]::Round((Get-Item -LiteralPath $Zip).Length / 1MB, 1)) MB）" -ForegroundColor Green
Write-Host "解压后整个「$GameName」文件夹拷到终端机，运行 $GameName.exe。"
