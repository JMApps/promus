import '../../../../core/database/constants/column_names.dart';

class NameOfAyahModel {
  final int ayahId;
  final String ayahArabic;
  final String ayahTranslation;
  final String ayahSource;

  const NameOfAyahModel({
    required this.ayahId,
    required this.ayahArabic,
    required this.ayahTranslation,
    required this.ayahSource,
  });

  factory NameOfAyahModel.fromMap(Map<String, Object?> map) {
    return NameOfAyahModel(
      ayahId: map[ColumnNames.id] as int,
      ayahArabic: map[ColumnNames.ayahArabic] as String,
      ayahTranslation: map[ColumnNames.ayahTranslation] as String,
      ayahSource: map[ColumnNames.ayahSource] as String,
    );
  }
}
