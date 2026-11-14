# Crea la llave de firma de PsicoAPP (una sola vez).
#
# Uso:  powershell -ExecutionPolicy Bypass -File tool\firma\crear_llave.ps1
#
# keytool pedirá una contraseña dos veces: escríbela tú (no se muestra en
# pantalla). Guárdala en un lugar seguro junto con una copia del archivo
# .jks: sin ellos no se puede actualizar la app instalada.

param(
    [string]$Llave = 'C:\dev\llaves\psicoapp-upload.jks'
)

$ErrorActionPreference = 'Stop'

if (Test-Path $Llave) {
    Write-Host "Ya existe una llave en $Llave. No la reemplazo." -ForegroundColor Yellow
    exit 1
}

$keytool = 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe'
if (-not (Test-Path $keytool)) {
    $keytool = 'keytool'
}

New-Item -ItemType Directory -Force (Split-Path $Llave) | Out-Null

Write-Host ''
Write-Host 'Vas a crear la llave de firma de PsicoAPP.' -ForegroundColor Cyan
Write-Host 'Escribe una contraseña de al menos 6 caracteres (no se verá al escribir).'
Write-Host ''

& $keytool -genkeypair -v `
    -keystore $Llave `
    -storetype PKCS12 `
    -keyalg RSA -keysize 2048 -validity 10000 `
    -alias upload `
    -dname 'CN=PsicoAPP, O=mykeplos, C=CL'

if ($LASTEXITCODE -ne 0) {
    Write-Host 'No se pudo crear la llave.' -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host ''
Write-Host "Llave creada en $Llave" -ForegroundColor Green
Write-Host 'IMPORTANTE: respalda ese archivo y su contraseña en un lugar seguro.'
