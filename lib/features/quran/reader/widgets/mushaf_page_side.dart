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
        underColor: theme.colorScheme.surfaceContainerHighest,
        flapColor: theme.colorScheme.surfaceContainerLow,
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
  });

  final bool isRightPage;
  final bool isDark;
  final Color underColor;
  final Color flapColor;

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
  }

  @override
  bool shouldRepaint(PageCornerPainter oldDelegate) => oldDelegate.isRightPage != isRightPage || oldDelegate.isDark != isDark || oldDelegate.underColor != underColor || oldDelegate.flapColor != flapColor;
}