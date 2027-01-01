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

  Future<void> _loadAndWarmUp(int page) async {
    await _mushafPageState.loadWindow(page);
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
    return NotificationListener<ScrollEndNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) {
          unawaited(_bookmarkState.addLastOpenedPage(_currentPage));
          unawaited(_loadAndWarmUp(_currentPage));
        }
        return false;
      },
      child: PageView.builder(
        controller: widget.pageController,
        physics: const MushafPageScrollPhysics(parent: ClampingScrollPhysics()),
        allowImplicitScrolling: true,
        reverse: true,
        padEnds: false,
        clipBehavior: .hardEdge,
        itemCount: AppConstantValues.totalMushafPageCount,
        onPageChanged: (index) {
          context.read<MushafSelectionState>().clear();
          _jumpVerseKey = null;

          final page = index + 1;
          if (_currentPage == page) return;
          _currentPage = page;
          _imageCache.trim(page);

          _pageNumberState.setPageNumber(page);
          final neighboursReady = [page - 1, page + 1]
              .where((p) => p >= 1 && p <= AppConstantValues.totalMushafPageCount)
              .every(_mushafPageState.isPageLoaded);
          if (!neighboursReady) unawaited(_mushafPageState.loadWindow(page));
          unawaited(_bookmarkState.addLastOpenedPage(page));
        },
        itemBuilder: (context, index) {
          final page = index + 1;
          return Selector<MushafPageState, MushafPageLoadState>(
            selector: (_, mushafPageState) => mushafPageState.getPageState(page),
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
                          onPressed: () => unawaited(_retry(page)),
                          child: const Text(AppStrings.retry),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (!pageState.loaded) {
                return const Center(
                  child: CircularProgressIndicator.adaptive(),
                );
              }
              return ReadItem(
                lines: pageState.lines!,
                rows: pageState.data!,
                scrollToVerseKey: page == widget.pageNumber ? _jumpVerseKey : null,
                pageNumber: page,
              );
            },
          );
        },
      ),
    );
  }
}
