# Mínima

Aplicación móvil *local-first* para gestionar **tareas, hábitos, proyectos y estudios** desde una sola interfaz oscura, rápida y sin fricción.

Diseñada combinando la captura ágil de Google Tasks, el seguimiento de hábitos de HabitNow y la organización modular por proyectos de Notion, eliminando la latencia en la nube y el consumo en segundo plano.

![Concepto de logo de Mínima](docs/assets/Idea_logo.png)

## Interfaz y pantallas principales

![Mockup de las 3 pantallas principales de Mínima](docs/assets/Mockup_minima.png)

1. **Hoy:** Centro de ejecución diaria con racha de disciplina, hábitos tocables en un gesto con iconos SVG propios y tareas priorizadas del `10` (Clave) al `1` (Leve).
2. **Áreas:** Cuatro módulos independientes (*Estudios*, *Proyectos*, *Hábitos* y *Tareas*). Estudios y Proyectos integran tablero **Kanban** (*Por hacer · En proceso · Finalizado*) con cálculo automático de avance y exportación a Markdown; Hábitos incluye mini gráficos de rendimiento por hábito; Tareas ofrece gestión global con descripciones completas.
3. **Planificar:** Agenda navegable hacia días pasados y futuros con desglose diario de carga, hábitos y tareas priorizadas.

## Decisiones técnicas clave

- **Arquitectura *Local-First* (Flutter + SQLite/Drift):** Compilación nativa ARM64 para arranque inmediato y uso 100 % offline, preparada para adaptarse en el futuro a escritorio (Windows).
- **Notificaciones con 0 MB en segundo plano:** Recordatorio matutino configurable y alerta automática 2 horas antes en tareas Clave (nivel 10) delegados directamente a `AlarmManager` de Android mediante `flutter_local_notifications`, sin servicios residentes en RAM.
- **Portabilidad total e integración con agentes IA:**
  - Exportación/importación completa de la base de datos en `.json` versionado para cambiar de dispositivo sin perder datos.
  - Exportación individual en `.md` por cada Estudio o Proyecto (estado Kanban, prioridades y descripciones) lista para continuar el trabajo junto a un agente de desarrollo.

## Hoja de ruta

- [x] Estructura base del proyecto, identidad visual y especificaciones (`AGENTS.md`)
- [x] **Fase 1:** Capa de datos SQLite (`Drift`), motor de rachas y tests unitarios
- [x] **Fase 2:** Tema oscuro (`#0F0F0F` / `#5DD62C`), set propio de iconos SVG y logo nativo
- [x] **Fase 3:** Pantallas `Hoy`, `Áreas` (con Kanban y gráficos de hábitos) y `Planificar`
- [x] **Fase 4:** Notificaciones nativas exactas y exportadores (`.json` y `.md`)
- [x] **Fase 5:** Optimización de APK (`split-per-abi`, R8) y validación en dispositivo real
- [ ] **Fase 6:** Layout adaptativo para Windows (`NavigationRail` y Kanban en columnas paralelas)

## Ejecución en local

```bash
flutter pub get
flutter test
flutter run
```

## Compilación Release (Android)

El perfil `release` aplica minificación R8 (`isMinifyEnabled`), reducción de recursos (`isShrinkResources`), reglas ProGuard para `flutter_local_notifications`/SQLite y firma condicional mediante `android/key.properties` (con fallback a clave `debug` si no existe).

```bash
flutter build apk --release --split-per-abi
```

- APK recomendado para móviles `ARM64` (p. ej. Galaxy S25 FE): `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (**20.6 MB**, `21,598,057` bytes).