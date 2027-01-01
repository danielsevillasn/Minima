import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/database/app_database.dart';
import '../data/database/converters.dart';
import '../data/repositories/habit_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../theme/app_theme.dart';
import 'app_icons.dart';

/// Formatea segundos como `MM:SS` o `HH:MM:SS` si alcanza 1 hora.
String formatElapsedClock(int totalSeconds) {
  final clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final hours = clamped ~/ 3600;
  final minutes = (clamped % 3600) ~/ 60;
  final seconds = clamped % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    final hh = hours.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }
  return '$mm:$ss';
}

/// Formatea tiempo resumido en minutos respecto al mínimo (ej. `32m / 25m`).
String formatTimerProgressShort(int elapsedSeconds, int targetMinutes) {
  final mins = elapsedSeconds ~/ 60;
  return '${mins}m / ${targetMinutes}m';
}

/// Hoja modal de cronómetro sin procesos en segundo plano.
///
/// Persiste `active_timer_habit_id` y `active_timer_started_at` en `app_settings`
/// para sobrevivir al bloqueo de pantalla o cierre de la app con 0 MB en RAM.
Future<void> showHabitTimerSheet(
  BuildContext context, {
  required AppDatabase database,
  required Habit habit,
  required DateTime date,
  DateTime Function() nowProvider = DateTime.now,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    ),
    builder: (context) => HabitTimerSheet(
      database: database,
      habit: habit,
      date: date,
      nowProvider: nowProvider,
    ),
  );
}

class HabitTimerSheet extends StatefulWidget {
  const HabitTimerSheet({
    super.key,
    required this.database,
    required this.habit,
    required this.date,
    this.nowProvider = DateTime.now,
  });

  final AppDatabase database;
  final Habit habit;
  final DateTime date;
  final DateTime Function() nowProvider;

  @override
  State<HabitTimerSheet> createState() => _HabitTimerSheetState();
}

class _HabitTimerSheetState extends State<HabitTimerSheet> {
  late final HabitRepository _habitRepo;
  late final SettingsRepository _settingsRepo;
  late final DateTime _day;

  int _storedSeconds = 0;
  DateTime? _runningSince;
  Timer? _uiTicker;
  bool _loaded = false;

  int get _minSeconds => widget.habit.targetCount * 60;

  int get _liveElapsedSeconds {
    if (_runningSince == null) return _storedSeconds;
    final delta = widget.nowProvider().difference(_runningSince!).inSeconds;
    return _storedSeconds + (delta > 0 ? delta : 0);
  }

  @override
  void initState() {
    super.initState();
    _habitRepo = HabitRepository(widget.database);
    _settingsRepo = SettingsRepository(widget.database);
    _day = normalizeDate(widget.date);
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    final logs = await _habitRepo.getLogsForDate(_day);
    final existing = logs.where((l) => l.habitId == widget.habit.id).firstOrNull;
    final settings = await _settingsRepo.get();

    final isRunningForThisHabit =
        settings.activeTimerHabitId == widget.habit.id &&
        settings.activeTimerStartedAt != null &&
        normalizeDate(settings.activeTimerStartedAt!) == _day;

    if (!mounted) return;
    setState(() {
      _storedSeconds = existing?.elapsedSeconds ?? 0;
      _runningSince = isRunningForThisHabit
          ? settings.activeTimerStartedAt
          : null;
      _loaded = true;
    });
    if (_runningSince != null) {
      _startUiTicker();
    }
  }

  void _startUiTicker() {
    _uiTicker?.cancel();
    _uiTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _stopUiTicker() {
    _uiTicker?.cancel();
    _uiTicker = null;
  }

  @override
  void dispose() {
    _stopUiTicker();
    super.dispose();
  }

  Future<void> _toggleStartPause() async {
    if (_runningSince == null) {
      final startedAt = widget.nowProvider();
      await _settingsRepo.startHabitTimer(widget.habit.id, startedAt);
      if (!mounted) return;
      setState(() => _runningSince = startedAt);
      _startUiTicker();
    } else {
      final total = _liveElapsedSeconds;
      _stopUiTicker();
      await _habitRepo.setElapsedSeconds(
        habitId: widget.habit.id,
        date: _day,
        elapsedSeconds: total,
      );
      await _settingsRepo.clearHabitTimer();
      if (!mounted) return;
      setState(() {
        _storedSeconds = total;
        _runningSince = null;
      });
    }
  }

  Future<void> _adjustMinutes(int deltaMinutes) async {
    final base = _liveElapsedSeconds;
    final next = (base + deltaMinutes * 60).clamp(0, 86400);
    await _habitRepo.setElapsedSeconds(
      habitId: widget.habit.id,
      date: _day,
      elapsedSeconds: next,
    );
    if (_runningSince != null) {
      final restarted = widget.nowProvider();
      await _settingsRepo.startHabitTimer(widget.habit.id, restarted);
      if (!mounted) return;
      setState(() {
        _storedSeconds = next;
        _runningSince = restarted;
      });
    } else {
      if (!mounted) return;
      setState(() => _storedSeconds = next);
    }
  }

  Future<void> _saveAndClose() async {
    final total = _liveElapsedSeconds;
    _stopUiTicker();
    await _habitRepo.setElapsedSeconds(
      habitId: widget.habit.id,
      date: _day,
      elapsedSeconds: total,
    );
    if (_runningSince != null) {
      await _settingsRepo.clearHabitTimer();
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final elapsed = _liveElapsedSeconds;
    final ratio = _minSeconds == 0
        ? 0.0
        : (elapsed / _minSeconds).clamp(0.0, 1.0);
    final met = elapsed >= _minSeconds;
    final running = _runningSince != null;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AppIcon(
                    widget.habit.iconKey,
                    size: 20,
                    color: met ? AppColors.accent : AppColors.textPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.habit.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(
                    color: met ? AppColors.accent : AppColors.borderSubtle,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      formatElapsedClock(elapsed),
                      key: const ValueKey('timer_clock_display'),
                      style: TextStyle(
                        color: met ? AppColors.accent : AppColors.textPrimary,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      met
                          ? 'Mínimo cumplido · ${formatTimerProgressShort(elapsed, widget.habit.targetCount)}'
                          : 'Objetivo mínimo · ${formatTimerProgressShort(elapsed, widget.habit.targetCount)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: met ? AppColors.accent : AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: AppRadii.pillAll,
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 7,
                        backgroundColor: AppColors.surface,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('timer_minus_5m'),
                      onPressed: _loaded && elapsed > 0
                          ? () => _adjustMinutes(-5)
                          : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.borderSubtle),
                        minimumSize: const Size(0, 44),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      child: const Text('-5 min'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('timer_plus_5m'),
                      onPressed: _loaded ? () => _adjustMinutes(5) : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.borderSubtle),
                        minimumSize: const Size(0, 44),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      child: const Text('+5 min'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('timer_plus_15m'),
                      onPressed: _loaded ? () => _adjustMinutes(15) : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.borderSubtle),
                        minimumSize: const Size(0, 44),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      child: const Text('+15 min'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('timer_start_pause_button'),
                      onPressed: _loaded ? _toggleStartPause : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: running
                            ? AppColors.accent
                            : AppColors.textPrimary,
                        backgroundColor: running
                            ? AppColors.secondary
                            : AppColors.background,
                        side: BorderSide(
                          color: running
                              ? AppColors.accent
                              : AppColors.borderStrong,
                        ),
                        minimumSize: const Size.fromHeight(48),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      child: Text(
                        running ? 'Pausar' : 'Iniciar',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('timer_save_button'),
                      onPressed: _loaded ? _saveAndClose : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.background,
                        minimumSize: const Size.fromHeight(48),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      child: const Text(
                        'Guardar sesión',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
