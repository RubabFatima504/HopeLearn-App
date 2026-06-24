// lib/game/card_model.dart
//
// Pure-Dart data model for one card on the board.
// The `item` field carries both emoji and spoken name (Step 6 — name field).

import '../utils/constants.dart';

class CardModel {
  final int      index;   // position in the flat card list
  final GameItem item;    // emoji + spoken name
  final int      pairId;  // two cards share the same pairId

  bool isFaceUp  = false;
  bool isMatched = false;

  CardModel({
    required this.index,
    required this.item,
    required this.pairId,
  });

  String get emoji => item.emoji;
  String get name  => item.name;   // used by TTS (Step 5)

  bool get isInteractable => !isMatched && !isFaceUp;

  @override
  String toString() =>
      'Card[$index](${item.name}, pair:$pairId, '
      'up:$isFaceUp, matched:$isMatched)';
}
