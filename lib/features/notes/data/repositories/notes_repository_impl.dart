import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/firestore_failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _notes(String subjectId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AuthFailure('You are signed out. Sign in again.');
    }
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('subjects')
        .doc(subjectId)
        .collection('notes');
  }

  @override
  Stream<List<Note>> watchNotes(String subjectId) {
    try {
      return _notes(subjectId)
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                NoteModel.fromMap(doc.id, subjectId, doc.data()).toEntity(),
            ],
          )
          .transform(
            StreamTransformer.fromHandlers(
              handleError: (error, stackTrace, sink) =>
                  sink.addError(failureFromFirestore(error), stackTrace),
            ),
          );
    } catch (error) {
      return Stream.error(failureFromFirestore(error));
    }
  }

  @override
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      // Right after a save, `updatedAt` is still a pending server timestamp.
      // Estimating it (local clock) keeps "note changed since this summary"
      // (F3 AC5) correct instead of reading it as null.
      final snapshot = await _notes(subjectId)
          .doc(noteId)
          .get(
            const GetOptions(
              serverTimestampBehavior: ServerTimestampBehavior.estimate,
            ),
          );
      final data = snapshot.data();
      if (data == null) throw const NotFoundFailure('This note was deleted');
      return NoteModel.fromMap(snapshot.id, subjectId, data).toEntity();
    } catch (error) {
      throw failureFromFirestore(error);
    }
  }

  @override
  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    try {
      _queue(
        _notes(
          subjectId,
        ).doc().set(NoteModel.createMap(title: title, content: content)),
      );
    } catch (error) {
      throw failureFromFirestore(error);
    }
  }

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    try {
      _queue(
        _notes(subjectId)
            .doc(noteId)
            .update(NoteModel.updateMap(title: title, content: content)),
      );
    } catch (error) {
      throw failureFromFirestore(error);
    }
  }

  @override
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      _queue(_notes(subjectId).doc(noteId).delete());
    } catch (error) {
      throw failureFromFirestore(error);
    }
  }

  @override
  Future<void> updateSummary({
    required String noteId,
    required String subjectId,
    required String summary,
  }) async {
    try {
      _queue(
        _notes(subjectId).doc(noteId).update(NoteModel.summaryMap(summary)),
      );
    } catch (error) {
      throw failureFromFirestore(error);
    }
  }

  /// Writes are not awaited: offline, Firestore queues them and their future
  /// only completes once the server confirms. Queued writes show no error.
  void _queue(Future<void> write) => unawaited(write.catchError((Object _) {}));
}
