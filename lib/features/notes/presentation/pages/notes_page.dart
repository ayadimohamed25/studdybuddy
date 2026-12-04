import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../cubit/notes_cubit.dart';
import '../widgets/notes_view.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({required this.subjectId, super.key});

  final String subjectId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotesCubit>()..load(subjectId),
      child: NotesView(subjectId: subjectId),
    );
  }
}
