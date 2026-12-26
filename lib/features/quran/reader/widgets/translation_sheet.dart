import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

class TranslationSheet extends StatelessWidget {
  const TranslationSheet({
    super.key,
    required this.verseKey,
    this.kuliev,
    this.abuAdel,
  });

  final String verseKey;
  final String? kuliev;
  final String? abuAdel;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.labelLarge;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final appColors = Theme.of(context).colorScheme;
    return Scrollbar(
      child: SingleChildScrollView(
        padding: AppPaddings.medium.copyWith(
          bottom: AppSpacing.medium + bottomInset,
        ),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            Container(
              width: .infinity,
              padding: AppPaddings.small,
              alignment: .center,
              decoration: BoxDecoration(
                color: appColors.secondaryContainer.withAlpha(155),
                borderRadius: AppRadius.small,
              ),
              child: Text(verseKey),
            ),
            if (kuliev != null) ...[
              const SizedBox(height: AppSpacing.medium),
              Text(
                '[${AppStrings.kuliev}]',
                style: titleStyle?.copyWith(color: appColors.primary),
                textAlign: .justify,
              ),
              Text(
                kuliev!,
                style: const TextStyle(fontSize: 20.0),
                textAlign: .justify,
              ),
            ],
            if (abuAdel != null) ...[
              const SizedBox(height: AppSpacing.medium),
              Text(
                '[${AppStrings.abuAdel}]',
                style: titleStyle?.copyWith(color: appColors.primary),
                textAlign: .justify,
              ),
              Text(
                abuAdel!,
                style: const TextStyle(fontSize: 20.0),
                textAlign: .justify,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
