import '../../../../core/database/constants/column_names.dart';

class NameOfClarificationModel {
  final int clarificationId;
  final String clarificationTitle;
  final String clarificationContent;

  const NameOfClarificationModel({
    required this.clarificationId,
    required this.clarificationTitle,
    required this.clarificationContent,
  });

  factory NameOfClarificationModel.fromMap(Map<String, Object?> map) {
    return NameOfClarificationModel(
      clarificationId: map[ColumnNames.id] as int,
      clarificationTitle: map[ColumnNames.clarificationTitle] as String,
      clarificationContent: map[ColumnNames.clarificationContent] as String,
    );
  }
}
