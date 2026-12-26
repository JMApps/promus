import '../../../../core/database/constants/column_names.dart';
import '../../../../core/database/constants/table_names.dart';
import '../../../../core/database/mushaf_database_helper.dart';
import '../../domain/entities/mushaf_page_entity.dart';
import '../../domain/repositories/mushaf_page_repository.dart';
import '../mappers/mushaf_page_mapper.dart';
import '../models/mushaf_page_model.dart';

class MushafPageRepositoryImpl implements MushafPageRepository {
  final MushafDatabaseHelper _databaseHelper;

  const MushafPageRepositoryImpl(this._databaseHelper);

  @override
  Future<List<MushafPageEntity>> fetchMushafPageData({required int pageNumber}) async {
    final db = await _databaseHelper.db;

    // join строк страницы с глифами, общий для обоих запросов
    const layoutGlyphs = '''
    ${TableNames.tableOfLayout} pl
    LEFT JOIN ${TableNames.tableOfGlyph} g
      ON g.${ColumnNames.id} BETWEEN pl.${ColumnNames.firstWordId} AND pl.${ColumnNames.lastWordId}
  ''';

    final wordsFuture = db.rawQuery('''
    SELECT
      pl.${ColumnNames.lineNumber}, pl.${ColumnNames.lineType},
      pl.${ColumnNames.isCentered}, pl.${ColumnNames.numberSurah},
      pl.${ColumnNames.firstWordId}, pl.${ColumnNames.lastWordId},
      g.${ColumnNames.id}, g.${ColumnNames.surahNumber},
      g.${ColumnNames.ayahNumber}, g.${ColumnNames.wordNumber},
      g.${ColumnNames.glyph}, g.${ColumnNames.word}
    FROM $layoutGlyphs
    WHERE pl.${ColumnNames.pageNumber} = ?
    ORDER BY pl.${ColumnNames.lineNumber}, g.${ColumnNames.id}
  ''', [pageNumber]);

    final ayahsFuture = db.rawQuery('''
    SELECT
      p.s, p.a,
      ab.${ColumnNames.ayahId} AS ayah_id,
      ab.${ColumnNames.tafseerKey} AS tafseer_key,
      ab.${ColumnNames.ayah} AS arabic_ayah,
      t.ayah_ru_kuliev AS translation_kuliev,
      t.ayah_ru_adel AS translation_abu_adel
    FROM (
      SELECT DISTINCT
        g.${ColumnNames.surahNumber} AS s,
        g.${ColumnNames.ayahNumber} AS a
      FROM $layoutGlyphs
      WHERE pl.${ColumnNames.pageNumber} = ?
    ) p
    JOIN ${TableNames.tableOfAyah} ab
      ON ab.${ColumnNames.surahNumber} = p.s AND ab.${ColumnNames.ayahNumber} = p.a
    LEFT JOIN ${TableNames.tableOfTranslations} t
      ON t.ayah_key = ab.${ColumnNames.verseKey}
  ''', [pageNumber]);

    final (words, ayahs) = await (wordsFuture, ayahsFuture).wait;

    final ayahsByKey = {
      for (final row in ayahs) '${row['s']}:${row['a']}': row,
    };

    return words.map((word) {
      final key = '${word[ColumnNames.surahNumber]}:${word[ColumnNames.ayahNumber]}';
      return MushafPageModel.fromMap({...word, ...?ayahsByKey[key]}).mushafPageToEntity();
    }).toList(growable: false);
  }
}
