import 'package:flutter_html/flutter_html.dart';
import 'package:material_ui/material_ui.dart';
import 'package:promus/core/theme/app_paddings.dart';

import '../../../../core/constants/font_families.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/citation_entity.dart';
import '../widgets/gem_option_card.dart';

class SearchGemItem extends StatelessWidget {
  const SearchGemItem({
    super.key,
    required this.citationModel,
    required this.citationLength,
    required this.index,
  });

  final CitationEntity citationModel;
  final int citationLength;
  final int index;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    return Card(
      color: appColors.surface,
      margin: AppPaddings.withoutTopSmall,
      child: Column(
        children: [
          Html(
            data: citationModel.citation,
            style: {
              '#': Style(
                fontSize: FontSize(17.0),
                fontFamily: FontFamilies.ptSans,
                color: appColors.onSurfaceVariant,
                textAlign: .center,
              ),
            },
          ),
          GemOptionCard(
            gemModel: citationModel,
            gemLength: citationLength,
            index: index,
          ),
          const SizedBox(height: AppSpacing.small),
        ],
      ),
    );
  }
}
