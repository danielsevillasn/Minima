# AGENTS.md — Especificación técnica de Mínima

## 1. Visión y principios de ingeniería
- **Propósito:** App móvil minimalista y *local-first* para gestionar **Tareas, Hábitos, Proyectos y Estudios** con máxima velocidad en móvil (dispositivo principal: Samsung Galaxy S25 FE) y preparación futura para escritorio (Windows).
- **Cero sobreingeniería (regla Ponytail):** Añade dependencias solo si son estrictamente necesarias. Prioriza widgets ligeros, código claro y pruebas unitarias en la lógica de negocio.
- **Consumo mínimo de memoria:** Prohibido usar servicios en segundo plano, *foreground services* o *timers* activos para notificaciones. Toda programación de avisos se delega al planificador nativo del SO.
- **Entorno:** Respeta el SDK y la configuración ya generada en `pubspec.yaml` (Dart `^3.14.4`, Android + Windows). No introduzcas librerías obsoletas; consulta Context7 MCP o Dart MCP ante cualquier duda de API.

## 2. Stack aprobado
- **UI y lógica:** Flutter (Dart).
- **Base de datos local:** SQLite con `drift` (`drift_flutter` + `sqlite3 vía Native Assets`).
- **Iconos propios:** `flutter_svg` (prohibido usar emojis del sistema en la UI principal).
- **Notificaciones locales:** `flutter_local_notifications` + `timezone`.
- **Exportación e importación:** `share_plus`, `file_picker`, `path_provider`.

## 3. Sistema visual estricto
Usa exclusivamente esta paleta (tema oscuro único):
- `#0F0F0F` — Fondo principal y texto sobre botones `#5DD62C`.
- `#202020` — Superficies, tarjetas, barra inferior y casillas pendientes.
- `#5DD62C` — Acento principal: botón `+`, racha, completado, barras de progreso, nivel **Clave (10)**.
- `#337418` — Acento secundario: etiquetas activas, barras secundarias, nivel **Importante (6–9)**.
- `#F8F8F8` — Texto e iconos base (opacidad 55–65 % para metadatos y nivel **Leve 1–5**).

### Escala de importancia (1–10)
- Orden obligatorio en listados diarios y planificados: descendente (`10` → `1`).
- **10 · Clave:** Insignia sólida `#5DD62C`, texto `#0F0F0F` en negrita y borde izquierdo fino `#5DD62C`.
- **6–9 · Importante:** Insignia `#337418`, texto `#F8F8F8`.
- **1–5 · Leve:** Insignia `#0F0F0F` con borde sutil y texto `#F8F8F8` atenuado.

### Iconos SVG propios
- Ubicación: `assets/icons/` (12–16 SVGs monocromáticos generales).
- Especificación: `viewBox="0 0 24 24"`, trazo uniforme (`stroke-width="1.75"`, `stroke-linecap="round"`), coloreados dinámicamente en Flutter (`#F8F8F8` pendiente / `#5DD62C` completado).

## 4. Arquitectura de pantallas y navegación
Barra inferior fija con **3 pestañas** (`Hoy`, `Áreas`, `Planificar`).
- **Regla del botón flotante `+`:** SOLO aparece en `Hoy` y `Planificar`. En `Áreas` no hay FAB global; cada módulo gestiona su propia creación interna.
- **Preparación para escritorio:** Centralizar la navegación en un *shell* adaptable para sustituir en el futuro la barra inferior por `NavigationRail` cuando `width >= 800`.

### 1) Hoy
- Cabecera con logo de Mínima y **racha de disciplina** interactiva (al tocar abre detalle de racha actual, mejor racha, margen de gracia `0..2` e historial visual de 30 días). Un día cumple si se completa `>= 80 %` de los hábitos diarios programados y el `100 %` de las tareas nivel `10` de ese día (si no hay nivel `10`, bastan los hábitos). Tolerancia: 1 o 2 días fallados consecutivos no suman ni rompen la racha; solo se reinicia a `0` al acumular **más de 2 días consecutivos fallados** (`>= 3`). Los días sin hábitos ni tareas clave no penalizan.
- Carrusel horizontal compacto de hábitos del día con SVGs tocables en 1 toque (o abriendo cronómetro modal sin procesos en segundo plano para hábitos `timer`).
- Lista de tareas del día ordenadas `10 → 1`. Cada casilla es compacta en 2 líneas: check + SVG | título + línea resumida (`Área · Hora · Lím. Fecha`) | insignia `1–10`.

### 2) Áreas (4 módulos independientes)
- **Estudios:** Personalizado para asignaturas. Progreso en `%` calculado automáticamente por tareas finalizadas, fecha de próximo examen, notas en Markdown, **tablero Kanban** (`Por hacer`, `En proceso`, `Finalizado`) y botón de exportación a Markdown para agentes.
- **Proyectos:** Personalizado para proyectos. Progreso en `%`, fase actual, notas en Markdown, **tablero Kanban** (`Por hacer`, `En proceso`, `Finalizado`) y botón de exportación a Markdown para agentes.
- **Hábitos:** Lista de hábitos donde cada tarjeta muestra un **mini gráfico integrado** (últimos 7–14 días) y `%` mensual, ordenable de menor a mayor cumplimiento para detectar qué mejorar.
- **Tareas:** Vista global filtrable por área, importancia y estado, mostrando todas las propiedades y la **descripción completa** si existe.

### 3) Planificar
- Tira superior navegable libremente hacia días **anteriores** (historial) y **siguientes** (agenda futura), más botón rápido `Hoy`.
- Desglose diario completo: resumen de carga, hábitos programados y tareas del día ordenadas `10 → 1`.
- El botón `+` preselecciona automáticamente la fecha que se está consultando.

## 5. Modelo de datos (`Drift` / SQLite, `schemaVersion = 2`)
- `containers`: `id`, `name`, `type` (`study` | `project`), `icon_key`, `phase_or_term`, `target_date`, `notes_md`, `archived`, `created_at`.
- `tasks`: `id`, `title`, `description`, `importance` (`1..10`), `kanban_status` (`todo` | `in_progress` | `done`), `scheduled_date`, `due_at`, `container_id` (nullable FK), `icon_key`, `completed_at`, `created_at`.
- `habits`: `id`, `title`, `icon_key`, `frequency_mask`, `target_count` (repeticiones en `count`, minutos mínimos en `timer`), `tracking_mode` (`count` | `timer`), `active`, `created_at`.
- `habit_logs`: `id`, `habit_id` (FK), `log_date`, `completed_count`, `elapsed_seconds`.
- `app_settings`: `morning_reminder_enabled`, `morning_reminder_hour`, `morning_reminder_minute`, `streak_threshold`, `active_timer_habit_id`, `active_timer_started_at`.

## 6. Notificaciones y exportadores
- **Notificaciones Android:** Permisos `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM` y `RECEIVE_BOOT_COMPLETED`.
  - Recordatorio matutino diario configurable para abrir la app.
  - Al crear, editar o completar una tarea: si `importance == 10`, no está completada y `due_at - 2h > ahora`, programar aviso exacto 2 horas antes usando el `id` de la tarea; en caso contrario, cancelar cualquier aviso previo de ese `id`.
- **Backup integral (`.json`):** Exporta e importa todas las tablas con `schema_version: 2` para portabilidad entre dispositivos.
- **Exportador Markdown por Estudio/Proyecto:** Genera un `.md` estructurado con metadatos, progreso, notas y tareas agrupadas por columna Kanban (`En proceso`, `Por hacer`, `Finalizado`), prioridad, fecha límite y descripción, listo para pasarlo a un agente IA.

## 7. Verificación y flujo Git
- Antes de dar una tarea por terminada, ejecutar `flutter analyze` y `flutter test` sin errores.
- Mensajes de commit en español, concisos (~55–65 caracteres, sin punto final) usando `feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`.