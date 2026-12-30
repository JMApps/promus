import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/icon_paths.dart';
import '../../../core/services/notification_scheduler.dart';
import '../../../core/theme/app_paddings.dart';
import '../../../core/theme/app_shapes.dart';
import '../../counter/pages/counter_main_page.dart';
import '../../fortress/presentation/pages/fortress_page.dart';
import '../../prayer/presentation/pages/main_prayer_page.dart';
import '../../quran/surah/pages/surah_name_page.dart';
import '../state/main_state.dart';
import '../widgets/main_navigation_icon.dart';
import '../widgets/main_navigation_label.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final List<Widget> _mainPages;
  final ScrollController _mainPageController = ScrollController();
  final ScrollController _mushafSurahsController = ScrollController();
  final ScrollController _fortressChaptersController = ScrollController();

  void _scrollCurrentTabToTop(int index) {
    final controller = switch (index) {
      0 => _mainPageController,
      1 => _mushafSurahsController,
      2 => _fortressChaptersController,
      _ => null,
    };

    if (controller == null || !controller.hasClients) return;

    final offset = controller.offset;
    if (offset <= 0) return;

    final ms = (offset / 4).clamp(300, 600).toInt();

    controller.animateTo(
      0,
      duration: Duration(milliseconds: ms),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void initState() {
    super.initState();
    _mainPages = <Widget>[
      MainPrayerPage(scrollController: _mainPageController),
      SurahNamePage(scrollController: _mushafSurahsController),
      FortressPage(scrollController: _fortressChaptersController),
      const CounterMainPage(),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<NotificationScheduler>().requestPermissionsOnce();
    });
  }

  @override
  void dispose() {
    _mainPageController.dispose();
    _mushafSurahsController.dispose();
    _fortressChaptersController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    final gap = AppPaddings.withoutTopMedium.bottom;

    final double bottomMargin = Platform.isIOS ? gap : inset >= 40 ? inset + gap : math.max(inset, gap);
    final currentNavigatorIndex = context.select<MainState, int>(
      (s) => s.mainNavigationIndex,
    );
    return PopScope(
      canPop: currentNavigatorIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        context.read<MainState>().resetToHome();
      },
      child: Scaffold(
        body: IndexedStack(
          index: currentNavigatorIndex,
          children: _mainPages,
        ),
        extendBody: true,
        bottomNavigationBar: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true, // теперь на обеих платформах
          child: SafeArea(
            top: false,
            bottom: false, // нижний отступ задаём сами
            child: Card(
              elevation: 0.25,
              margin: AppPaddings.withoutTopMedium.copyWith(bottom: bottomMargin),
              shape: AppShapes.medium,
              child: SalomonBottomBar(
                selectedItemColor: appColors.primary,
                unselectedItemColor: appColors.onSurface,
                currentIndex: currentNavigatorIndex,
                onTap: (int index) {
                  if (currentNavigatorIndex != index) {
                    context.read<MainState>().changeNavigationIndex(index);
                  } else {
                    _scrollCurrentTabToTop(index);
                  }
                },
                items: [
                  SalomonBottomBarItem(
                    icon: const MainNavigationIcon(
                      iconPath: IconPaths.iconPathHome,
                    ),
                    title: const MainNavigationLabel(
                      label: AppStrings.titleHome,
                    ),
                  ),
                  SalomonBottomBarItem(
                    icon: const MainNavigationIcon(
                      iconPath: IconPaths.iconPathMushaf,
                    ),
                    title: const MainNavigationLabel(
                      label: AppStrings.titleMushaf,
                    ),
                  ),
                  SalomonBottomBarItem(
                    icon: const MainNavigationIcon(
                      iconPath: IconPaths.iconPathFortress,
                    ),
                    title: const MainNavigationLabel(
                      label: AppStrings.titleFortress,
                    ),
                  ),
                  SalomonBottomBarItem(
                    icon: const MainNavigationIcon(
                      iconPath: IconPaths.iconPathCounter,
                    ),
                    title: const MainNavigationLabel(
                      label: AppStrings.titleCounter,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
