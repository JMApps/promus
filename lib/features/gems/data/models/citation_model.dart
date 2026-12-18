import '../../../../core/database/constants/column_names.dart';

class CitationModel {
  final int id;
  final String citation;

  const CitationModel({
    required this.id,
    required this.citation,
  });

  factory CitationModel.fromMap(Map<String, Object?> map) {
    return CitationModel(
      id: map[ColumnNames.id] as int,
      citation: map[ColumnNames.citation] as String,
    );
  }
}
