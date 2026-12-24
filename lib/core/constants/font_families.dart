abstract final class FontFamilies {
  static const String ptSans = 'PT Sans';
  static const String uthmanic = 'Uthmanic';
  static const String surahNameV4 = 'Surah name v4';
  static const String surahNameV2 = 'Surah name v2';
  static const String juzName = 'Juz name';
  static const String notoNaskh = 'Noto Naskh';
  // ignore: constant_identifier_names
  static const String Qcf_BSML = 'QCF_BSML';

  static String pageFont(int pageNumber) => 'p$pageNumber';

  static String glyphForSurahNumber(int surahNumber) => String.fromCharCode(0xE000 + surahNumber);
}
