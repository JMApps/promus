import '../../../../core/database/constants/column_names.dart';
import '../../../../core/enums/line_type.dart';

class MushafPageModel {
  final int lineNumber;
  final LineType lineType;
  final bool isCentered;
  final int? surahNumber;
  final int? firstWordId;
  final int? lastWordId;
  final int? glyphId;
  final int? glyphSurahNumber;
  final int? glyphAyahNumber;
  final int? glyphWordNumber;
  final String? glyph;
  final String? word;
  final int? ayahId;
  final String? tafseerKey;
  final String? arabicAyah;
  final String? translationKuliev;
  final String? translationAbuAdel;

  const MushafPageModel({
    required this.lineNumber,
    required this.lineType,
    required this.isCentered,
    this.surahNumber,
    this.firstWordId,
    this.lastWordId,
    this.glyphId,
    this.glyphSurahNumber,
    this.glyphAyahNumber,
    this.glyphWordNumber,
    this.glyph,
    this.word,
    this.ayahId,
    this.tafseerKey,
    this.arabicAyah,
    this.translationKuliev,
    this.translationAbuAdel,
  });

  factory MushafPageModel.fromMap(Map<String, Object?> map) {
    return MushafPageModel(
      lineNumber: map[ColumnNames.lineNumber] as int,
      lineType: LineType.fromDb(map[ColumnNames.lineType] as String),
      isCentered: (map[ColumnNames.isCentered] as int) == 1,
      surahNumber: map[ColumnNames.numberSurah] as int?,
      firstWordId: map[ColumnNames.firstWordId] as int?,
      lastWordId: map[ColumnNames.lastWordId] as int?,
      glyphId: map[ColumnNames.id] as int?,
      glyphSurahNumber: map[ColumnNames.surahNumber] as int?,
      glyphAyahNumber: map[ColumnNames.ayahNumber] as int?,
      glyphWordNumber: map[ColumnNames.wordNumber] as int?,
      glyph: map[ColumnNames.glyph] as String?,
      word: map[ColumnNames.word] as String?,
      ayahId: map[ColumnNames.ayahId] as int?,
      tafseerKey: map[ColumnNames.tafseerKey] as String?,
      arabicAyah: map['arabic_ayah'] as String?,
      translationKuliev: map['translation_kuliev'] as String?,
      translationAbuAdel: map['translation_abu_adel'] as String?,
    );
  }
}
