import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/icon_paths.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../states/mushaf_page_load_state.dart';
import '../../states/mushaf_page_number_state.dart';
import '../../states/mushaf_page_state.dart';
import '../../surah/states/surah_bookmark_state.dart';
import '../items/mushaf_page_item.dart';
import '../items/read_item.dart';
import '../states/line_image_cache.dart';
import '../states/mushaf_selection_state.dart';
import '../states/mushaf_settings_state.dart';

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

  late int _currentPage;
  String? _jumpVerseKey;
  final _warmPage = ValueNotifier<int?>(null);

  Future<void> _warmUp(int page) async {
    await _mushafPageState.loadWindow(page);
    if (!mounted || page != _currentPage) return;
    LineImageCache.instance.retain({page - 1, page, page + 1});

    for (final next in [page + 1, page - 1]) {
      if (!mounted || page != _currentPage) return;
      if (context.read<MushafSettingsState>().mushafMode) return; // это режим аятов
      if (!_mushafPageState.isPageLoaded(next)) continue;
      _warmPage.value = next;
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
    }
    if (!mounted) return;
    _warmPage.value = null;
    await _mushafPageState.prefetchFonts(page);
  }

  @override
  void initState() {
    super.initState();
    _jumpVerseKey = widget.initialVerseKey;

    _pageNumberState = context.read<MushafPageNumberState>();
    _mushafPageState = context.read<MushafPageState>();
    _bookmarkState = context.read<SurahBookmarkState>();

    _currentPage = widget.pageNumber;
    _pageNumberState.setPageNumber(_currentPage);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_bookmarkState.addLastOpenedPage(_currentPage));
      unawaited(_warmUp(_currentPage));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(
      precacheImage(const AssetImage(IconPaths.iconMainFrame), context),
    );
  }
  @override
  void dispose() {
    _warmPage.dispose();
    LineImageCache.instance.retain({});
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: .expand,
      children: [
        ValueListenableBuilder<int?>(
          valueListenable: _warmPage,
          builder: (_, page, _) {
            final rows = page == null ? null : _mushafPageState.getPageData(page);
            if (rows == null) return const SizedBox.shrink();
            return IgnorePointer(
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: 1 / 255,
                  child: MushafPageItem(
                    key: ValueKey(page),
                    rows: rows,
                    pageNumber: page!,
                    captureLines: true,
                  ),
                ),
              ),
            );
          },
        ),
        NotificationListener<ScrollEndNotification>(
          onNotification: (notification) {
            if (notification.depth == 0) unawaited(_warmUp(_currentPage));
            return false;
          },
          child: PageView.builder(
            controller: widget.pageController,
            reverse: true,
            allowImplicitScrolling: true,
            itemCount: AppConstantValues.totalMushafPageCount,
            onPageChanged: (index) {
              context.read<MushafSelectionState>().clear();
              _jumpVerseKey = null;

              final page = index + 1;
              if (_currentPage == page) return;
              _currentPage = page;

              _pageNumberState.setPageNumber(page);
              unawaited(_mushafPageState.loadWindow(page));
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
                              onPressed: () => unawaited(_mushafPageState.loadPage(page)),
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
                    rows: pageState.data!,
                    scrollToVerseKey: page == widget.pageNumber ? _jumpVerseKey : null,
                    pageNumber: page,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}