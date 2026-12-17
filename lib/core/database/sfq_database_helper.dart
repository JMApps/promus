import 'constants/table_names.dart';
import 'service/asset_database.dart';

class SFQDatabaseHelper extends AssetDatabase {
  SFQDatabaseHelper._() : super(
    assetPath: '${TableNames.databasesPath}${TableNames.sFQDatabaseName}',
    fileName: TableNames.sFQDatabaseName,
    version: 1,
  );

  static final SFQDatabaseHelper instance = SFQDatabaseHelper._();
}
