import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Logotipo oficial de Mínima (cuadrícula 2×2 modular + check `#5DD62C`).
class MinimaLogo extends StatelessWidget {
  const MinimaLogo({
    super.key,
    this.size = 32,
    this.showWordmark = false,
  });

  static const String assetPath = 'assets/icons/minima_logo.svg';

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final mark = SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      semanticsLabel: 'Logo de Mínima',
    );

    if (!showWordmark) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 10),
        Text(
          'MÍNIMA',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: size * 0.56,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}
