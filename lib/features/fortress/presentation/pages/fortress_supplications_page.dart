import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constant_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/fortress_database_helper.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../data/repositories/fortress_supplication_repository_impl.dart';
import '../../domain/entities/fortress_chapter_entity.dart';
import '../../domain/entities/fortress_supplication_entity.dart';
import '../states/favorite_fortress_chapters_state.dart';
import '../states/fortress_chapters_state.dart';
import '../states/fortress_settings_state.dart';
import '../states/fortress_supplications_state.dart';
import 'page_mode_supplications_page.dart';
import 'vertical_mode_supplications_page.dart';

/// Экран главы Крепости: загружает мольбы и выбирает режим показа.
///
/// Вся работа с состоянием здесь, а экраны режимов только рисуют то,
/// что им передали. Поэтому загрузка запускается один раз и не
/// повторяется при переключении режима.
class FortressSupplicationsPage extends StatefulWidget {
  const FortressSupplicationsPage({
    super.key,
    required this.chapterId,
  });

  final int chapterId;

  @override
  State<FortressSupplicationsPage> createState() => _FortressSupplicationsPageState();
}

class _FortressSupplicationsPageState extends State<FortressSupplicationsPage> {
  final _fortressSettingsBox = Hive.box(AppConstantKeys.keyFortressSettingsBox);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FortressSupplicationState(
            FortressSupplicationRepositoryImpl(FortressDatabaseHelper.instance),
            chapterId: widget.chapterId,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => FortressSettingsState(_fortressSettingsBox),
        ),
      ],
      child: Builder(
        builder: (context) {
          final appColors = Theme.of(context).colorScheme;
          final chapter = context.select<FortressChapterState, FortressChapterEntity?>(
                (s) => s.chapterById(widget.chapterId),
          );
          final isLoading = context.select<FortressSupplicationState, bool>(
            (s) => s.isLoading,
          );
          final error = context.select<FortressSupplicationState, Object?>(
            (s) => s.error,
          );
          final supplications = context.select<FortressSupplicationState, List<FortressSupplicationEntity>?>(
                (s) => s.cachedSupplicationsByChapter(widget.chapterId),
          );
          final pageMode = context.select<FortressSettingsState, bool>(
            (s) => s.pageMode,
          );
          final isFavorite = context.select<FavoriteFortressChaptersState, bool>(
                (s) => s.isFavorite(widget.chapterId),
          );

          if (chapter == null) {
            return Scaffold(
              appBar: AppBar(title: const Text(AppStrings.titleFortress)),
              body: const Center(child: CircularProgressIndicator.adaptive()),
            );
          }

          return switch ((isLoading, supplications, error)) {
            (true, _, _) || (_, null, null) => const Scaffold(
              body: Center(child: CircularProgressIndicator.adaptive()),
            ),
            (_, null, final e?) => Scaffold(
              appBar: AppBar(title: const Text(AppStrings.titleFortress)),
              body: Padding(
                padding: AppPaddings.medium,
                child: Center(
                  child: Text('$e', style: TextStyle(color: appColors.error)),
                ),
              ),
            ),
            (_, final list?, _) =>
              pageMode ? PageModeSupplicationsPage(
                chapter: chapter,
                isFavoriteChapter: isFavorite,
                supplications: list,
              ) : VerticalModeSupplicationsPage(
                chapter: chapter,
                isFavoriteChapter: isFavorite,
                supplications: list,
              ),
          };
        },
      ),
    );
  }
}
