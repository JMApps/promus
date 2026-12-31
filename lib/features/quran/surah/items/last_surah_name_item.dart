import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/constants/font_families.dart';
import '../../../../../core/routes/names_router.dart';
import '../../../../../core/theme/app_paddings.dart';
import '../../../../../core/theme/app_shapes.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/args/reader_args.dart';
import '../../domain/entities/surah_name_entity.dart';
import '../../states/mushaf_page_number_state.dart';
import '../../states/mushaf_page_state.dart';

class LastSurahNameItem extends StatelessWidget {
  const LastSurahNameItem({
    super.key,
    required this.surah,
    this.pageNumber,
  });

  final SurahNameEntity surah;

  final int? pageNumber;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final page = pageNumber ?? surah.startPageNumber;
    return Padding(
      padding: AppPaddings.withoutTopSmall,
      child: Ink(
        decoration: ShapeDecoration(
          shape: AppShapes.medium,
          gradient: LinearGradient(
            colors: [
              appColors.primaryContainer,
              appColors.tertiaryContainer,
              appColors.secondaryContainer,
            ],
          ),
        ),
        child: Card(
          elevation: 0,
          color: Colors.transparent,
          child: ListTile(
            onTap: () async{
              await context.read<MushafPageState>().preparePage(surah.startPageNumber);
              if (!context.mounted) return;
              context.read<MushafPageNumberState>().setPageNumber(page);
              Navigator.pushNamed(
                context,
                NamesRouter.pageReader,
                arguments: ReaderArgs(pageNumber: page),
              );
            },
            shape: AppShapes.medium,
            contentPadding: AppPaddings.hrMedium,
            leading: CircleAvatar(
              radius: AppSpacing.medium + 3.5,
              backgroundColor: appColors.inversePrimary.withAlpha(125),
              child: Icon(
                Icons.history_rounded,
                size: AppSpacing.large,
                color: appColors.primary,
              ),
            ),
            title: Column(
              crossAxisAlignment: .stretch,
              children: [
                Text(
                  FontFamilies.glyphForSurahNumber(surah.surahNumber),
                  style: TextStyle(
                    color: appColors.primary,
                    fontFamily: FontFamilies.surahNameV4,
                    fontSize: 25.0,
                    height: 1,
                  ),
                ),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        surah.nameTranscription,
                        style: AppTextStyles.medium.copyWith(fontSize: 16),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        ' (${surah.nameTranslation})',
                        style: AppTextStyles.medium,
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            subtitle: Text(
              '${AppStrings.ayahsCount(surah.ayahsCount)} • ${surah.revelationPlace == 0 ? AppStrings.mecca : AppStrings.medina}',
              style: AppTextStyles.small,
              maxLines: 1,
              overflow: .ellipsis,
            ),
            trailing: Text(
              '${AppStrings.strShort}\n$page',
              style: AppTextStyles.small.copyWith(
                color: appColors.secondary,
              ),
              textAlign: .center,
            ),
          ),
        ),
      ),
    );
  }
}
