import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/font_families.dart';
import '../../../../core/constants/icon_paths.dart';
import '../../../../core/enums/line_type.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import 'Qcf_font_loader.dart';

/// Всё, от чего зависит картинка. Изменилось хоть что-то — рисуем заново.
typedef MushafRenderSpec = ({Size size, double pixelRatio, Color text, Color accent});

/// Положение слова на странице в логических пикселях (для выделения).
typedef MushafWordBox = ({MushafPageEntity word, Rect rect});

class MushafPageImage {
  const MushafPageImage(this.image, this.words);

  final ui.Image image;
  final List<MushafWordBox> words;
}

/// Держит в памяти только предыдущую, текущую и следующую страницы.
class MushafPageImageCache extends ChangeNotifier {
  static const _radius = 1;

  final _pages = <int, MushafPageImage>{};

  List<List<MushafPageEntity>>? Function(int)? _linesOf;
  MushafRenderSpec? _spec;
  ui.Image? _frame;
  Future<void>? _frameLoading;
  int _center = 1;
  int _warmUpId = 0;
  bool _disposed = false;

  /// Только готовая картинка, без отрисовки.
  MushafPageImage? peek(int page, MushafRenderSpec spec) =>
      _spec == spec ? _pages[page] : null;

  /// Сообщает кешу размер и цвета.
  void setSpec(MushafRenderSpec spec) {
    if (_spec == spec) return;
    clear();
    _spec = spec;
    final linesOf = _linesOf;
    if (linesOf != null) {
      scheduleMicrotask(() {
        if (!_disposed) unawaited(warmUp(_center, linesOf));
      });
    }
  }

  /// Уничтожает всё, что вне окна из трёх страниц.
  void trim(int page) {
    if (page != _center) _warmUpId++; // отменяем старую отрисовку
    _center = page;
    _pages.removeWhere((p, value) {
      if ((p - page).abs() <= _radius) return false;
      value.image.dispose();
      return true;
    });
  }

  /// Рисует текущую страницу и соседей по одной строке за задачу.
  Future<void> warmUp(
    int page,
    List<List<MushafPageEntity>>? Function(int) linesOf,
  ) async {
    trim(page);
    final id = ++_warmUpId;
    _linesOf = linesOf;

    await (_frameLoading ??= _decodeFrame());

    for (final p in [page, page + 1, page - 1]) {
      final spec = _spec;
      final frame = _frame;
      if (_disposed || id != _warmUpId || spec == null || frame == null) return;
      if (p < 1 || p > AppConstantValues.totalMushafPageCount) continue;
      if (_pages.containsKey(p)) continue;
      final lines = linesOf(p);
      if (lines == null) continue;

      final steps = _render(p, lines, spec, frame).iterator;
      MushafPageImage? result;

      while (result == null) {
        var cancelled = false;
        await SchedulerBinding.instance.scheduleTask<void>(() {
          cancelled = _disposed || id != _warmUpId || spec != _spec;
          if (!cancelled && steps.moveNext()) result = steps.current;
        }, p == page ? Priority.animation : Priority.idle);
        if (cancelled) return;
      }

      final ready = result!;
      if (_disposed || id != _warmUpId || spec != _spec) {
        ready.image.dispose();
        return;
      }
      _pages[p] = ready;
      notifyListeners();
    }
  }

  void clear() {
    for (final page in _pages.values) {
      page.image.dispose();
    }
    _pages.clear();
    _spec = null;
  }

  @override
  void dispose() {
    _disposed = true;
    clear();
    _frame?.dispose();
    _frame = null;
    super.dispose();
  }

  Future<void> _decodeFrame() async {
    final data = await rootBundle.load(IconPaths.iconMainFrame);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    codec.dispose();
    if (_disposed) {
      frame.image.dispose();
    } else {
      _frame = frame.image;
    }
  }

  /// Отдаёт null после каждой строки, в конце — готовую страницу.
  Iterable<MushafPageImage?> _render(
    int page,
    List<List<MushafPageEntity>> lines,
    MushafRenderSpec spec,
    ui.Image frame,
  ) sync* {
    const linesPerPage = 15;
    const fontRatio = 0.065;
    const maxLineRatio = 0.1325;
    const minLineRatio = 0.11;

    final size = spec.size;
    final scale = page <= 2 ? 0.85 : 1.0;
    final width = math.min(size.width / 1.05, size.height / (linesPerPage * minLineRatio));
    final lineHeight = math.min(width * maxLineRatio, size.height / linesPerPage) * scale;
    final fontSize = width * fontRatio * scale;
    final family = QcfFontLoader.family(page);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(spec.pixelRatio);
    final words = <MushafWordBox>[];

    final left = (size.width - width) / 2;
    final headerGap = page == 1 ? lineHeight * 0.1 : 0.0;
    var top = (size.height - lines.length * lineHeight - headerGap) / 2;

    TextPainter painterFor(String text, String fontFamily, double textSize, Color color, double height) {
      return TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(fontFamily: fontFamily, fontSize: textSize, color: color, height: height),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
    }

    for (final line in lines) {
      final box = Rect.fromLTWH(left, top, width, lineHeight);
      top += lineHeight;
      final first = line.first;
      if (first.lineType == LineType.surahName) top += headerGap;
      switch (first.lineType) {
        case LineType.surahName:
          canvas.drawImageRect(
            frame,
            Rect.fromLTWH(0, 0, frame.width.toDouble(), frame.height.toDouble()),
            box,
            Paint()
              ..filterQuality = FilterQuality.medium
              ..colorFilter = ColorFilter.mode(spec.accent, BlendMode.srcIn),
          );
          final number = first.surahNumber!;
          final painter = painterFor(
            String.fromCharCode(number == 102 ? 0xE102 : 0xE000 + number),
            FontFamilies.surahNameV2,
            fontSize * 1.75,
            spec.accent,
            1,
          );
          final fit = math.min(width * 0.45 / painter.width, lineHeight * 0.75 / painter.height);
          canvas
            ..save()
            ..translate(box.center.dx, box.center.dy)
            ..scale(fit);
          painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
          canvas.restore();
          painter.dispose();

        case LineType.basmallah:
          final painter = painterFor('ﲚﲛﲞﲤ', FontFamilies.Qcf_BSML, fontSize, spec.text, 1);
          painter.paint(canvas, box.center - Offset(painter.width / 2, painter.height / 2));
          painter.dispose();

        case LineType.ayah:
          final padding = fontSize * 0.06;
          final painters = [
            for (final word in line)
              painterFor(
                word.glyph ?? '',
                family,
                fontSize,
                AppConstantValues.ayahNumberRegular.hasMatch(word.word ?? '') ? spec.accent : spec.text,
                1.5,
              ),
          ];
          final content = painters.fold<double>(0, (sum, p) => sum + p.width + padding * 2);
          final rowWidth = math.max(width, content);
          final rowHeight = painters.fold<double>(0, (max, p) => math.max(max, p.height));
          final fit = math.min(1.0, math.min(width / rowWidth, lineHeight / rowHeight));

          final free = rowWidth - content;
          final gap = first.isCentered || line.length < 2 ? 0.0 : free / (line.length - 1);

          final origin = box.center - Offset(rowWidth * fit / 2, rowHeight * fit / 2);
          canvas
            ..save()
            ..translate(origin.dx, origin.dy)
            ..scale(fit);

          // Справа налево.
          var right = first.isCentered ? rowWidth - free / 2 : rowWidth;
          for (var i = 0; i < line.length; i++) {
            final painter = painters[i];
            final wordWidth = painter.width + padding * 2;
            final wordLeft = right - wordWidth;
            painter.paint(canvas, Offset(wordLeft + padding, 0));
            words.add((
              word: line[i],
              rect: Rect.fromLTWH(
                origin.dx + wordLeft * fit,
                origin.dy,
                wordWidth * fit,
                painter.height * fit,
              ),
            ));
            right = wordLeft - gap;
            painter.dispose();
          }
          canvas.restore();
      }
      yield null;
    }

    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (size.width * spec.pixelRatio).ceil(),
      (size.height * spec.pixelRatio).ceil(),
    );
    picture.dispose();

    yield MushafPageImage(image, words);
  }
}
