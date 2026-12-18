import 'constants/table_names.dart';
import 'service/asset_database.dart';

class GemsDatabaseHelper extends AssetDatabase {
  GemsDatabaseHelper._() : super(
    assetPath: '${TableNames.databasesPath}${TableNames.gemsDatabaseName}',
    fileName: TableNames.gemsDatabaseName,
    version: 1,
  );

  static final GemsDatabaseHelper instance = GemsDatabaseHelper._();
}
