# Compila el APK firmado de PsicoAPP para instalarlo en un teléfono.
#
# Uso (desde la raíz del proyecto):
#   powershell -ExecutionPolicy Bypass -File tool\firma\compilar_apk.ps1
#
# Pide la contraseña de la llave en un campo oculto y la entrega a Gradle
# solo mientras compila (no se guarda en ningún archivo). El APK queda en
# C:\Proyectos\psicoapp-apk\PsicoAPP-<versión>.apk

param(
    [string]$Llave = 'C:\dev\llaves\psicoapp-upload.jks',
    [string]$Salida = 'C:\Proyectos\psicoapp-apk'
)

$ErrorActionPreference = 'Stop'
$proyecto = Resolve-Path (Join-Path $PSScriptRoot '..\..')
Set-Location $proyecto

if (-not (Test-Path $Llave)) {
    Write-Host "No encuentro la llave en $Llave." -ForegroundColor Red
    Write-Host 'Créala primero con tool\firma\crear_llave.ps1'
    exit 1
}

$segura = Read-Host 'Contraseña de la llave' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($segura)
try {
    $env:PSICOAPP_KEYSTORE = $Llave
    $env:PSICOAPP_KEY_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
    flutter build apk --release
    $codigo = $LASTEXITCODE
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
    Remove-Item Env:PSICOAPP_KEY_PASSWORD -ErrorAction SilentlyContinue
    Remove-Item Env:PSICOAPP_KEYSTORE -ErrorAction SilentlyContinue
}

if ($codigo -ne 0) {
    Write-Host 'La compilación falló. ¿La contraseña es correcta?' -ForegroundColor Red
    exit $codigo
}

$version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value
$nombre = "PsicoAPP-$($version -replace '\+', '-build').apk"
New-Item -ItemType Directory -Force $Salida | Out-Null
$destino = Join-Path $Salida $nombre
Copy-Item 'build\app\outputs\flutter-apk\app-release.apk' $destino -Force

$mb = [math]::Round((Get-Item $destino).Length / 1MB, 1)
Write-Host ''
Write-Host "APK listo: $destino ($mb MB)" -ForegroundColor Green
