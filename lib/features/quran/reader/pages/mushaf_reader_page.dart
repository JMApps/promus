import 'dart:async';

import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/database/tafseer_database_helper.dart';
import '../../ayahs/states/ayah_flash_state.dart';
import '../../tafseer/data/repositories/tafseer_repository_impl.dart';
import '../../tafseer/presentation/state/tafseer_state.dart';
import '../lists/reader_page_list.dart';
import '../states/mushaf_selection_state.dart';
import '../states/mushaf_settings_state.dart';
import '../states/reader_app_bar_state.dart';
import '../widgets/ayah_popup.dart';
import '../widgets/mushaf_page_renderer.dart';
import '../widgets/reader_app_bar.dart';
import '../widgets/reader_bottom_bar.dart';

class MushafReaderPage extends StatefulWidget {
  const MushafReaderPage({
    super.key,
    required this.initialPage,
    this.initialVerseKey,
  });

  final int initialPage;
  final String? initialVerseKey;

  @override
  State<MushafReaderPage> createState() => _MushafReaderPageState();
}

class _MushafReaderPageState extends State<MushafReaderPage> {
  late final ReaderAppBarState _appBarState;
  late final PageController _pageController;
  final mushafSettingsBox = Hive.box(AppConstantKeys.keyMushafSettingsBox);

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialPage - 1);
    _appBarState = context.read<ReaderAppBarState>();
  }

  @override
  void dispose() {
    unawaited(_appBarState.restoreSystemUI());
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(
          create: (_) => MushafPageImageCache(),
          dispose: (_, cache) => cache.dispose(),
        ),
        ChangeNotifierProvider(
          create: (_) => AyahFlashState(),
        ),
        ChangeNotifierProvider(
          create: (_) => MushafSettingsState(mushafSettingsBox),
        ),
        ChangeNotifierProvider(
          create: (_) => TafseerState(
            TafseerRepositoryImpl(TafseerDatabaseHelper.instance),
          ),
        ),
        ChangeNotifierProvider(create: (_) => MushafSelectionState()),
      ],
      child: Stack(
        children: [
          Scaffold(
            extendBody: true,
            extendBodyBehindAppBar: true,
            appBar: PreferredSize(
              preferredSize: const .fromHeight(kToolbarHeight),
              child: ReaderAppBar(pageController: _pageController),
            ),
            body: Builder(
              builder: (context) => GestureDetector(
                behavior: .translucent,
                onTap: () async {
                  final selection = context.read<MushafSelectionState>();
                  if (selection.selected != null) {
                    selection.clear();
                  } else {
                    await context.read<ReaderAppBarState>().toggleShowAppBar();
                  }
                },
                child: ReaderPageList(
                  pageController: _pageController,
                  pageNumber: widget.initialPage,
                  initialVerseKey: widget.initialVerseKey,
                ),
              ),
            ),
            bottomNavigationBar: ReaderBottomBar(
              pageController: _pageController,
            ),
          ),
          const AyahPopup(),
        ],
      ),
    );
  }
}
