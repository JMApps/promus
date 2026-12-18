import '../../domain/entities/name_of_ayah_entity.dart';
import '../../domain/entities/name_of_clarification_entity.dart';
import '../../domain/entities/name_of_entity.dart';

typedef NamesOfViewData = ({
  bool isLoading,
  Object? error,
  List<NameOfEntity> allNames,
  Map<int, List<NameOfEntity>> names,
  Map<int, List<NameOfAyahEntity>> ayahs,
  List<NameOfClarificationEntity> clarifications,
  int lastNamesOfPage,
});
