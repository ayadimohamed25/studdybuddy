import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/study_hub_cubit.dart';
import '../cubit/study_hub_state.dart';
import '../cubit/summary_cubit.dart';
import 'flashcards_tab.dart';
import 'quiz_tab.dart';
import 'study_tab_bar.dart';
import 'summary_tab.dart';

/// Study hub: note title and the Summary, Quiz and Flashcards tabs (AC1).
/// Nothing is generated until the user taps a *Generate* button.
class StudyHubView extends StatelessWidget {
  const StudyHubView({
    required this.subjectId,
    required this.noteId,
    super.key,
  });

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study')),
      body: BlocConsumer<StudyHubCubit, StudyHubState>(
        listenWhen: (previous, current) =>
            current.status == StudyHubStatus.success &&
            previous.note != current.note,
        // A saved summary shows at once, without calling AI (AC4).
        listener: (context, state) =>
            context.read<SummaryCubit>().showSaved(state.note!),
        builder: (context, state) => switch (state.status) {
          StudyHubStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          StudyHubStatus.failure => ErrorRetryView(
            message: state.errorMessage ?? '',
            onRetry: () => context.read<StudyHubCubit>().load(
              subjectId: subjectId,
              noteId: noteId,
            ),
          ),
          StudyHubStatus.success => _Tabs(note: state.note!),
        },
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Text(
              note.title,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: StudyTabBar(),
          ),
          Expanded(
            child: TabBarView(
              // Horizontal swipes belong to the flashcards: tabs change by tap.
              physics: const NeverScrollableScrollPhysics(),
              children: [
                SummaryTab(note: note),
                QuizTab(note: note),
                FlashcardsTab(note: note),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
