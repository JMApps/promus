import '../../domain/entities/citation_entity.dart';
import '../models/citation_model.dart';

extension CitiationMapper on CitationModel {
  CitationEntity toEntity() {
    return CitationEntity(
      id: id,
      citation: citation,
    );
  }
}

extension CitationListMapper on List<CitationModel> {
  List<CitationEntity> toEntities() => map((model) => model.toEntity()).toList(growable: false);
}
