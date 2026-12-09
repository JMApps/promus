import '../entities/sfq_entity.dart';

abstract interface class SFQRepository {
  Future<List<SFQEntity>> fetchAllSFQ();
}
