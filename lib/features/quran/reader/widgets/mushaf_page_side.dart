import 'package:material_ui/material_ui.dart';

class MushafPageSide extends StatelessWidget {
  const MushafPageSide({
    super.key,
    required this.pageNumber,
    required this.child,
  });

  final int pageNumber;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomPaint(
      foregroundPainter: PageCornerPainter(
        isRightPage: pageNumber.isOdd,
        isDark: theme.brightness == Brightness.dark,
        underColor: theme.colorScheme.primaryContainer,
        flapColor: theme.colorScheme.surfaceContainerLow,
        lineColor: theme.colorScheme.onSurface
      ),
      child: child,
    );
  }
}

class PageCornerPainter extends CustomPainter {
  const PageCornerPainter({
    required this.isRightPage,
    required this.isDark,
    required this.underColor,
    required this.flapColor,
    required this.lineColor,
  });

  final bool isRightPage;
  final bool isDark;
  final Color underColor;
  final Color flapColor;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    const fold = 40.0;
    final w = size.width;
    final h = size.height;

    // Для левой страницы зеркалим рисунок
    if (!isRightPage) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }

    // То, что видно под подвёрнутым уголком
    final under = Path()
      ..moveTo(w - fold, h)
      ..lineTo(w, h)
      ..lineTo(w, h - fold)
      ..close();
    canvas.drawPath(under, Paint()..color = underColor);

    // Сам отогнутый уголок
    final flap = Path()
      ..moveTo(w - fold, h)
      ..quadraticBezierTo(w - fold * 0.85, h - fold * 0.5, w - fold, h - fold)
      ..quadraticBezierTo(w - fold * 0.5, h - fold * 0.85, w, h - fold)
      ..close();
    canvas.drawShadow(flap, const Color(0xFF000000), isDark ? 6 : 3, false);
    canvas.drawPath(flap, Paint()..color = flapColor);

    // Центральная тень переплёта
    final bindingShadow = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.black.withValues(alpha: isDark ? 0.40 : 0.22),
          Colors.black.withValues(alpha: isDark ? 0.22 : 0.13),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, 20, h));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, 20, h),
      bindingShadow,
    );

    // Одна тонкая линия переплёта
    final bindingLine = Paint()
      ..color = lineColor.withValues(
        alpha: isDark ? 0.085 : 0.175,
      )
      ..strokeWidth = 0.3
      ..isAntiAlias = true;

    canvas.drawLine(
      const Offset(0, 0),
      Offset(0, h),
      bindingLine,
    );

    final bindingHighlight = Paint()
      ..color = Colors.white.withValues(
        alpha: 0.0,
      )
      ..strokeWidth = 1;

    canvas.drawLine(
      const Offset(2.0, 0),
      Offset(2.0, h),
      bindingHighlight,
    );

    // Внешняя линия страницы над изгибом
    final pageEdgePaint = Paint()
      ..color = underColor.withValues(alpha: isDark ? 0.65 : 1.0)
      ..strokeWidth = 0.5
      ..strokeCap = .butt;

    canvas.drawLine(
      Offset(w, 0),
      Offset(w, h - fold),
      pageEdgePaint,
    );
  }



  @override
  bool shouldRepaint(PageCornerPainter oldDelegate) => oldDelegate.isRightPage != isRightPage || oldDelegate.isDark != isDark || oldDelegate.underColor != underColor || oldDelegate.flapColor != flapColor;
}