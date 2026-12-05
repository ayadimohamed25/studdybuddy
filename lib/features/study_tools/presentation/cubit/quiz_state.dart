import 'package:equatable/equatable.dart';

import '../../domain/entities/quiz_question.dart';

enum QuizStatus { initial, loading, inProgress, finished, failure }

class QuizState extends Equatable {
  const QuizState({
    this.status = QuizStatus.initial,
    this.questions = const [],
    this.currentIndex = 0,
    this.answers = const [],
    this.errorMessage,
  });

  final QuizStatus status;
  final List<QuizQuestion> questions;
  final int currentIndex;

  /// The option picked for each answered question, in order.
  final List<int> answers;
  final String? errorMessage;

  QuizQuestion get currentQuestion => questions[currentIndex];

  bool get isCurrentAnswered => answers.length > currentIndex;

  int? get currentAnswer => isCurrentAnswered ? answers[currentIndex] : null;

  bool get isLastQuestion => currentIndex == questions.length - 1;

  /// Whether question [index] was answered correctly.
  bool isAnswerCorrect(int index) =>
      index < answers.length && questions[index].isCorrect(answers[index]);

  int get score => [
    for (var i = 0; i < answers.length; i++) i,
  ].where(isAnswerCorrect).length;

  QuizState copyWith({
    QuizStatus? status,
    int? currentIndex,
    List<int>? answers,
  }) => QuizState(
    status: status ?? this.status,
    questions: questions,
    currentIndex: currentIndex ?? this.currentIndex,
    answers: answers ?? this.answers,
  );

  @override
  List<Object?> get props => [
    status,
    questions,
    currentIndex,
    answers,
    errorMessage,
  ];
}
