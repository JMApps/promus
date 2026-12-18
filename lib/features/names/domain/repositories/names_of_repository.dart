import '../entities/name_of_ayah_entity.dart';
import '../entities/name_of_clarification_entity.dart';
import '../entities/name_of_content_entity.dart';
import '../entities/name_of_entity.dart';

abstract interface class NamesOfRepository {
  Future<List<NameOfEntity>> fetchAllNames();
  Future<List<NameOfEntity>> fetchNamesByClarification({required int clarificationId});
  Future<List<NameOfAyahEntity>> fetchAyahsByClarification({required int clarificationId});
  Future<List<NameOfContentEntity>> fetchAllContents();
  Future<List<NameOfClarificationEntity>> fetchAllClarifications();
}
