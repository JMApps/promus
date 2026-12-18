import 'package:equatable/equatable.dart';

class CitationEntity extends Equatable {
  final int id;
  final String citation;

  const CitationEntity({
    required this.id,
    required this.citation,
  });

  @override
  List<Object?> get props => [
    id,
    citation,
  ];
}
