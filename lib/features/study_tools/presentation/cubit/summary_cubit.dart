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
  Future<void> generate(Note note) async {
    emit(const SummaryState(status: SummaryStatus.loading));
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
          errorMessage: failure.message,
        ),
      );
    }
  }
}
