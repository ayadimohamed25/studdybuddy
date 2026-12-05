import 'package:equatable/equatable.dart';

import '../../domain/entities/flashcard.dart';

enum FlashcardsStatus { initial, loading, success, failure }

class FlashcardsState extends Equatable {
  const FlashcardsState({
    this.status = FlashcardsStatus.initial,
    this.cards = const [],
    this.index = 0,
    this.isFlipped = false,
    this.errorMessage,
  });

  final FlashcardsStatus status;
  final List<Flashcard> cards;
  final int index;

  /// Showing the back of the current card.
  final bool isFlipped;
  final String? errorMessage;

  Flashcard get currentCard => cards[index];

  bool get hasPrevious => index > 0;

  bool get hasNext => index < cards.length - 1;

  FlashcardsState copyWith({int? index, bool? isFlipped}) => FlashcardsState(
    status: status,
    cards: cards,
    index: index ?? this.index,
    isFlipped: isFlipped ?? this.isFlipped,
  );

  @override
  List<Object?> get props => [status, cards, index, isFlipped, errorMessage];
}
