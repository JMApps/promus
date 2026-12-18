import '../../domain/entities/name_of_content_entity.dart';
import '../models/name_of_content_model.dart';

extension NameOfContentMapper on NameOfContentModel {
  NameOfContentEntity toEntity() {
    return NameOfContentEntity(
      contentId: contentId,
      contentNumber: contentNumber,
      contentTitle: contentTitle,
      content: content,
    );
  }
}

extension NameOfContentListMapper on List<NameOfContentModel> {
  List<NameOfContentEntity> toEntities() => map((model) => model.toEntity()).toList(growable: false);
}
