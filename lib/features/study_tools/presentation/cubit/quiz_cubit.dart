import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_quiz.dart';
import 'quiz_state.dart';

/// Runs a quiz one question at a time and keeps the score (AC6–AC8).
class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this._generateQuiz) : super(const QuizState());

  final GenerateQuiz _generateQuiz;

  /// Generates a new quiz (also used by *New quiz*).
  Future<void> generate(Note note) async {
    emit(const QuizState(status: QuizStatus.loading));
    try {
      final questions = await _generateQuiz(note);
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.inProgress, questions: questions));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        QuizState(status: QuizStatus.failure, errorMessage: failure.message),
      );
    }
  }

  /// Picks [option] for the current question. One answer per question.
  void answer(int option) {
    if (state.status != QuizStatus.inProgress || state.isCurrentAnswered) {
      return;
    }
    emit(state.copyWith(answers: [...state.answers, option]));
  }

  /// Moves to the next question, or to the score after the last one.
  void next() {
    if (state.status != QuizStatus.inProgress || !state.isCurrentAnswered) {
      return;
    }
    if (state.isLastQuestion) {
      emit(state.copyWith(status: QuizStatus.finished));
    } else {
      emit(state.copyWith(currentIndex: state.currentIndex + 1));
    }
  }

  /// *Retry same quiz*: same questions, answers cleared.
  void retry() {
    if (state.questions.isEmpty) return;
    emit(
      state.copyWith(
        status: QuizStatus.inProgress,
        currentIndex: 0,
        answers: const [],
      ),
    );
  }
}
