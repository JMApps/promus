import '../../../../core/database/constants/column_names.dart';

class SFQModel {
  final String ayahArabic;
  final String ayahTranslation;
  final String ayahSource;

  const SFQModel({
    required this.ayahArabic,
    required this.ayahTranslation,
    required this.ayahSource,
  });

  factory SFQModel.fromMap(Map<String, Object?> map) {
    return SFQModel(
      ayahArabic: map[ColumnNames.ayahArabic] as String,
      ayahTranslation: map[ColumnNames.ayahTranslation] as String,
      ayahSource: map[ColumnNames.ayahSource] as String,
    );
  }
}
