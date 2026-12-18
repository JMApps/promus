import 'constants/table_names.dart';
import 'service/asset_database.dart';

class NamesOfDatabaseHelper extends AssetDatabase {
  NamesOfDatabaseHelper._() : super(
    assetPath: '${TableNames.databasesPath}${TableNames.namesOfDatabaseName}',
    fileName: TableNames.namesOfDatabaseName,
    version: 1,
  );

  static final NamesOfDatabaseHelper instance = NamesOfDatabaseHelper._();
}
