import 'package:equatable/equatable.dart';

/// A course or topic that owns notes.
class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  final String id;
  final String name;

  /// ARGB color picked from [SubjectRules.palette] at creation. Subjects
  /// created with an earlier palette keep their stored value.
  final int colorValue;

  /// `null` for a moment after creation, until the server sets the time.
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, name, colorValue, createdAt];
}
