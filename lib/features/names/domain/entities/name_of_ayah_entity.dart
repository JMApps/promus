import 'package:equatable/equatable.dart';

class NameOfAyahEntity extends Equatable {
  final int ayahId;
  final String ayahArabic;
  final String ayahTranslation;
  final String ayahSource;

  const NameOfAyahEntity({
    required this.ayahId,
    required this.ayahArabic,
    required this.ayahTranslation,
    required this.ayahSource,
  });

  @override
  List<Object?> get props => [
    ayahId,
    ayahArabic,
    ayahTranslation,
    ayahSource,
  ];
}
