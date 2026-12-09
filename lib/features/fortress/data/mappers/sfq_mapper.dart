import '../../domain/entities/sfq_entity.dart';
import '../models/sfq_model.dart';

extension SFQMapper on SFQModel {
  SFQEntity toEntity() {
    return SFQEntity(
      ayahArabic: ayahArabic,
      ayahTranslation: ayahTranslation,
      ayahSource: ayahSource,
    );
  }
}

extension SFQListMapper on List<SFQModel> {
  List<SFQEntity> toEntities() => map((model) => model.toEntity()).toList(growable: false);
}
