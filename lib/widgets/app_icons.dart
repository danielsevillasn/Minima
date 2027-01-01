import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Registro tipado de los 14 iconos SVG monocromáticos propios de Mínima.
abstract final class AppIcons {
  static const String book = 'book';
  static const String graduation = 'graduation';
  static const String code = 'code';
  static const String folder = 'folder';
  static const String rocket = 'rocket';
  static const String task = 'task';
  static const String check = 'check';
  static const String streak = 'streak';
  static const String water = 'water';
  static const String dumbbell = 'dumbbell';
  static const String brain = 'brain';
  static const String calendar = 'calendar';
  static const String clock = 'clock';
  static const String notes = 'notes';
  static const String settings = 'settings';

  static const Map<String, String> _registry = {
    book: 'assets/icons/book.svg',
    graduation: 'assets/icons/graduation.svg',
    code: 'assets/icons/code.svg',
    folder: 'assets/icons/folder.svg',
    rocket: 'assets/icons/rocket.svg',
    task: 'assets/icons/task.svg',
    check: 'assets/icons/check.svg',
    streak: 'assets/icons/streak.svg',
    water: 'assets/icons/water.svg',
    dumbbell: 'assets/icons/dumbbell.svg',
    brain: 'assets/icons/brain.svg',
    calendar: 'assets/icons/calendar.svg',
    clock: 'assets/icons/clock.svg',
    notes: 'assets/icons/notes.svg',
    settings: 'assets/icons/settings.svg',
  };

  static const List<String> allKeys = [
    book,
    graduation,
    code,
    folder,
    rocket,
    task,
    check,
    streak,
    water,
    dumbbell,
    brain,
    calendar,
    clock,
    notes,
    settings,
  ];

  /// Devuelve la ruta del asset SVG; si `iconKey` no existe usa `task` como respaldo seguro.
  static String assetPath(String iconKey) =>
      _registry[iconKey] ?? _registry[task]!;

  static bool contains(String iconKey) => _registry.containsKey(iconKey);

  static Widget build(
    String iconKey, {
    double size = 24,
    Color? color,
    String? semanticsLabel,
  }) => AppIcon(
    iconKey,
    size: size,
    color: color,
    semanticsLabel: semanticsLabel,
  );
}

/// Widget ligero para renderizar un icono de [AppIcons] con color dinámico.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.iconKey, {
    super.key,
    this.size = 24,
    this.color,
    this.semanticsLabel,
  });

  final String iconKey;
  final double size;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.textPrimary;
    return SvgPicture.asset(
      AppIcons.assetPath(iconKey),
      width: size,
      height: size,
      semanticsLabel: semanticsLabel,
      colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
    );
  }
}
