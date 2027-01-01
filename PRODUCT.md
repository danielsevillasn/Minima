# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Uso personal propio: un estudiante y desarrollador en un Samsung Galaxy S25 FE que necesita unificar en un solo lugar la gestión diaria de estudios, proyectos, tareas y hábitos con máxima velocidad y sin fricción.

No hay otros segmentos de usuario ni lanzamiento público confirmado en esta etapa.

## Product Purpose

Mínima es una aplicación móvil *local-first* para gestionar **Tareas, Hábitos, Proyectos y Estudios** desde una única interfaz rápida, oscura y offline. Existe para sustituir la dispersión entre varias apps lentas o dependientes de la nube por un centro de ejecución diaria ágil.

El éxito significa poder abrir la app, registrar o completar hábitos en un toque, ejecutar tareas ordenadas por prioridad real (`10 → 1`), mantener la racha de disciplina diaria, seguir el avance de asignaturas y proyectos con Kanban, y conservar portabilidad total de los datos sin consumo residente en memoria.

## Positioning

Combina en una sola app *local-first* la captura ágil de Google Tasks, el seguimiento de hábitos de HabitNow y la organización modular por proyectos de Notion, sin latencia de nube ni servicios en segundo plano (0 MB residentes: los avisos se delegan al planificador nativo `AlarmManager` de Android). Además, integra exportación estructurada en Markdown por Estudio o Proyecto pensada para continuar el trabajo directamente junto a un agente IA.

## Operating Context

- **Entorno principal:** Android en Samsung Galaxy S25 FE; adaptación futura prevista para escritorio en Windows (Fase 6, cambiando barra inferior por `NavigationRail` cuando `width >= 800`).
- **Idioma:** Exclusivamente español.
- **Rituales diarios:**
  - Ejecución en `Hoy`: consulta de racha de disciplina, marcado de hábitos del día en un toque y revisión de tareas ordenadas `10 → 1`.
  - Gestión modular en `Áreas`: seguimiento por asignatura (`Estudios`), por proyecto (`Proyectos`), análisis de constancia (`Hábitos`) y vista filtrable global (`Tareas`).
  - Revisión temporal en `Planificar`: consulta libre de días anteriores (historial) y futuros (agenda), con creación preseleccionando la fecha activa.
- **Herramientas externas y portabilidad:** Cambio de dispositivo mediante backup integral `.json` (`schema_version: 1`) y trabajo asistido por agentes IA mediante exportación `.md` por Estudio/Proyecto.
- **Documentación del repositorio:** Especificación técnica viva en `AGENTS.md` y resumen/hoja de ruta en `README.md`.

## Capabilities and Constraints

### Arquitectura funcional confirmada
- **Navegación fija de 3 pestañas:** `Hoy`, `Áreas` y `Planificar`, centralizada en un *shell* adaptable para futura expansión a Windows (`NavigationRail` con `width >= 800`).
- **Regla de creación (`+`):** El FAB global `+` solo aparece en `Hoy` y `Planificar` (preseleccionando la fecha consultada). En `Áreas` no existe FAB global; cada módulo gestiona su propia creación interna.
- **Hoy:** Logo y racha de disciplina, carrusel horizontal compacto de hábitos tocables en un toque y lista de tareas del día ordenadas `10 → 1` en 2 líneas compactas.
- **Áreas (4 módulos independientes):**
  - *Estudios:* Progreso automático en `%`, fecha de próximo examen, notas en Markdown, tablero Kanban (`Por hacer`, `En proceso`, `Finalizado`) y exportación a Markdown.
  - *Proyectos:* Progreso automático en `%`, fase actual, notas en Markdown, tablero Kanban (`Por hacer`, `En proceso`, `Finalizado`) y exportación a Markdown.
  - *Hábitos:* Tarjetas con mini gráfico integrado (últimos 7–14 días) y `%` mensual, ordenable de menor a mayor cumplimiento.
  - *Tareas:* Vista global filtrable por área, importancia y estado, mostrando todas las propiedades y la descripción completa si existe.
- **Planificar:** Tira superior navegable a pasado y futuro con acceso rápido `Hoy`, resumen de carga, hábitos programados y tareas ordenadas `10 → 1`.

### Reglas de negocio y terminología
- **Escala de importancia (1–10):** Orden descendente obligatorio (`10 → 1`) en listados diarios y planificados: `10` = **Clave**, `6–9` = **Importante**, `1–5` = **Leve**.
- **Racha de disciplina:** Un día suma racha si se completa `>= 80 %` de los hábitos diarios programados y el `100 %` de las tareas nivel `10` de ese día (si no hay tareas nivel `10`, bastan los hábitos).
- **Modelo de datos local (SQLite / `drift`):** Tablas `containers` (`study` | `project`), `tasks`, `habits`, `habit_logs` y `app_settings`.
- **Notificaciones nativas (Android):** Permisos `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM` y `RECEIVE_BOOT_COMPLETED`. Recordatorio matutino diario configurable. Al crear, editar o completar una tarea nivel `10`, si no está completada y `due_at - 2h > ahora`, programar aviso exacto 2 horas antes usando el `id` de la tarea; en otro caso, cancelar cualquier aviso previo de ese `id`.
- **Backup e interoperabilidad:** Backup/importación integral `.json` con `schema_version: 1`; exportador `.md` por Estudio/Proyecto con metadatos, progreso, notas y tareas agrupadas por columna Kanban (`En proceso`, `Por hacer`, `Finalizado`), prioridad, fecha límite y descripción.

### Restricciones técnicas y de ingeniería
- **Stack aprobado (`AGENTS.md` / `pubspec.yaml`):** Flutter (Dart `^3.14.4`), `drift` (`drift_flutter` + `sqlite3_flutter_libs`), `flutter_svg`, `flutter_local_notifications` + `timezone`, `share_plus`, `file_picker` y `path_provider`. Sin librerías obsoletas ni dependencias innecesarias.
- **Consumo mínimo de memoria:** Prohibidos servicios en segundo plano, *foreground services* o *timers* activos para notificaciones.
- **Verificación:** `flutter analyze` y `flutter test` sin errores antes de cerrar cada tarea; pruebas unitarias centradas en la lógica de negocio.

### Decisiones abiertas
- No está confirmada una futura distribución pública ni el soporte multiidioma (inglés u otros) más allá del español inicial.
- La lista definitiva de 12–16 iconos SVG en `assets/icons/` aún no existe en el repositorio.

## Brand Commitments

- **Nombre:** Mínima (`minima_app`).
- **Voz y copy:** Conciso, directo y en español.
- **Restricciones visuales vinculantes (registradas en `AGENTS.md`, sin expandir aquí):** Tema oscuro único con la paleta estricta definida en `AGENTS.md` (`#0F0F0F`, `#202020`, `#5DD62C`, `#337418`, `#F8F8F8`), e iconos SVG propios monocromáticos en `assets/icons/` (prohibido usar emojis del sistema en la UI principal).
- **Símbolo conceptual:** 4 bloques modulares (Tareas, Hábitos, Proyectos, Estudios) + check, documentado en `docs/assets/Idea_logo.png`.

## Evidence on Hand

- `AGENTS.md`: especificación técnica, reglas de negocio, modelo de datos y restricciones vinculantes.
- `README.md`: visión del producto, decisiones técnicas clave y hoja de ruta por fases (Fases 1–6).
- `docs/assets/Idea_logo.png`: concepto de logotipo (4 áreas + check).
- `docs/assets/Mockup_minima.png`: mockup conceptual inicial de las 3 pantallas (`Hoy`, `Áreas`, `Planificar`). Incluye emojis y acentos de color de referencia que quedan supeditados a la regla vinculante de `AGENTS.md` (SVGs monocromáticos y paleta estricta de 5 colores).
- `lib/main.dart` y `test/widget_test.dart`: plantilla inicial por defecto de Flutter (aún sin implementar las pantallas de Mínima).
- **Ausencias que no deben fabricarse:** No existen aún datos reales de uso, testimonios, métricas de rendimiento medidas, precios, ni claims de publicación en tiendas.

## Product Principles

1. **Velocidad en un gesto:** Priorizar flujos móviles ágiles y compactos para capturar, completar y consultar sin fricción diaria.
2. **Local-first sin consumo residente:** Funcionar 100 % offline, con datos bajo control del usuario y 0 servicios o timers en segundo plano.
3. **Cero sobreingeniería:** Añadir dependencias y complejidad solo cuando sean estrictamente necesarias; lógica clara y testeable.
4. **Disciplina transparente:** Reglas explícitas y verificables para prioridades (`10 → 1`) y racha diaria.
5. **Portabilidad y continuidad con IA:** Facilitar el respaldo integral (`.json`) y la exportación estructurada (`.md`) para trabajar sin ataduras.

## Accessibility & Inclusion

- **Idioma:** Solo español en la interfaz y textos del producto.
- **Estándares Android requeridos:** Áreas táctiles mínimas de `48 × 48 dp` (con separación adecuada), compatibilidad con el escalado de fuente del sistema (`sp`), soporte para lector de pantalla (TalkBack / etiquetas semánticas) y contraste suficiente (objetivo WCAG AA).
