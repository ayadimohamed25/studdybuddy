import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../domain/entities/subject.dart';
import '../cubit/subjects_cubit.dart';
import '../cubit/subjects_state.dart';
import 'subject_dialogs.dart';
import 'subject_form_sheet.dart';
import 'subject_tile.dart';

class SubjectsView extends StatelessWidget {
  const SubjectsView({super.key});

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await SubjectFormSheet.show(context);
    if (result == null) return;
    await cubit.create(name: result.name, colorValue: result.colorValue);
  }

  Future<void> _rename(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final name = await askNewSubjectName(context, subject);
    if (name == null) return;
    await cubit.rename(subjectId: subject.id, name: name);
  }

  Future<void> _delete(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final count = await cubit.countNotes(subject.id);
    if (count == null || !context.mounted) return;
    final confirmed = await confirmSubjectDelete(
      context,
      name: subject.name,
      noteCount: count,
    );
    if (confirmed) await cubit.delete(subject.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SubjectsCubit, SubjectsState>(
      listenWhen: (previous, current) =>
          current.actionError != null &&
          previous.actionError != current.actionError,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.actionError!))),
      builder: (context, state) {
        final showFab = state.status == SubjectsStatus.success;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Subjects'),
            actions: [
              IconButton(
                tooltip: 'Profile',
                icon: const Icon(Icons.account_circle_outlined),
                onPressed: () => context.push(AppRoutes.profile),
              ),
            ],
          ),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  onPressed: () => _create(context),
                  icon: const Icon(Icons.add),
                  label: const Text('New subject'),
                )
              : null,
          body: switch (state.status) {
            SubjectsStatus.initial || SubjectsStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            SubjectsStatus.failure => ErrorRetryView(
              message: state.errorMessage ?? '',
              onRetry: context.read<SubjectsCubit>().load,
            ),
            SubjectsStatus.success when state.subjects.isEmpty =>
              EmptyStateView(
                icon: Icons.menu_book_outlined,
                title: 'No subjects yet',
                message:
                    'Create a subject for each course, then add your notes '
                    'to it.',
                actionLabel: 'Create your first subject',
                onAction: () => _create(context),
              ),
            SubjectsStatus.success => ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: state.subjects.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final subject = state.subjects[index];
                return SubjectTile(
                  subject: subject,
                  onTap: () => context.push(AppRoutes.subject(subject.id)),
                  onRename: () => _rename(context, subject),
                  onDelete: () => _delete(context, subject),
                );
              },
            ),
          },
        );
      },
    );
  }
}
