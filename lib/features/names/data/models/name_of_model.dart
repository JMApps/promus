import '../../../../core/database/constants/column_names.dart';

class NameOfModel {
  final int nameId;
  final String nameArabic;
  final String nameTranslation;
  final String nameTranscription;
  final String nameAudio;

  String get nameOfAudioName => nameAudio;

  const NameOfModel({
    required this.nameId,
    required this.nameArabic,
    required this.nameTranslation,
    required this.nameTranscription,
    required this.nameAudio,
  });

  factory NameOfModel.fromMap(Map<String, Object?> map) {
    return NameOfModel(
      nameId: map[ColumnNames.id] as int,
      nameArabic: map[ColumnNames.nameArabic] as String,
      nameTranslation: map[ColumnNames.nameTranslation] as String,
      nameTranscription: map[ColumnNames.nameTranscription] as String,
      nameAudio: map[ColumnNames.nameAudio] as String,
    );
  }
}
