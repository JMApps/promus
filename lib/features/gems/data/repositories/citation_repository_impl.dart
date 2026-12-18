import '../../../../core/database/constants/column_names.dart';
import '../../../../core/database/constants/table_names.dart';
import '../../../../core/database/gems_database_helper.dart';
import '../../domain/entities/citation_entity.dart';
import '../../domain/repositories/citation_repository.dart';
import '../mappers/citation_mapper.dart';
import '../models/citation_model.dart';

class CitationRepositoryImpl implements CitationRepository {

  final GemsDatabaseHelper _gemsDatabaseHelper;

  const CitationRepositoryImpl(this._gemsDatabaseHelper);

  @override
  Future<List<CitationEntity>> fetchAllCitations() async {
    final db = await _gemsDatabaseHelper.db;

    final rows = await db.query(
      TableNames.tableOfGems,
      orderBy: ColumnNames.id,
    );

    return rows.map(CitationModel.fromMap).toList(growable: false).toEntities();
  }
}
