# Rebuild Waze with the AARE guidance patch.
#
#   .\apply-patch.ps1 -BaseApk C:\waze\base.apk -Keystore C:\waze\my.keystore `
#       -KeyAlias waze -KeystorePass wazepatch -KeyPass wazepatch `
#       -Splits C:\waze\split_config.arm64_v8a.apk,C:\waze\split_config.xhdpi.apk,C:\waze\split_config.pt.apk
#
# Needs: JDK 8+, Python 3.8+, Android build-tools (zipalign, apksigner), baksmali/smali 3.x.
# The APK is never redistributed: patch the copy of Waze you own and keep it for yourself.

param(
    [Parameter(Mandatory = $true)][string]$BaseApk,
    [Parameter(Mandatory = $true)][string]$Keystore,
    [Parameter(Mandatory = $true)][string]$KeyAlias,
    [string]$KeystorePass = '',
    [string]$KeyPass = '',
    [string]$WorkDir = '',
    [string]$OutDir = '',
    [string]$BaksmaliJar = 'baksmali.jar',
    [string]$SmaliJar = 'smali.jar',
    [string]$Python = 'python',
    [string]$Apksigner = '',
    [string]$Zipalign = '',
    [string[]]$Splits = @()
)

$ErrorActionPreference = 'Stop'
# $PSScriptRoot is empty in param defaults on Windows PowerShell 5.1: fill them here.
if (-not $WorkDir) { $WorkDir = Join-Path $PSScriptRoot '..\work' }
if (-not $OutDir) { $OutDir = Join-Path $PSScriptRoot '..\out' }

function Assert-LastExit([string]$What) {
    if ($LASTEXITCODE -ne 0) { throw "$What failed (exit $LASTEXITCODE)" }
}

function Resolve-AndroidTool([string]$Given, [string]$Name) {
    if ($Given) { return $Given }
    $sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { $env:ANDROID_SDK_ROOT }
    if (-not $sdk) { throw "set ANDROID_HOME (or pass -Apksigner/-Zipalign)" }
    $tools = Join-Path $sdk 'build-tools'
    $latest = Get-ChildItem $tools -Directory | Sort-Object Name -Descending | Select-Object -First 1
    if (-not $latest) { throw "no build-tools in $tools" }
    $exe = Join-Path $latest.FullName $Name
    if (-not (Test-Path $exe)) { throw "$exe not found" }
    return $exe
}

$Apksigner = Resolve-AndroidTool $Apksigner 'apksigner.bat'
$Zipalign = Resolve-AndroidTool $Zipalign 'zipalign.exe'
New-Item -ItemType Directory -Force -Path $WorkDir, $OutDir | Out-Null
$work = (Resolve-Path $WorkDir).Path
$out = (Resolve-Path $OutDir).Path
$smaliDir = Join-Path $work 'smali'

# 1. classes5.dex out of the APK
Write-Host '==> extracting classes5.dex'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$dex = Join-Path $work 'classes5.dex'
$zip = [System.IO.Compression.ZipFile]::OpenRead((Resolve-Path $BaseApk).Path)
try {
    $entry = $zip.GetEntry('classes5.dex')
    if (-not $entry) { throw "$BaseApk has no classes5.dex" }
    [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $dex, $true)
} finally { $zip.Dispose() }

# 2. disassemble
Write-Host '==> baksmali'
if (Test-Path $smaliDir) { Remove-Item $smaliDir -Recurse -Force }
& java -jar $BaksmaliJar d $dex -o $smaliDir
Assert-LastExit 'baksmali'

# 3. add the client and hook it in
Write-Host '==> adding the AARE client and hooks'
$clientDir = Join-Path $smaliDir 'com\waze\aare'
New-Item -ItemType Directory -Force -Path $clientDir | Out-Null
Copy-Item (Join-Path $PSScriptRoot '..\smali\com\waze\aare\*.smali') $clientDir -Force
& $Python (Join-Path $PSScriptRoot 'inject.py') --smali $smaliDir
Assert-LastExit 'inject.py'

# 4. assemble
Write-Host '==> smali'
$patchedDex = Join-Path $work 'classes5-patched.dex'
& java -jar $SmaliJar a $smaliDir -o $patchedDex
Assert-LastExit 'smali'

# 5. repack and align
Write-Host '==> repack'
$patchedApk = Join-Path $work 'base-patched.apk'
& $Python (Join-Path $PSScriptRoot 'repack.py') --base $BaseApk --dex $patchedDex --out $patchedApk
Assert-LastExit 'repack.py'
$alignedApk = Join-Path $work 'base-aligned.apk'
& $Zipalign -f -p 4 $patchedApk $alignedApk
Assert-LastExit 'zipalign'

# 6. sign (the splits with the same key, or Android refuses the install)
function Invoke-Sign([string]$In, [string]$Out) {
    $signArgs = @('sign', '--ks', (Resolve-Path $Keystore).Path, '--ks-key-alias', $KeyAlias, '--out', $Out)
    if ($KeystorePass) { $signArgs += @('--ks-pass', "pass:$KeystorePass") }
    if ($KeyPass) { $signArgs += @('--key-pass', "pass:$KeyPass") }
    $signArgs += $In
    & $Apksigner @signArgs
    Assert-LastExit "apksigner $In"
}
Write-Host '==> signing'
$signedBase = Join-Path $out 'base-signed.apk'
Invoke-Sign $alignedApk $signedBase
$signedSplits = @()
foreach ($split in $Splits) {
    $name = [System.IO.Path]::GetFileNameWithoutExtension($split) + '-signed.apk'
    $target = Join-Path $out $name
    Invoke-Sign (Resolve-Path $split).Path $target
    $signedSplits += $target
}

Write-Host ''
Write-Host 'Done. Uninstall Waze first (the signature changed), then:'
$install = "adb install-multiple -r -g --no-incremental `"$signedBase`""
foreach ($s in $signedSplits) { $install += " `"$s`"" }
Write-Host $install
Write-Host ''
Write-Host 'Check the AARE side with: adb logcat -s AareWazePcm Aare:I'
