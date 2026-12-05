import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/firestore_failure.dart';
import '../../domain/entities/subject.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../models/subject_model.dart';

class SubjectsRepositoryImpl implements SubjectsRepository {
  SubjectsRepositoryImpl(this._auth, this._firestore);

  /// Firestore's limit of writes per batch.
  static const int _batchSize = 500;

  /// How long a delete waits for the server before giving up.
  static const Duration _serverTimeout = Duration(seconds: 15);

  static const String offlineDeleteMessage = 'Go online to delete a subject';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _subjects {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AuthFailure('You are signed out. Sign in again.');
    }
    return _firestore.collection('users').doc(uid).collection('subjects');
  }

  @override
  Stream<List<Subject>> watchSubjects() {
    try {
      return _subjects
          .orderBy('createdAt')
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                SubjectModel.fromMap(doc.id, doc.data()).toEntity(),
            ],
          )
          .transform(_mapErrors());
    } catch (error) {
      return Stream.error(failureFromFirestore(error));
    }
  }

  @override
  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) async {
    try {
      final doc = _subjects.doc();
      final model = SubjectModel(
        id: doc.id,
        name: name,
        colorValue: colorValue,
      );
      _queue(doc.set(model.toCreateMap()));
    } catch (error) {
      throw failureFromFirestore(error);
    }
  }

  @override
  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    try {
      _queue(_subjects.doc(subjectId).update({'name': name}));
    } catch (error) {
      throw failureFromFirestore(error);
    }
  }

  /// Deletes the subject and all its notes. Needs a connection: the notes are
  /// read from the server (the cache may miss some, which would be left
  /// behind), and the subject is deleted only once every note batch is done.
  @override
  Future<void> deleteSubject(String subjectId) async {
    try {
      final subject = _subjects.doc(subjectId);
      final notes = (await _online(
        subject
            .collection('notes')
            .get(const GetOptions(source: Source.server)),
      )).docs;
      // The client SDK doesn't cascade: delete the notes first, in batches.
      for (var start = 0; start < notes.length; start += _batchSize) {
        final batch = _firestore.batch();
        for (final note in notes.skip(start).take(_batchSize)) {
          batch.delete(note.reference);
        }
        await _online(batch.commit());
      }
      await _online(subject.delete());
    } catch (error) {
      throw failureFromFirestore(error);
    }
  }

  /// Waits for a server round trip. Offline (or no answer in time) it throws
  /// [NetworkFailure] with [offlineDeleteMessage].
  Future<T> _online<T>(Future<T> request) async {
    try {
      return await request.timeout(_serverTimeout);
    } on TimeoutException {
      throw const NetworkFailure(offlineDeleteMessage);
    } on FirebaseException catch (error) {
      if (error.code == 'unavailable') {
        throw const NetworkFailure(offlineDeleteMessage);
      }
      rethrow;
    }
  }

  @override
  Future<int> countNotes(String subjectId) async {
    try {
      // A plain read (not count()) so it also works offline from the cache.
      final notes = await _subjects.doc(subjectId).collection('notes').get();
      return notes.size;
    } catch (error) {
      throw failureFromFirestore(error);
    }
  }

  /// Writes are not awaited: offline, Firestore queues them and their future
  /// only completes once the server confirms. Queued writes show no error.
  void _queue(Future<void> write) => unawaited(write.catchError((Object _) {}));

  StreamTransformer<T, T> _mapErrors<T>() => StreamTransformer.fromHandlers(
    handleError: (error, stackTrace, sink) =>
        sink.addError(failureFromFirestore(error), stackTrace),
  );
}
