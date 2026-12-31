import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/font_families.dart';
import '../../../../core/constants/icon_paths.dart';



Future<ui.Image> loadAssetImage(String path) async {
  final data = await rootBundle.load(path);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}

void paintText(
    Canvas canvas,
    String text,
    Offset position, {
      required double size,
      required Color color,
      FontWeight weight = FontWeight.w400,
      bool alignLeft = false,
    }) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: FontFamilies.ptSans,
        fontSize: size,
        color: color,
        fontWeight: weight,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(
    canvas,
    position - Offset(alignLeft ? 0 : painter.width / 2, painter.height / 2),
  );
  painter.dispose();
}

Future<Uint8List> renderTimetable({
  required String country,
  required String city,
  required DateTime month,
  required List<List<String>> rows,
  required ColorScheme colors,
}) async {
  const size = Size(1536, 2048);
  const scale = 2;

  final icon = await loadAssetImage(IconPaths.iconAppIcon);
  final qrIos = await loadAssetImage(IconPaths.iconQRiOS);
  final qrDroid = await loadAssetImage(IconPaths.iconQRDroid);

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale.toDouble());

  // Фон
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, size.height),
        [colors.primary, colors.secondary, colors.tertiary],
        [0, 0.5, 1],
      ),
  );

  // Шапка
  paintText(canvas, AppStrings.monthlyPrayersSchedule, const Offset(768, 80), size: 76, color: colors.inversePrimary, weight: FontWeight.w900);
  paintText(
    canvas,
    '$country, $city \u2022 ${AppStrings.shareMontList[month.month - 1]} \u2022 ${month.year}',
    const Offset(768, 170),
    size: 48,
    color: colors.surface,
    weight: FontWeight.w700,
  );

  // Таблица
  const table = Rect.fromLTWH(48, 230, 1440, 1536);
  const headerHeight = 85.0; // названия молитв
  const bodyPadding = 16.0; // отступ над и под временами
  final rowHeight = (table.height - headerHeight - bodyPadding * 2) / rows.length;
  final columnWidth = table.width / AppStrings.sharePrayerList.length;

  canvas.save();
  canvas.clipRRect(
    RRect.fromRectAndRadius(table, const Radius.circular(32)),
  );
  canvas.drawRect(
    table,
    Paint()..color = colors.surface.withValues(alpha: 0.94),
  );

  for (var row = 0; row <= rows.length; row++) {
    final isHeader = row == 0;
    final height = isHeader ? headerHeight : rowHeight;
    final top = isHeader ? table.top : table.top + headerHeight + bodyPadding + (row - 1) * rowHeight;
    final isFriday = !isHeader && DateTime(month.year, month.month, row).weekday == DateTime.friday;

    if (isHeader || isFriday) {
      canvas.drawRect(
        Rect.fromLTWH(table.left, top, table.width, height),
        Paint()
          ..color =
          isHeader ? colors.secondaryContainer : colors.primaryContainer,
      );
    }

    final cells = isHeader ? AppStrings.sharePrayerList : ['$row', ...rows[row - 1]];
    final color = isHeader ? colors.onSecondaryContainer : isFriday ? colors.onPrimaryContainer : colors.onSurface;

    for (var col = 0; col < cells.length; col++) {
      paintText(
        canvas,
        cells[col],
        Offset(table.left + (col + 0.5) * columnWidth, top + height / 2),
        size: 30,
        color: color,
        weight: isHeader || isFriday ? FontWeight.w700 : FontWeight.w400,
      );
    }
  }
  canvas.restore();

  // Подвал: иконка и название
  const iconRect = Rect.fromLTWH(72, 1806, 180, 180);
  canvas.save();
  canvas.clipRRect(
    RRect.fromRectAndRadius(iconRect, const Radius.circular(40)),
  );
  paintImage(
    canvas: canvas,
    rect: iconRect,
    image: icon,
    filterQuality: FilterQuality.high,
  );
  canvas.restore();

  paintText(canvas, AppStrings.appName,
      Offset(iconRect.right + 32, iconRect.center.dy),
      size: 56, color: colors.tertiaryContainer, weight: FontWeight.w700,
      alignLeft: true);

  // QR с подписями
  for (final (left, image, label) in [
    (1056.0, qrIos, 'iOS'),
    (1284.0, qrDroid, 'Android'),
  ]) {
    final box = Rect.fromLTWH(left, 1794, 180, 180);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(20)),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    paintImage(
      canvas: canvas,
      rect: box.deflate(10),
      image: image,
      filterQuality: FilterQuality.none,
    );
    paintText(canvas, label, Offset(box.center.dx, 2006), size: 34, color: colors.onTertiary, weight: FontWeight.w700);
  }

  final picture = recorder.endRecording();
  final result = await picture.toImage(
    size.width.toInt() * scale,
    size.height.toInt() * scale,
  );
  final png = await result.toByteData(format: ui.ImageByteFormat.png);

  picture.dispose();
  for (final image in [result, icon, qrIos, qrDroid]) {
    image.dispose();
  }

  return png!.buffer.asUint8List();
}