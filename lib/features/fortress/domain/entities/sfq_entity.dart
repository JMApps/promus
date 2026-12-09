import 'package:equatable/equatable.dart';

class SFQEntity extends Equatable {
  final String ayahArabic;
  final String ayahTranslation;
  final String ayahSource;

  const SFQEntity({
    required this.ayahArabic,
    required this.ayahTranslation,
    required this.ayahSource,
  });

  @override
  List<Object?> get props => [
    ayahArabic,
    ayahTranslation,
    ayahSource,
  ];
}
