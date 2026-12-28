# Gera dist\Kara-o-que-Setup.exe. Na pasta do repositório:
#   powershell -ExecutionPolicy Bypass -File installer\build.ps1
# Precisa de: Rust, Flutter e Visual Studio Build Tools (scripts\setup.ps1) e Inno Setup 6
# (winget install JRSoftware.InnoSetup). O programa compilado (Release) não pode estar aberto.
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot)
function Assert-Ok($what) { if ($LASTEXITCODE -ne 0) { throw "$what falhou ($LASTEXITCODE)" } }

$m = Select-String -Path Cargo.toml -Pattern '^version = "([\d.]+)"'
$ver = $m.Matches[0].Groups[1].Value
$iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
          "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) { throw 'Inno Setup 6 nao encontrado.' }

Push-Location app
# a pasta dos textos pode estar somente leitura, e o gen-l10n se recusa a usa-la
attrib -R lib\l10n; attrib -R lib\l10n\*
flutter build windows --release; Assert-Ok 'flutter build'
Pop-Location
foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll', 'DirectML.dll') {
  if (-not (Test-Path "app\build\windows\x64\runner\Release\$dll")) { throw "$dll nao foi junto (CMakeLists)" }
}
if ((Get-Item app\build\windows\x64\runner\Release\DirectML.dll).LinkType) { throw 'DirectML.dll e um atalho (CMakeLists)' }
& $iscc "/DAppVer=$ver" installer\kara-o-que.iss; Assert-Ok 'Inno Setup'
Get-Item dist\Kara-o-que-Setup.exe | Select-Object Name, @{n='MB'; e={[math]::Round($_.Length/1MB, 1)}}
