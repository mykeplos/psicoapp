# PsicoAPP

App móvil para estudiantes de psicología, hecha con Flutter. Incluye módulos cortos con lecciones, quizzes, fichas de autores y una agenda académica. Más adelante tendrá un modo para psicólogas.

Nace de un prototipo web ("PsicoAPP Estudiantes"). Esta versión es una app nativa que se puede instalar en el teléfono.

## Cómo correr la app

Requisitos: Flutter (estable), Android SDK y un emulador o un teléfono Android conectado.

```bash
flutter pub get
flutter emulators --launch Pixel_8_API_37
flutter run
```

Con la app abierta, en la terminal: `r` recarga los cambios, `R` reinicia la app y `q` sale.

Para revisar el código y correr las pruebas:

```bash
flutter analyze
flutter test
```

## Instalar en un celular

Ver [docs/INSTALAR_EN_CELULAR.md](docs/INSTALAR_EN_CELULAR.md): cómo crear la llave de firma, compilar el APK e instalarlo.

## Hoja de ruta

El plan por etapas está en [docs/ROADMAP.md](docs/ROADMAP.md). Cada etapa es un [milestone](https://github.com/mykeplos/psicoapp/milestones) y cada tarea es un [issue](https://github.com/mykeplos/psicoapp/issues).

## Cómo trabajamos

Ver [docs/COMO_TRABAJAMOS.md](docs/COMO_TRABAJAMOS.md).
