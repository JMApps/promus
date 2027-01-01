import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import '../states/mushaf_highlight_state.dart';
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
  late final MushafPageImageCache _cache;
  ui.Image? _image;
  List<MushafWordBox> _words = const [];
  MushafRenderSpec? _spec;

  @override
  void initState() {
    super.initState();
    _cache = context.read<MushafPageImageCache>()..addListener(_onCache);
  }

  @override
  void didUpdateWidget(MushafPageImageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber ||
        !identical(oldWidget.lines, widget.lines)) {
      _spec = null;
      _image?.dispose();
      _image = null;
      _words = const [];
    }
  }

  @override
  void dispose() {
    _cache.removeListener(_onCache);
    _image?.dispose();
    super.dispose();
  }

  void _onCache() {
    final spec = _spec;
    if (spec == null) return;
    final page = _cache.peek(widget.pageNumber, spec);
    if (page == null || identical(page.words, _words)) return;
    setState(() => _apply(page));
  }

  void _apply(MushafPageImage page) {
    _image?.dispose();
    _image = page.image.clone(); // кеш может освободить оригинал
    _words = page.words;
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final highlights = context.watch<MushafHighlightState>().highlights;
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
          _cache.setSpec(spec);
          final cached = _cache.peek(widget.pageNumber, spec);
          if (cached != null) _apply(cached);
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
              highlights: highlights,
              palette: MushafHighlightState.paletteOf(appColors.brightness),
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
    required this.highlights,
    required this.selectedKey,
    required this.color,
    required this.palette,
  });

  final List<MushafWordBox> words;
  final Map<String, int> highlights;
  final String? selectedKey;
  final Color color;
  final List<Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (selectedKey == null && highlights.isEmpty) return;

    // Объединяем слова каждого аята по строкам
    final lines = <(String, double), Rect>{};
    for (final (:word, :rect) in words) {
      final key = MushafSelectionState.keyOf(word);
      if (key != selectedKey && !highlights.containsKey(key)) continue;
      lines.update((key, rect.top), (line) => line.expandToInclude(rect), ifAbsent: () => rect);
    }

    const dx = 2.0;
    const top = 3.0;

    for (final MapEntry(key: (key, _), value: line) in lines.entries) {
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTRB(line.left + dx, line.top - top, line.right + dx, line.bottom),
        const .circular(AppSpacing.small),
      );

      final index = highlights[key];
      if (index != null) {
        canvas.drawRRect(rrect, Paint()..color = palette[index]);
      }
      if (key == selectedKey) {
        canvas.drawRRect(rrect, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(MushafSelectionPainter oldDelegate) =>
      !identical(oldDelegate.words, words) ||
      !identical(oldDelegate.highlights, highlights) ||
      !identical(oldDelegate.palette, palette) ||
      oldDelegate.selectedKey != selectedKey ||
      oldDelegate.color != color;
}
