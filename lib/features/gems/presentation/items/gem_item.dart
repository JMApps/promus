import 'package:flutter_html/flutter_html.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/font_families.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../domain/entities/citation_entity.dart';
import '../states/gems_state.dart';
import '../widgets/gem_option_card.dart';

class GemItem extends StatelessWidget {
  const GemItem({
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
    final textSize = context.select<GemsState, double>((s) => (s.textSize));
    return Card(
      margin: AppPaddings.withoutTopSmallBottomMedium,
      color: appColors.surface,
      clipBehavior: .antiAlias,
      child: Center(
        child: SingleChildScrollView(
          padding: AppPaddings.small,
          child: Column(
            children: [
              Html(
                data: citationModel.citation,
                style: {
                  '#': Style(
                    fontSize: FontSize(textSize),
                    fontFamily: FontFamilies.ptSans,
                    color: appColors.onSurfaceVariant,
                    textAlign: .center
                  )
                },
              ),
              GemOptionCard(
                gemModel: citationModel,
                gemLength: citationLength,
                index: index + 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
