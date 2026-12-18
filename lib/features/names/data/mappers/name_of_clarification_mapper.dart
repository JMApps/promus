import '../../domain/entities/name_of_clarification_entity.dart';
import '../models/name_of_clarification_model.dart';

extension NameOfClarificationMapper on NameOfClarificationModel {
  NameOfClarificationEntity toEntity() {
    return NameOfClarificationEntity(
      clarificationId: clarificationId,
      clarificationTitle: clarificationTitle,
      clarificationContent: clarificationContent,
    );
  }
}

extension NameOfClarificationListMapper on List<NameOfClarificationModel> {
  List<NameOfClarificationEntity> toEntities() => map((model) => model.toEntity()).toList(growable: false);
}
