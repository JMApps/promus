import 'package:flutter/foundation.dart';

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

    final result = await db.rawQuery(
      '''
        WITH page_layout AS (
          SELECT
            ${ColumnNames.pageNumber},
            ${ColumnNames.lineNumber},
            ${ColumnNames.lineType},
            ${ColumnNames.isCentered},
            ${ColumnNames.firstWordId},
            ${ColumnNames.lastWordId},
            ${ColumnNames.numberSurah}
          FROM ${TableNames.tableOfLayout}
          WHERE ${ColumnNames.pageNumber} = ?
        )
        SELECT
          pl.${ColumnNames.lineNumber},
          pl.${ColumnNames.lineType},
          pl.${ColumnNames.isCentered},
          pl.${ColumnNames.numberSurah},
          pl.${ColumnNames.firstWordId},
          pl.${ColumnNames.lastWordId},
          g.${ColumnNames.id},
          g.${ColumnNames.surahNumber},
          g.${ColumnNames.ayahNumber},
          g.${ColumnNames.wordNumber},
          g.${ColumnNames.glyph},
          g.${ColumnNames.word},
          ab.${ColumnNames.ayahId} AS ayah_id,
          ab.${ColumnNames.tafseerKey} AS tafseer_key,
          ab.${ColumnNames.ayah} AS arabic_ayah,
          t.ayah_ru_kuliev AS translation_kuliev,
          t.ayah_ru_adel AS translation_abu_adel
        FROM page_layout pl
        LEFT JOIN ${TableNames.tableOfGlyph} g ON (
          pl.${ColumnNames.firstWordId} IS NOT NULL
          AND g.${ColumnNames.id} BETWEEN
            pl.${ColumnNames.firstWordId}
            AND pl.${ColumnNames.lastWordId}
        )
        LEFT JOIN ${TableNames.tableOfAyah} ab ON (
          g.${ColumnNames.surahNumber} = ab.${ColumnNames.surahNumber}
          AND g.${ColumnNames.ayahNumber} = ab.${ColumnNames.ayahNumber}
        )
        LEFT JOIN ${TableNames.tableOfTranslations} t ON (
          ab.${ColumnNames.verseKey} = t.ayah_key
        )
        ORDER BY pl.${ColumnNames.lineNumber}, g.${ColumnNames.id}
        ''',
      [pageNumber],
    );

    return result.map((row) => MushafPageModel.fromMap(row).mushafPageToEntity()).toList(growable: false);
  }
}
