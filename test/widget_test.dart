import 'package:drift/native.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:minima_app/data/database/app_database.dart';
import 'package:minima_app/main.dart';
import 'package:minima_app/theme/app_theme.dart';
import 'package:minima_app/widgets/app_icons.dart';
import 'package:minima_app/widgets/importance_badge.dart';
import 'package:minima_app/widgets/minima_logo.dart';
import 'package:minima_app/widgets/streak_indicator.dart';

void main() {
  group('AppTheme', () {
    test('uses the exact 5-color strict dark palette', () {
      final theme = AppTheme.dark;

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF0F0F0F));
      expect(theme.colorScheme.surface, const Color(0xFF202020));
      expect(theme.colorScheme.primary, const Color(0xFF5DD62C));
      expect(theme.colorScheme.onPrimary, const Color(0xFF0F0F0F));
      expect(theme.colorScheme.secondary, const Color(0xFF337418));
      expect(theme.colorScheme.onSurface, const Color(0xFFF8F8F8));
    });
  });

  group('ImportanceBadge', () {
    testWidgets('renders Clave (10), Importante (8) and Leve (3) with exact colors', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const Scaffold(
            body: Row(
              children: [
                ImportanceBadge(importance: 10),
                ImportanceBadge(importance: 8),
                ImportanceBadge(importance: 3),
              ],
            ),
          ),
        ),
      );

      expect(find.text('10'), findsOneWidget);
      expect(find.text('CLAVE'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('IMP'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('LEVE'), findsOneWidget);

      BoxDecoration decorationOf(int importance) {
        final badge = find.byWidgetPredicate(
          (w) => w is ImportanceBadge && w.importance == importance,
        );
        final container = tester.widget<Container>(
          find.descendant(of: badge, matching: find.byType(Container)),
        );
        return container.decoration! as BoxDecoration;
      }

      expect(decorationOf(10).color, AppColors.accent);
      expect(decorationOf(8).color, AppColors.secondary);
      expect(decorationOf(3).color, AppColors.background);
      expect(decorationOf(3).border, isNotNull);

      final text10 = tester.widget<Text>(find.text('10'));
      expect(text10.style?.color, AppColors.background);
      final text8 = tester.widget<Text>(find.text('8'));
      expect(text8.style?.color, AppColors.textPrimary);
      final text3 = tester.widget<Text>(find.text('3'));
      expect(text3.style?.color, AppColors.textMuted);
    });
  });

  group('AppIcons, MinimaLogo y pantalla base', () {
    test('registers 14 SVG icons and falls back safely for unknown keys', () {
      expect(AppIcons.allKeys, hasLength(14));
      for (final key in AppIcons.allKeys) {
        expect(AppIcons.contains(key), isTrue);
        expect(AppIcons.assetPath(key), 'assets/icons/$key.svg');
      }
      expect(AppIcons.contains('unknown_icon'), isFalse);
      expect(AppIcons.assetPath('unknown_icon'), 'assets/icons/task.svg');
    });

    testWidgets('renders MinimaApp with logo, streak, badges and all 14 SVG icons', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(MinimaApp(database: db));
      await tester.pumpAndSettle();

      expect(find.byType(MinimaLogo), findsOneWidget);
      expect(find.text('MÍNIMA'), findsOneWidget);
      expect(find.byType(StreakIndicator), findsOneWidget);
      expect(find.text('14 días · 93 %'), findsOneWidget);
      expect(find.text('SQLite v1 · umbral 80 %'), findsOneWidget);
      expect(find.byType(ImportanceBadge), findsNWidgets(3));
      // 14 iconos en cuadrícula + 1 icono de racha dentro de StreakIndicator.
      expect(find.byType(AppIcon), findsNWidgets(15));
      // 15 AppIcon + 1 MinimaLogo.
      expect(find.byType(SvgPicture), findsNWidgets(16));
      expect(tester.takeException(), isNull);
    });
  });
}
