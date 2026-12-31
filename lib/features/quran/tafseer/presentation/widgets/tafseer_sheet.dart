import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_paddings.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../reader/states/mushaf_settings_state.dart';
import '../state/tafseer_state.dart';

class TafseerSheet extends StatelessWidget {
  const TafseerSheet({
    super.key,
    required this.verseKey,
  });

  final String verseKey;
  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final (isLoading, hasError, text) = context.select<TafseerState, (bool, bool, String?)>(
          (s) => (s.isLoading, s.error != null, s.tafseerEntity?.tafseer),
    );
    final translationSize = context.select<MushafSettingsState, double>(
          (s) => s.translationSize,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: MediaQuery.sizeOf(context).height * 0.4,
      ),
      child: isLoading ? const Center(child: CircularProgressIndicator()) : hasError ? const Center(child: Text(AppStrings.tafseerLoadError)) : text == null || text.isEmpty ? const Center(child: Text(AppStrings.tafseerNotFound)) : Scrollbar(
        child: SingleChildScrollView(
          padding: AppPaddings.withoutTopMedium.copyWith(
            bottom: Platform.isAndroid ? bottomPadding : AppSpacing.medium,
          ),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Container(
                width: 65,
                padding: AppPaddings.small,
                alignment: .center,
                decoration: BoxDecoration(
                  color: appColors.secondaryContainer.withAlpha(155),
                  borderRadius: AppRadius.small,
                ),
                child: Text(verseKey),
              ),
              const SizedBox(height: AppSpacing.medium),
              SelectableText(
                text,
                style: AppTextStyles.medium.copyWith(
                  fontSize: translationSize,
                ),
                textAlign: .justify,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
