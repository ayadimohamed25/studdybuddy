import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/subject.dart';
import '../../domain/validation/subject_rules.dart';

/// Firestore shape of `users/{uid}/subjects/{subjectId}`:
/// name, colorValue, createdAt.
class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  factory SubjectModel.fromMap(String id, Map<String, dynamic> map) {
    return SubjectModel(
      id: id,
      name: map['name'] as String? ?? '',
      colorValue:
          (map['colorValue'] as num?)?.toInt() ?? SubjectRules.palette.first,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  final String id;
  final String name;
  final int colorValue;
  final DateTime? createdAt;

  /// Map written when the subject is created.
  Map<String, Object?> toCreateMap() => {
    'name': name,
    'colorValue': colorValue,
    'createdAt': FieldValue.serverTimestamp(),
  };

  Subject toEntity() =>
      Subject(id: id, name: name, colorValue: colorValue, createdAt: createdAt);
}
