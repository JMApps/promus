import 'package:material_ui/material_ui.dart';
import 'package:promus/core/theme/app_paddings.dart';

import '../../../../../core/constants/font_families.dart';
import '../../../../core/constants/icon_paths.dart';

class SurahHeaderItem extends StatelessWidget {
  const SurahHeaderItem({
    super.key,
    required this.surahNumber,
  });

  final int surahNumber;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    return Padding(
      padding: AppPaddings.bottomSmall,
      child: SizedBox(
        height: 45,
        child: Stack(
          alignment: .center,
          children: [
            Positioned.fill(
              child: Image.asset(
                IconPaths.iconMainFrame,
                color: appColors.primary,
                colorBlendMode: .srcIn,
                fit: .fill,
              ),
            ),
            FractionallySizedBox(
              widthFactor: 0.45,
              heightFactor: 0.75,
              child: FittedBox(
                child: Text(
                  String.fromCharCode(
                    surahNumber == 102 ? 0xE102 : 0xE000 + surahNumber,
                  ),
                  style: TextStyle(
                    fontFamily: FontFamilies.surahNameV2,
                    color: appColors.primary,
                    fontSize: 22.0,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
