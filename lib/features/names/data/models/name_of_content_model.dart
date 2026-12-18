import '../../../../core/database/constants/column_names.dart';

class NameOfContentModel {
  final int contentId;
  final String contentNumber;
  final String contentTitle;
  final String content;

  const NameOfContentModel({
    required this.contentId,
    required this.contentNumber,
    required this.contentTitle,
    required this.content,
  });

  factory NameOfContentModel.fromMap(Map<String, Object?> map) {
    return NameOfContentModel(
      contentId: map[ColumnNames.id] as int,
      contentNumber: map[ColumnNames.contentNumber] as String,
      contentTitle: map[ColumnNames.contentTitle] as String,
      content: map[ColumnNames.content] as String,
    );
  }
}
