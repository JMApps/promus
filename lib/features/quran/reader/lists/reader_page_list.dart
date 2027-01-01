import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../states/mushaf_page_load_state.dart';
import '../../states/mushaf_page_number_state.dart';
import '../../states/mushaf_page_state.dart';
import '../../surah/states/surah_bookmark_state.dart';
import '../items/read_item.dart';
import '../states/mushaf_selection_state.dart';
import '../states/mushaf_settings_state.dart';
import '../widgets/mushaf_page_renderer.dart';
import '../widgets/mushaf_page_scroll_physics.dart';

class ReaderPageList extends StatefulWidget {
  const ReaderPageList({
    super.key,
    required this.pageNumber,
    required this.pageController,
    this.initialVerseKey,
  });

  final int pageNumber;
  final PageController pageController;
  final String? initialVerseKey;

  @override
  State<ReaderPageList> createState() => _ReaderPageListState();
}

class _ReaderPageListState extends State<ReaderPageList> {
  late final MushafPageNumberState _pageNumberState;
  late final MushafPageState _mushafPageState;
  late final SurahBookmarkState _bookmarkState;
  late final MushafPageImageCache _imageCache;

  late int _currentPage;
  String? _jumpVerseKey;
  PageController? _spreadController;
  bool _isSpread = false;

  @override
  void initState() {
    super.initState();
    _jumpVerseKey = widget.initialVerseKey;

    _pageNumberState = context.read<MushafPageNumberState>();
    _mushafPageState = context.read<MushafPageState>();
    _bookmarkState = context.read<SurahBookmarkState>();
    _imageCache = context.read<MushafPageImageCache>();

    _currentPage = widget.pageNumber;
    _pageNumberState.setPageNumber(_currentPage);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_bookmarkState.addLastOpenedPage(_currentPage));
      unawaited(_loadAndWarmUp(_currentPage));
    });
  }

  @override
  void dispose() {
    _spreadController?.dispose();
    super.dispose();
  }

  Future<void> _loadAndWarmUp(int page) async {
    await _mushafPageState.loadWindow(page);
    if (_isSpread) {
      for (final p in [page + 1, page + 2, page + 3, page - 1, page - 2]) {
        if (p >= 1 &&
            p <= AppConstantValues.totalMushafPageCount &&
            !_mushafPageState.isPageLoaded(p)) {
          await _mushafPageState.loadPage(p);
        }
      }
    }
    if (!mounted || page != _currentPage) return;
    // В списке аятов картинки не нужны: без размера warmUp ничего не рисует
    if (context.read<MushafSettingsState>().mushafMode) _imageCache.clear();
    await _imageCache.warmUp(page, (p) => _mushafPageState.getPageState(p).lines);
  }

  Future<void> _retry(int page) async {
    await _mushafPageState.loadPage(page);
    if (mounted) await _loadAndWarmUp(_currentPage);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final mushafMode = context.select<MushafSettingsState, bool>((s) => s.mushafMode);
    final spread = !mushafMode && size.shortestSide >= 600 && size.width > size.height;

    if (spread != _isSpread) {
      _isSpread = spread;
      final old = _spreadController;
      if (spread) {
        _currentPage = ((_currentPage - 1) ~/ 2) * 2 + 1;
        _spreadController = PageController(
          initialPage: (_currentPage - 1) ~/ 2,
          keepPage: false,
        );
      } else {
        _spreadController = null;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        old?.dispose();
        if (!mounted) return;
        if (!_isSpread && widget.pageController.hasClients) {
          widget.pageController.jumpToPage(_currentPage - 1);
        }
        _pageNumberState.setPageNumber(_currentPage);
        unawaited(_loadAndWarmUp(_currentPage));
      });
    }

    return NotificationListener<ScrollEndNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) {
          unawaited(_bookmarkState.addLastOpenedPage(_currentPage));
          unawaited(_loadAndWarmUp(_currentPage));
        }
        return false;
      },
      child: PageView.builder(
        key: ValueKey(spread),
        controller: spread ? _spreadController : widget.pageController,
        physics: const MushafPageScrollPhysics(parent: ClampingScrollPhysics()),
        allowImplicitScrolling: true,
        reverse: true,
        padEnds: false,
        clipBehavior: .hardEdge,
        itemCount: spread
            ? (AppConstantValues.totalMushafPageCount + 1) ~/ 2
            : AppConstantValues.totalMushafPageCount,
        onPageChanged: (index) {
          context.read<MushafSelectionState>().clear();
          _jumpVerseKey = null;

          final page = spread ? index * 2 + 1 : index + 1;
          if (_currentPage == page) return;
          _currentPage = page;
          _imageCache.trim(page);
          _pageNumberState.setPageNumber(page);
          unawaited(_loadAndWarmUp(page));
          unawaited(_bookmarkState.addLastOpenedPage(page));
        },
        itemBuilder: (context, index) {
          final pages = spread ? [index * 2 + 1, index * 2 + 2] : [index + 1];
          return Row(
            textDirection: .rtl,
            children: [
              for (final page in pages)
                Expanded(
                  child: MushafPageContent(
                    page: page,
                    scrollToVerseKey: page == widget.pageNumber ? _jumpVerseKey : null,
                    onRetry: () => unawaited(_retry(page)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class MushafPageContent extends StatelessWidget {
  const MushafPageContent({
    super.key,
    required this.page,
    required this.onRetry,
    this.scrollToVerseKey,
  });

  final int page;
  final VoidCallback onRetry;
  final String? scrollToVerseKey;

  @override
  Widget build(BuildContext context) {
    return Selector<MushafPageState, MushafPageLoadState>(
      selector: (_, state) => state.getPageState(page),
      builder: (context, pageState, _) {
        if (pageState.error != null) {
          return Center(
            child: Padding(
              padding: AppPaddings.medium,
              child: Column(
                mainAxisSize: .min,
                children: [
                  const Text(
                    AppStrings.errorLoadData,
                    style: AppTextStyles.medium,
                    textAlign: .center,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  FilledButton.tonal(
                    onPressed: onRetry,
                    child: const Text(AppStrings.retry),
                  ),
                ],
              ),
            ),
          );
        }
        if (!pageState.loaded) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        return ReadItem(
          lines: pageState.lines!,
          rows: pageState.data!,
          scrollToVerseKey: scrollToVerseKey,
          pageNumber: page,
        );
      },
    );
  }
}