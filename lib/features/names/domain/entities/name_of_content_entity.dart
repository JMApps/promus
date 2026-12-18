import 'package:equatable/equatable.dart';

class NameOfContentEntity extends Equatable {
  final int contentId;
  final String contentNumber;
  final String contentTitle;
  final String content;

  const NameOfContentEntity({
    required this.contentId,
    required this.contentNumber,
    required this.contentTitle,
    required this.content,
  });

  @override
  List<Object?> get props => [
    contentId,
    contentNumber,
    contentTitle,
    content,
  ];
}
