import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_paddings.dart';
import '../../../../core/theme/app_spacing.dart';
import 'render_timetable.dart';

class TimetableShareSheet extends StatefulWidget {
  const TimetableShareSheet({
    super.key,
    required this.country,
    required this.city,
    required this.month,
    required this.rows,
    required this.colors,
  });

  final String country;
  final String city;

  final DateTime month;
  final List<List<String>> rows;
  final ColorScheme colors;

  @override
  State<TimetableShareSheet> createState() => _TimetableShareSheetState();
}

class _TimetableShareSheetState extends State<TimetableShareSheet> {
  late final Future<Uint8List> _image = renderTimetable(
    country: widget.country,
    city: widget.city,
    month: widget.month,
    rows: widget.rows,
    colors: widget.colors,
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.65,
        child: Padding(
          padding: AppPaddings.withoutTopMedium,
          child: FutureBuilder<Uint8List>(
            future: _image,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text(AppStrings.imageCreationError),
                );
              }

              final bytes = snapshot.data;
              if (bytes == null) {
                return const Center(
                    child: Column(
                      mainAxisSize: .min,
                      spacing: AppSpacing.medium,
                      children: [
                        CircularProgressIndicator(),
                        Text(AppStrings.imageGeneration),
                  ],
                ));
              }

              return Column(
                spacing: AppSpacing.medium,
                children: [
                  Expanded(child: Image.memory(bytes, cacheWidth: 1080)),
                  Builder(
                    builder: (buttonContext) => SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        icon: const Icon(Icons.ios_share),
                        label: const Text(AppStrings.share),
                        onPressed: () async {
                          final box = buttonContext.findRenderObject()! as RenderBox;
                          await SharePlus.instance.share(
                            ShareParams(
                              files: [
                                XFile.fromData(bytes, mimeType: 'image/png'),
                              ],
                              fileNameOverrides: [
                                '${AppStrings.appName}_${widget.city}_${widget.month.month}_${widget.month.year}.png',
                              ],
                              sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
