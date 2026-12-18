import 'package:equatable/equatable.dart';

class NameOfClarificationEntity extends Equatable {
  final int clarificationId;
  final String clarificationTitle;
  final String clarificationContent;

  const NameOfClarificationEntity({
    required this.clarificationId,
    required this.clarificationTitle,
    required this.clarificationContent,
  });

  @override
  List<Object?> get props => [
    clarificationId,
    clarificationTitle,
    clarificationContent,
  ];
}
