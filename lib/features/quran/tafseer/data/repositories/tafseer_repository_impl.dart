import 'package:sqflite/sqflite.dart';

import '../../../../../core/database/constants/column_names.dart';
import '../../../../../core/database/constants/table_names.dart';
import '../../../../../core/database/tafseer_database_helper.dart';
import '../../domain/entities/tafseer_entity.dart';
import '../../domain/repositories/tafseer_repository.dart';
import '../mappers/tafseer_mapper.dart';
import '../models/tafseer_model.dart';

class TafseerRepositoryImpl implements TafseerRepository {
  final TafseerDatabaseHelper _tafseerDatabaseHelper;

  TafseerRepositoryImpl(this._tafseerDatabaseHelper);

  @override
  Future<TafseerEntity?> fetchTafseerByAyah({required String tafseerKey}) async {
    final Database database = await _tafseerDatabaseHelper.db;

    final rows = await database.query(
      TableNames.tableOfTafseer,
      where: '${ColumnNames.fromAyah} = ?',
      whereArgs: [tafseerKey],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return TafseerModel.fromMap(rows.first).tafseerToEntity();
  }
}
