import 'package:material_ui/material_ui.dart';

import '../../../core/routes/names_router.dart';
import '../../../core/theme/app_spacing.dart';
import '../items/main_gallery_item.dart';

class MainGalleryList extends StatelessWidget {
  const MainGalleryList({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = (constraints.maxWidth / 100).floor().clamp(3, 5);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: .zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppSpacing.small,
            childAspectRatio: 1.75,
          ),
          itemCount: 3,
          itemBuilder: (context, index) {
            return MainGalleryItem(
              routeName: NamesRouter.galleryPageNames[index],
              index: index,
            );
          },
        );
      },
    );
  }
}
