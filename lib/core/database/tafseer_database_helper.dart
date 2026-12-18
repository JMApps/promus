import 'constants/table_names.dart';
import 'service/asset_database.dart';

class TafseerDatabaseHelper extends AssetDatabase {
  TafseerDatabaseHelper._() : super(
    assetPath: '${TableNames.databasesPath}${TableNames.tafseerSaadiDatabaseName}',
    fileName: TableNames.tafseerSaadiDatabaseName,
    version: 1,
  );

  static final TafseerDatabaseHelper instance = TafseerDatabaseHelper._();
}
