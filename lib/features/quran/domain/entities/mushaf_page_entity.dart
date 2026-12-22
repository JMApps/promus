import 'package:equatable/equatable.dart';

import '../../../../core/enums/line_type.dart';

class MushafPageEntity extends Equatable {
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

  const MushafPageEntity({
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

  @override
  List<Object?> get props => [
    lineNumber,
    lineType,
    isCentered,
    surahNumber,
    firstWordId,
    lastWordId,
    glyphId,
    glyphSurahNumber,
    glyphAyahNumber,
    glyphWordNumber,
    glyph,
    word,
    ayahId,
    tafseerKey,
    arabicAyah,
    translationKuliev,
    translationAbuAdel,
  ];
}
