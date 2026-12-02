# P04 — E01 a E03
Fecha: 01/12/2026 (Chile).

## E01 Definición
Aplicación de tareas personales, orientada al portafolio junior. Flutter/Dart + GetX; versión web demostrable, Android/iOS como objetivos posteriores.

## E02 Alcance
M01 dashboard; M02 CRUD; M03 estados; M04 prioridades; M05 categorías; M06 búsqueda y filtros; M07 fechas límite; M08 persistencia. No autenticación, backend, pagos, sincronización, notificaciones ni IA.

## E03 Arquitectura
UI Stateless/GetView -> controlador GetX -> contrato TaskRepository -> LocalTaskRepository -> SharedPreferences. Modelo de dominio inmutable, filtrado puro, almacenamiento versionado. Las operaciones se serializan con bloqueo de estado ocupado y solo actualizan la colección tras persistir correctamente. No se sobrescriben datos si la carga falla.

## Criterio de aceptación
Compilación Flutter Web, revisión básica crear/editar/completar/eliminar y recargar, demo pública, código en repositorio y ficha en portafolio. CI avanzada no bloqueante.

## Estado
E01–E03 definidos, E04–E05 candidato inicial sin validar. SDK y repositorio remoto no disponibles. No afirmar cierre ni publicación.
