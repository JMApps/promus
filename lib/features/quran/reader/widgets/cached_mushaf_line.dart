import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../states/line_image_cache.dart';

class CachedMushafLine extends StatefulWidget {
  const CachedMushafLine({
    super.key,
    required this.cacheKey,
    required this.page,
    required this.capture,
    required this.child,
    required this.live,
  });

  final String cacheKey;
  final int page;
  final bool capture;
  final Widget child;
  final bool live;

  @override
  State<CachedMushafLine> createState() => _CachedMushafLineState();
}

class _CachedMushafLineState extends State<CachedMushafLine> {
  final _boundaryKey = GlobalKey();

  void captureAfterFrame([int attempt = 0]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final boundary = _boundaryKey.currentContext?.findRenderObject();
      if (boundary is! RenderRepaintBoundary) return;

      var needsPaint = false;
      assert(() {
        needsPaint = boundary.debugNeedsPaint; // доступно только в debug
        return true;
      }());

      if (!needsPaint) {
        try {
          LineImageCache.instance.put(
            widget.cacheKey,
            widget.page,
            boundary.toImageSync(pixelRatio: MediaQuery.devicePixelRatioOf(context)),
          );
          return;
        } catch (_) {
          // ещё не отрисовано, попробуем на следующем кадре
        }
      }

      if (attempt < 3) {
        captureAfterFrame(attempt + 1);
        WidgetsBinding.instance.scheduleFrame();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    if (widget.live) return widget.child;
    return ListenableBuilder(
      listenable: LineImageCache.instance,
      builder: (context, _) {
        final image = LineImageCache.instance.get(widget.cacheKey);
        if (image != null) {
          return Stack(
            fit: .expand,
            children: [
              Opacity(opacity: 0, child: widget.child), // только для касаний
              IgnorePointer(
                child: RawImage(image: image, scale: dpr, fit: .fill),
              ),
            ],
          );
        }

        if (widget.capture) captureAfterFrame();
        return RepaintBoundary(key: _boundaryKey, child: widget.child);
      },
    );
  }
}
