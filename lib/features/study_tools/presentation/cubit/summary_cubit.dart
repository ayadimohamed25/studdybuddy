import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/summarize_note.dart';
import 'summary_state.dart';

class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this._summarizeNote, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const SummaryState());

  final SummarizeNote _summarizeNote;
  final DateTime Function() _now;

  /// Shows the summary saved on [note], if any, without calling AI (AC4).
  void showSaved(Note note) {
    final summary = note.summary;
    if (summary == null || summary.trim().isEmpty) return;
    emit(
      SummaryState(
        status: SummaryStatus.success,
        summary: summary,
        generatedAt: note.summaryUpdatedAt,
        isStale: note.hasStaleSummary,
      ),
    );
  }

  /// Generates a new summary and saves it on the note (AC3).
  ///
  /// If it fails, the previous summary (if any) stays on screen with the
  /// error next to it: a failed *Regenerate* never hides a saved summary.
  Future<void> generate(Note note) async {
    final previous = state;
    emit(
      SummaryState(
        status: SummaryStatus.loading,
        summary: previous.summary,
        generatedAt: previous.generatedAt,
        isStale: previous.isStale,
      ),
    );
    try {
      final summary = await _summarizeNote(note);
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.success,
          summary: summary,
          generatedAt: _now(),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.failure,
          summary: previous.summary,
          generatedAt: previous.generatedAt,
          isStale: previous.isStale,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
