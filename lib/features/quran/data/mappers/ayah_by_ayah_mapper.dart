import '../../domain/entities/ayah_by_ayah_entity.dart';
import '../models/ayah_by_ayah_model.dart';

extension AyahByAyahMapper on AyahByAyahModel {
  AyahByAyahEntity ayahByAyahToEntity() {
    return AyahByAyahEntity(
      ayahId: ayahId,
      verseKey: verseKey,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      ayahArabic: ayahArabic,
      translationKuliev: translationKuliev,
      translationAbuAdel: translationAbuAdel,
      tafseerKey: tafseerKey,
      ayahPageNumber: ayahPageNumber,
      ayahPosition: ayahPosition,
    );
  }
}
