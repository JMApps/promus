import '../../domain/entities/name_of_entity.dart';
import '../models/name_of_model.dart';

extension NameOfMapper on NameOfModel {
  NameOfEntity toEntity() {
    return NameOfEntity(
      nameId: nameId,
      nameArabic: nameArabic,
      nameTranslation: nameTranslation,
      nameTranscription: nameTranscription,
      nameAudio: nameAudio,
    );
  }
}

extension NameOfListMapper on List<NameOfModel> {
  List<NameOfEntity> toEntities() => map((model) => model.toEntity()).toList(growable: false);
}
