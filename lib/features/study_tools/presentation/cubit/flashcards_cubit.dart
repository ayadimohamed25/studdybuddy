import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_flashcards.dart';
import 'flashcards_state.dart';

/// A deck of flip cards (AC9, AC10).
class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit(this._generateFlashcards) : super(const FlashcardsState());

  final GenerateFlashcards _generateFlashcards;

  Future<void> generate(Note note) async {
    emit(const FlashcardsState(status: FlashcardsStatus.loading));
    try {
      final cards = await _generateFlashcards(note);
      if (isClosed) return;
      emit(FlashcardsState(status: FlashcardsStatus.success, cards: cards));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  void flip() {
    if (state.status != FlashcardsStatus.success) return;
    emit(state.copyWith(isFlipped: !state.isFlipped));
  }

  /// Next card, front side up.
  void next() {
    if (!state.hasNext) return;
    emit(state.copyWith(index: state.index + 1, isFlipped: false));
  }

  /// Previous card, front side up.
  void previous() {
    if (!state.hasPrevious) return;
    emit(state.copyWith(index: state.index - 1, isFlipped: false));
  }
}
