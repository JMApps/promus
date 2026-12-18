import '../../../../core/database/constants/column_names.dart';
import '../../../../core/database/constants/table_names.dart';
import '../../../../core/database/names_of_database_helper.dart';
import '../../domain/entities/name_of_ayah_entity.dart';
import '../../domain/entities/name_of_clarification_entity.dart';
import '../../domain/entities/name_of_content_entity.dart';
import '../../domain/entities/name_of_entity.dart';
import '../../domain/repositories/names_of_repository.dart';
import '../mappers/name_of_ayah_mapper.dart';
import '../mappers/name_of_clarification_mapper.dart';
import '../mappers/name_of_content_mapper.dart';
import '../mappers/name_of_mapper.dart';
import '../models/name_of_ayah_model.dart';
import '../models/name_of_clarification_model.dart';
import '../models/name_of_content_model.dart';
import '../models/name_of_model.dart';

class NamesOfRepositoryImpl implements NamesOfRepository {

  final NamesOfDatabaseHelper _databaseHelper;

  const NamesOfRepositoryImpl(this._databaseHelper);

  @override
  Future<List<NameOfEntity>> fetchAllNames() async {
    final db = await _databaseHelper.db;

    final rows = await db.query(
      TableNames.tableOfNames,
      orderBy: ColumnNames.id,
    );

    return rows.map(NameOfModel.fromMap).toList(growable: false).toEntities();
  }

  @override
  Future<List<NameOfEntity>> fetchNamesByClarification({required int clarificationId}) async {
    final db = await _databaseHelper.db;

    final rows = await db.query(
      TableNames.tableOfNames,
        where: '${ColumnNames.sortedBy} = ?',
        whereArgs: [clarificationId]
    );

    return rows.map(NameOfModel.fromMap).toList(growable: false).toEntities();
  }

  @override
  Future<List<NameOfAyahEntity>> fetchAyahsByClarification({required int clarificationId}) async {
    final db = await _databaseHelper.db;

    final rows = await db.query(
      TableNames.tableOfAyahs,
      where: '${ColumnNames.sortedBy} = ?',
      whereArgs: [clarificationId]
    );

    return rows.map(NameOfAyahModel.fromMap).toList(growable: false).toEntities();
  }

  @override
  Future<List<NameOfClarificationEntity>> fetchAllClarifications() async {
    final db = await _databaseHelper.db;

    final rows = await db.query(
      TableNames.tableOfClarifications,
      orderBy: ColumnNames.id,
    );

    return rows.map(NameOfClarificationModel.fromMap).toList(growable: false).toEntities();
  }

  @override
  Future<List<NameOfContentEntity>> fetchAllContents() async {
    final db = await _databaseHelper.db;

    final rows = await db.query(
      TableNames.tableOfContents,
      orderBy: ColumnNames.id,
    );

    return rows.map(NameOfContentModel.fromMap).toList(growable: false).toEntities();
  }
}
