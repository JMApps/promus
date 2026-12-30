import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import '../states/mushaf_selection_state.dart';
import 'mushaf_page_renderer.dart';

class MushafPageImageView extends StatefulWidget {
  const MushafPageImageView({
    super.key,
    required this.pageNumber,
    required this.lines,
    required this.selectedKey,
  });

  final int pageNumber;
  final List<List<MushafPageEntity>> lines;
  final String? selectedKey;

  @override
  State<MushafPageImageView> createState() => _MushafPageImageViewState();
}

class _MushafPageImageViewState extends State<MushafPageImageView> {
  ui.Image? _image;
  List<MushafWordBox> _words = const [];
  MushafRenderSpec? _spec;

  @override
  void didUpdateWidget(MushafPageImageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber || !identical(oldWidget.lines, widget.lines)) {
      _spec = null;
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _render(MushafRenderSpec spec) async {
    final cache = context.read<MushafPageImageCache>();
    await cache.loadFrame();
    if (!mounted) return;

    // Видимая страница: не ждём простоя, рисуем даже во время анимации.
    await SchedulerBinding.instance.scheduleTask<void>(() {
      if (!mounted || spec != _spec) return;
      final page = cache.obtain(widget.pageNumber, widget.lines, spec);
      if (page == null) return;
      setState(() {
        _image?.dispose();
        _image = page.image.clone(); // кеш может освободить оригинал
        _words = page.words;
      });
    }, Priority.animation);
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final MushafRenderSpec spec = (
          size: constraints.biggest,
          pixelRatio: pixelRatio,
          text: appColors.onSurface,
          accent: appColors.primary,
        );
        if (spec != _spec) {
          _spec = spec;
          unawaited(_render(spec));
        }

        void select(Offset position) {
          for (final (:word, :rect) in _words) {
            if (!rect.contains(position)) continue;
            final box = context.findRenderObject()! as RenderBox;
            context.read<MushafSelectionState>().toggle(
              word,
              Rect.fromPoints(
                box.localToGlobal(rect.topLeft),
                box.localToGlobal(rect.bottomRight),
              ),
            );
            return;
          }
        }

        return GestureDetector(
          behavior: .opaque,
          onLongPressStart: (details) => select(details.localPosition),
          onTapUp: widget.selectedKey == null ? null : (details) => select(details.localPosition),
          child: CustomPaint(
            size: constraints.biggest,
            painter: MushafSelectionPainter(
              words: _words,
              selectedKey: widget.selectedKey,
              color: appColors.primary.withValues(alpha: 0.15),
            ),
            child: RawImage(image: _image, scale: pixelRatio, fit: BoxFit.fill),
          ),
        );
      },
    );
  }
}

class MushafSelectionPainter extends CustomPainter {
  const MushafSelectionPainter({
    required this.words,
    required this.selectedKey,
    required this.color,
  });

  final List<MushafWordBox> words;
  final String? selectedKey;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (selectedKey == null) return;

    // Объединяем слова выделенного аята по строкам
    final lines = <double, Rect>{};
    for (final (:word, :rect) in words) {
      if (MushafSelectionState.keyOf(word) != selectedKey) continue;
      lines.update(rect.top, (line) => line.expandToInclude(rect), ifAbsent: () => rect);
    }

    const dx = 2.0;
    const top = 3.0;
    const bottom = 0;

    final paint = Paint()..color = color;
    for (final line in lines.values) {
      final rect = Rect.fromLTRB(
        line.left + dx,
        line.top - top,
        line.right + dx,
        line.bottom + bottom,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const .circular(AppSpacing.small)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(MushafSelectionPainter oldDelegate) => !identical(oldDelegate.words, words) || oldDelegate.selectedKey != selectedKey || oldDelegate.color != color;
}
