import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/font_families.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/name_of_ayah_entity.dart';
import '../state/names_of_state.dart';

class AyahItem extends StatelessWidget {
  const AyahItem({
    super.key,
    required this.ayah,
    required this.index,
  });

  final NameOfAyahEntity ayah;
  final int index;

  @override
  Widget build(BuildContext context) {
    final textSize = context.select<NamesOfState, double>((s) => s.textSize);
    return Card(
      margin: AppPaddings.bottomMedium,
      child: Padding(
        padding: AppPaddings.medium,
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Text(
              ayah.ayahArabic,
              style: TextStyle(
                fontFamily: FontFamilies.uthmanic,
                fontSize: textSize * 1.2,
                height: 1.75,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              ayah.ayahTranslation,
              style: TextStyle(
                fontSize: textSize,
                fontWeight: .bold,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              ayah.ayahSource,
              style: TextStyle(
                fontSize: textSize * 0.7,
              ),
              textAlign: .center,
            ),
          ],
        ),
      ),
    );
  }
}
