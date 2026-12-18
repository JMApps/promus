import 'package:equatable/equatable.dart';

class TafseerEntity extends Equatable {
  final int tafseerId;
  final String ayahKey;
  final String? fromAyah;
  final String? tafseer;

  bool get isTafseer => fromAyah != null;

  const TafseerEntity({
    required this.tafseerId,
    required this.ayahKey,
    required this.fromAyah,
    required this.tafseer,
  });

  @override
  List<Object?> get props => [
    tafseerId,
    ayahKey,
    fromAyah,
    tafseer,
  ];
}
