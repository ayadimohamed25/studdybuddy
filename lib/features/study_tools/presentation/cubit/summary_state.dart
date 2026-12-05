import 'package:equatable/equatable.dart';

enum SummaryStatus { initial, loading, success, failure }

class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.initial,
    this.summary,
    this.generatedAt,
    this.isStale = false,
    this.errorMessage,
  });

  final SummaryStatus status;

  /// One bullet point per line.
  final String? summary;
  final DateTime? generatedAt;

  /// The note changed since this summary (F3 AC5).
  final bool isStale;
  final String? errorMessage;

  /// A summary is available to show (new, saved, or kept after a failure).
  bool get hasSummary => summary != null && summary!.trim().isNotEmpty;

  List<String> get bullets => [
    for (final line in (summary ?? '').split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  @override
  List<Object?> get props => [
    status,
    summary,
    generatedAt,
    isStale,
    errorMessage,
  ];
}
