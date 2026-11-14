# Cómo trabajamos

## Flujo por tarea

1. **Elegir un issue** del milestone actual (por ejemplo, #3 "Navegación con menú inferior").
2. **Crear una rama** desde `main` con un nombre corto:
   - `feature/...` para algo nuevo (ej. `feature/menu-inferior`)
   - `fix/...` para corregir un error
   - `docs/...` para documentación
3. **Hacer commits pequeños**, cada uno con un solo cambio y un mensaje claro en español:
   - `Agrega menú inferior con 5 pestañas`
   - `Corrige color del botón en modo oscuro`
4. **Abrir un pull request (PR)** hacia `main`. En la descripción va `Closes #3`, para que el issue se cierre solo al unirlo. Tiene que ir en inglés (`Closes`, `Fixes` o `Resolves`), porque GitHub no reconoce "Cierra".
5. **Revisar:** la revisión automática (CI) tiene que salir en verde. Luego se prueba la app en el emulador.
6. **Unir (merge)** el PR a `main` y borrar la rama.

## Reglas simples

- `main` siempre debe funcionar: nada se sube directo a `main`, todo entra por PR.
- Nunca se suben contraseñas, llaves de firma ni archivos `.env` al repositorio.
- El contenido (módulos, preguntas, autores) va en `assets/data/` como JSON, no escrito dentro del código.

## Estructura de carpetas

```
lib/
  app/            arranque de la app, rutas y tema
  core/           utilidades compartidas (widgets, colores, helpers)
  features/
    modules/      módulos y lecciones
    quiz/         motor de quizzes
    progress/     progreso, racha y calendario
    authors/      autores y escuelas
    schedule/     horario y agenda
    profile/      perfil y ajustes
assets/
  data/           contenido en JSON
  fonts/          tipografías
test/             pruebas
```
