/// Шрифты QCF объявлены в pubspec.yaml (секция fonts): движок сам читает
/// файл при первом обращении, без FontLoader и без перевёрстки всех текстов.
abstract final class QcfFontLoader {
  static String family(int page) => 'QCF_P$page';

  static Future<void> load(int page) => Future<void>.value();
}
