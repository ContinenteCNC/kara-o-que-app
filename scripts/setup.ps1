# Prepara um Windows para compilar o Kara-o-que?.
# Instala (se faltar) em -Root: Rust estável, Flutter estável e o gerador da ponte.
# Com -BuildTools, instala também o Visual Studio Build Tools (pede administrador).
# Pode ser rodado de novo: o que já existe é mantido.
#
#   powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev
#   powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
param(
    [string]$Root = 'D:\dev',
    [switch]$BuildTools
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # sem isso o download fica muito lento
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'

$FlutterVersion = '3.50.3'
$FlutterSha256  = '83e0f5179acbef95a2f01db609753820296834fb7b4e15907a425726fb9963b3'
$FrbVersion     = '2.13.0'

$tmp = Join-Path $Root 'tmp'
New-Item -ItemType Directory -Force $tmp | Out-Null
$env:TEMP = $tmp; $env:TMP = $tmp

function Get-Verified($url, $file, $sha) {
    Invoke-WebRequest $url -OutFile $file -UseBasicParsing
    $got = (Get-FileHash $file -Algorithm SHA256).Hash
    if ($got -ne $sha) { Remove-Item $file; throw "SHA-256 não confere: $url" }
}
function Set-UserVar($name, $value) {
    [Environment]::SetEnvironmentVariable($name, $value, 'User')
    Set-Item "env:$name" $value
}
function Add-UserPath($dir) {
    $p = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (($p -split ';') -notcontains $dir) {
        [Environment]::SetEnvironmentVariable('Path', ($p.TrimEnd(';') + ';' + $dir), 'User')
    }
    if (($env:Path -split ';') -notcontains $dir) { $env:Path += ";$dir" }
}

Set-UserVar 'RUSTUP_HOME' "$Root\rustup"
Set-UserVar 'CARGO_HOME'  "$Root\cargo"
Set-UserVar 'PUB_CACHE'   "$Root\pub-cache"

# Rust
if (-not (Test-Path "$Root\cargo\bin\cargo.exe")) {
    Write-Host 'Instalando o Rust...'
    $base = 'https://static.rust-lang.org/rustup/dist/x86_64-pc-windows-msvc/rustup-init.exe'
    $shaFile = "$tmp\rustup-init.sha256"
    Invoke-WebRequest "$base.sha256" -OutFile $shaFile -UseBasicParsing
    $sha = ((Get-Content $shaFile -Raw).Trim() -split '\s+')[0]
    Get-Verified $base "$tmp\rustup-init.exe" $sha
    & "$tmp\rustup-init.exe" -y --no-modify-path --profile minimal -c rustfmt -c clippy --default-host x86_64-pc-windows-msvc
    if ($LASTEXITCODE) { throw 'rustup-init falhou' }
}
Add-UserPath "$Root\cargo\bin"

# Flutter
if (-not (Test-Path "$Root\flutter\bin\flutter.bat")) {
    Write-Host "Instalando o Flutter $FlutterVersion..."
    $zip = "$tmp\flutter.zip"
    Get-Verified "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_$FlutterVersion-stable.zip" $zip $FlutterSha256
    & "$env:SystemRoot\System32\tar.exe" -xf $zip -C $Root
    if ($LASTEXITCODE) { throw 'Não foi possível extrair o Flutter' }
    Remove-Item $zip
}
Add-UserPath "$Root\flutter\bin"

# Visual Studio Build Tools (C++ para desktop). Partes compartilhadas e o SDK do Windows
# ficam sempre no disco do sistema: deixe uns 10 GB livres nele.
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
function Find-VC {
    if (Test-Path $vswhere) {
        & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    }
}
if ($BuildTools -and -not (Find-VC)) {
    Write-Host 'Instalando o Visual Studio Build Tools (aceite o aviso do Windows)...'
    $vs = "$tmp\vs_BuildTools.exe"
    Invoke-WebRequest 'https://aka.ms/vs/17/release/vs_BuildTools.exe' -OutFile $vs -UseBasicParsing
    $sig = Get-AuthenticodeSignature $vs
    if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'O=Microsoft Corporation') {
        throw 'Assinatura do vs_BuildTools.exe inválida'
    }
    $a = '--passive --wait --norestart --nocache ' +
         "--installPath `"$Root\vs-buildtools`" --path shared=`"$Root\vs-shared`" --path cache=`"$Root\vs-cache`" " +
         '--add Microsoft.VisualStudio.Workload.VCTools --includeRecommended'
    $p = Start-Process $vs -ArgumentList $a -Verb RunAs -Wait -PassThru
    if ($p.ExitCode -notin 0, 3010) { throw "Build Tools: código $($p.ExitCode)" }
}

# Gerador da ponte: compilar exige o C++ do Build Tools
if (Find-VC) {
    if (-not (Test-Path "$Root\cargo\bin\flutter_rust_bridge_codegen.exe")) {
        Write-Host "Instalando o flutter_rust_bridge_codegen $FrbVersion..."
        & "$Root\cargo\bin\cargo.exe" install flutter_rust_bridge_codegen --version $FrbVersion --locked
        if ($LASTEXITCODE) { throw 'cargo install falhou' }
    }
} else {
    Write-Warning 'Falta o Visual Studio Build Tools: rode de novo com -BuildTools.'
}

& "$Root\cargo\bin\rustc.exe" --version
& "$Root\flutter\bin\flutter.bat" --version
Write-Host 'Pronto. Abra um terminal novo para o PATH valer.'
