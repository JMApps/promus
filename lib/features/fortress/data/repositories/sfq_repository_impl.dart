import '../../../../core/database/constants/column_names.dart';
import '../../../../core/database/constants/table_names.dart';
import '../../../../core/database/service/sfq_database_helper.dart';
import '../../domain/entities/sfq_entity.dart';
import '../../domain/repositories/sfq_repository.dart';
import '../mappers/sfq_mapper.dart';
import '../models/sfq_model.dart';

class SFQRepositoryImpl implements SFQRepository {

  final SFQDatabaseHelper _databaseHelper;

  SFQRepositoryImpl(this._databaseHelper);

  @override
  Future<List<SFQEntity>> fetchAllSFQ() async {
    final db = await _databaseHelper.db;

    final rows = await db.query(
      TableNames.tableOfSFQ,
      orderBy: ColumnNames.id,
    );

    return rows.map(SFQModel.fromMap).toList(growable: false).toEntities();
  }
}
