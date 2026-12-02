# Task Manager — P04 / V0.1

Gestión personal de tareas con Flutter, Dart, GetX y SharedPreferences. Aplicación sin cuenta, backend ni API de pago.

## Estado
Candidato inicial de código fuente, no compilado. Repositorio público creado el 02/12/2026; importación a rama feat/p04-v0.1. El entorno de ChatGPT no dispone del SDK de Flutter ni Dart. No se afirma que las pruebas hayan pasado ni que exista una demo publicada.

## Ejecutar
Con Flutter estable instalado, desde la raíz:

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter build web --release
```

El directorio web está incluido. Para generar plataformas nativas, utilizar `flutter create --platforms=android,ios .` en una copia y revisar los archivos generados; no se incluyen proyectos nativos precompilados. Conservar `pubspec.lock` generado. Publicar `build/web` como sitio estático en Vercel, sin servidor ni GitHub Actions obligatorio.

## Arquitectura
- `lib/domain`: modelo inmutable, estados, prioridades y filtros puros.
- `lib/data`: contrato del repositorio y persistencia JSON versionada.
- `lib/controllers`: GetX, cambios reactivos y confirmación de persistencia.
- `lib/ui`: widgets Stateless/GetView, dashboard y editor de tareas.
- `test`: cuatro casos unitarios preparados, no ejecutados.

## Alcance
CRUD, tres estados, categorías, prioridad, fecha límite, búsqueda, filtros, estadísticas y persistencia. La app comienza vacía. El almacenamiento es específico del dispositivo/navegador; no sincroniza entre equipos. Interfaz responsive candidata, pendiente de comprobación visual.

Repositorio: https://github.com/josuegarcia1/task-manager. Licencia MIT. No modificar P00–P03 ni el CV.
