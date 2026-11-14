# Instalar PsicoAPP en un celular Android

## 1. Crear la llave de firma (solo la primera vez)

```bash
powershell -ExecutionPolicy Bypass -File tool\firma\crear_llave.ps1
```

- La llave queda en `C:\dev\llaves\psicoapp-upload.jks`, **fuera del repositorio**.
- `keytool` pide una contraseña dos veces. No se ve al escribir.
- **Respalda el archivo `.jks` y su contraseña** (pendrive, gestor de contraseñas). Sin ellos no se puede actualizar la app instalada ni publicarla en Google Play.

## 2. Compilar el APK

```bash
powershell -ExecutionPolicy Bypass -File tool\firma\compilar_apk.ps1
```

- Pide la contraseña en un campo oculto y la usa solo mientras compila.
- El APK queda en `C:\Proyectos\psicoapp-apk\PsicoAPP-<versión>.apk`.

## 3. Pasar el APK al celular

Cualquiera de estas sirve:
- **Cable USB:** conecta el celular, elige "Transferencia de archivos" y copia el APK a la carpeta *Descargas*.
- **Google Drive o correo:** súbelo y ábrelo desde el celular.

## 4. Instalar

1. En el celular, abre el APK desde *Archivos* → *Descargas*.
2. Android avisará que la app viene de una fuente desconocida: toca **Configuración** y activa **Permitir de esta fuente** solo para la app con la que lo abriste.
3. Toca **Instalar**.

## Actualizar

Sube la versión en `pubspec.yaml` (por ejemplo `1.0.1+2`), compila de nuevo e instala el APK nuevo **encima** del anterior: el avance se mantiene porque está firmado con la misma llave.
