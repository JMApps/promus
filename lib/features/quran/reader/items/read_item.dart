import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ayahs/lists/ayah_by_ayah_list.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import '../states/mushaf_settings_state.dart';
import 'mushaf_page_item.dart';

class ReadItem extends StatelessWidget {
  const ReadItem({
    super.key,
    required this.lines,
    required this.rows,
    this.scrollToVerseKey,
    required this.pageNumber,
  });

  final List<List<MushafPageEntity>> lines;
  final List<MushafPageEntity> rows;
  final String? scrollToVerseKey;
  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    final mushafMode = context.select<MushafSettingsState, bool>(
      (s) => s.mushafMode,
    );
    return mushafMode ? AyahByAyahList(
      rows: rows,
      scrollToVerseKey: scrollToVerseKey,
    ) : MushafPageItem(
      lines: lines,
      pageNumber: pageNumber,
    );
  }
}
