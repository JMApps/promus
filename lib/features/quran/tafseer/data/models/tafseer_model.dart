import '../../../../../core/database/constants/column_names.dart';

class TafseerModel {
  final int tafseerId;
  final String ayahKey;
  final String? fromAyah;
  final String? tafseer;

  const TafseerModel({
    required this.tafseerId,
    required this.ayahKey,
    required this.fromAyah,
    required this.tafseer,
  });

  factory TafseerModel.fromMap(Map<String, Object?> map) {
    return TafseerModel(
      tafseerId: map[ColumnNames.tafseerId] as int,
      ayahKey: map[ColumnNames.ayahKey] as String,
      fromAyah: map[ColumnNames.fromAyah] as String?,
      tafseer: map[ColumnNames.tafseer] as String?,
    );
  }
}
