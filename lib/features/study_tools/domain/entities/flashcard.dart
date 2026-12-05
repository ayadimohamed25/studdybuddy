import 'package:equatable/equatable.dart';

/// A question or term on the front, its answer on the back.
class Flashcard extends Equatable {
  const Flashcard({required this.front, required this.back});

  final String front;
  final String back;

  @override
  List<Object?> get props => [front, back];
}
