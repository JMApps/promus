import '../../domain/entities/tafseer_entity.dart';
import '../models/tafseer_model.dart';

extension TafseerMapper on TafseerModel {
  TafseerEntity tafseerToEntity() {
    return TafseerEntity(
      tafseerId: tafseerId,
      ayahKey: ayahKey,
      fromAyah: fromAyah,
      tafseer: tafseer,
    );
  }
}
