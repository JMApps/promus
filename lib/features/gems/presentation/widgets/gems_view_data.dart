import '../../domain/entities/citation_entity.dart';

typedef GemsViewData = ({
  bool isLoading,
  Object? error,
  List<CitationEntity> citations,
  bool pageMode,
  int lastGemPage,
});
