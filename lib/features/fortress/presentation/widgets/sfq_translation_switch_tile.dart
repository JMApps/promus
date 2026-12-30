import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_text_styles.dart';

class SFQTranslationSwitchTile extends StatelessWidget {
  const SFQTranslationSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: AppPaddings.hrSmall,
      visualDensity: .compact,
      shape: AppShapes.small,
      title: Text(title, style: AppTextStyles.medium),
      value: value,
      onChanged: onChanged,
    );
  }
}
