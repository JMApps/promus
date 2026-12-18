import '../entities/citation_entity.dart';

abstract interface class CitationRepository {
  Future<List<CitationEntity>> fetchAllCitations();
}
