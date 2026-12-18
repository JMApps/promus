import '../entities/tafseer_entity.dart';

abstract interface class TafseerRepository {
  Future<TafseerEntity?> fetchTafseerByAyah({required String tafseerKey});
}
