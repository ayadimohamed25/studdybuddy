import 'package:equatable/equatable.dart';

/// One multiple-choice question: 4 options, exactly one correct.
class QuizQuestion extends Equatable {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;

  /// Index of the correct option in [options] (0–3).
  final int correctIndex;

  /// One sentence shown after the answer.
  final String explanation;

  bool isCorrect(int optionIndex) => optionIndex == correctIndex;

  @override
  List<Object?> get props => [question, options, correctIndex, explanation];
}
