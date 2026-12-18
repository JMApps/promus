import 'package:equatable/equatable.dart';

class NameOfEntity extends Equatable {
  final int nameId;
  final String nameArabic;
  final String nameTranslation;
  final String nameTranscription;
  final String nameAudio;

  String get nameOfAudioName => nameAudio;

  const NameOfEntity({
    required this.nameId,
    required this.nameArabic,
    required this.nameTranslation,
    required this.nameTranscription,
    required this.nameAudio,
  });

  @override
  List<Object?> get props => [
    nameId,
    nameArabic,
    nameTranslation,
    nameTranscription,
    nameAudio,
  ];
}
