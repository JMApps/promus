import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/sfq_entity.dart';

class SFQOptionCard extends StatelessWidget {
  const SFQOptionCard({
    super.key,
    required this.sfQModel,
    required this.sfQLength,
    required this.index,
  });

  final SFQEntity sfQModel;
  final int sfQLength;
  final int index;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: .end,
      children: [
        IconButton.filledTonal(
          onPressed: () async {
            final content = await _fullContent(context);
            await Clipboard.setData(ClipboardData(text: content));

            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: appColors.inversePrimary,
                content: Text(
                  AppStrings.copied,
                  style: AppTextStyles.medium.copyWith(
                    color: appColors.primary,
                  ),
                ),
                duration: const Duration(seconds: 1),
              ),
            );
          },
          iconSize: AppSpacing.large,
          icon: const Icon(Icons.copy_rounded),
        ),
        const SizedBox(width: AppSpacing.small),
        IconButton.filledTonal(
          onPressed: () async {
            final box = context.findRenderObject() as RenderBox?;
            final content = await _fullContent(context);

            await SharePlus.instance.share(
              ShareParams(
                text: content,
                sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
              ),
            );
          },
          iconSize: AppSpacing.large,
          icon: const Icon(Icons.ios_share),
        ),
        const SizedBox(width: AppSpacing.small),
        CircleAvatar(
          child: Text(
            '$index/$sfQLength',
            style: AppTextStyles.small,
          ),
        ),
        const SizedBox(width: AppSpacing.medium),
      ],
    );
  }

  Future<String> _fullContent(BuildContext context) async {
    return [
      _sfQContent(sfQModel),
    ].where((s) => s.trim().isNotEmpty).join('\n\n');
  }

  String _sfQContent(SFQEntity model) {
    final parts = [
      model.ayahArabic,
      model.ayahTranslation,
      model.ayahSource,
    ].whereType<String>().where((s) => s.trim().isNotEmpty);

    return parts.join('\n\n');
  }
}
