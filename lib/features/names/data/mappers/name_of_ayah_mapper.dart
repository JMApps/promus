import '../../domain/entities/name_of_ayah_entity.dart';
import '../models/name_of_ayah_model.dart';

extension NameOfAyahMapper on NameOfAyahModel {
  NameOfAyahEntity toEntity() {
    return NameOfAyahEntity(
      ayahId: ayahId,
      ayahArabic: ayahArabic,
      ayahTranslation: ayahTranslation,
      ayahSource: ayahSource,
    );
  }
}

extension NameOfAyahListMapper on List<NameOfAyahModel> {
  List<NameOfAyahEntity> toEntities() => map((model) => model.toEntity()).toList(growable: false);
}
