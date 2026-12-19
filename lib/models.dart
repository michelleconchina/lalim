import 'package:flutter/material.dart';

enum PlayMode {
  couples('Couples', Icons.favorite_border, false),
  barkada('Barkada', Icons.groups_outlined, false),
  family('Family', Icons.home_outlined, false),
  work('Work pack', Icons.work_outline, true);

  const PlayMode(this.label, this.icon, this.locked);
  final String label;
  final IconData icon;
  final bool locked;
}

class Level {
  const Level({
    required this.number,
    required this.title,
    required this.background,
    required this.foreground,
  });

  final int number;
  final String title;
  final Color background;
  final Color foreground;

  String get label => 'Level $number';
}

const levels = <Level>[
  Level(
    number: 1,
    title: 'Ice breakers',
    background: Color(0xFFFAEEDA),
    foreground: Color(0xFF633806),
  ),
  Level(
    number: 2,
    title: 'Confessions',
    background: Color(0xFFEEEDFE),
    foreground: Color(0xFF3C3489),
  ),
  Level(
    number: 3,
    title: 'Getting deep',
    background: Color(0xFF2C2C2C),
    foreground: Color(0xFFEFEFEF),
  ),
];

Level levelByNumber(int number) => levels.firstWhere((l) => l.number == number);

const wildcardBackground = Color(0xFFFAECE7);
const wildcardForeground = Color(0xFF712B13);

class GameCard {
  const GameCard({
    required this.id,
    required this.level,
    required this.text,
    this.modes,
  });

  final String id;
  final int level;
  final String text;

  /// Null means the card fits every mode.
  final Set<PlayMode>? modes;

  bool fits(PlayMode mode) => modes == null || modes!.contains(mode);

  factory GameCard.fromJson(Map<String, dynamic> json) {
    final rawModes = json['modes'] as List<dynamic>?;
    return GameCard(
      id: json['id'] as String,
      level: json['level'] as int,
      text: json['text'] as String,
      modes: rawModes
          ?.map((m) => PlayMode.values.byName(m as String))
          .toSet(),
    );
  }
}

class Wildcard {
  const Wildcard({required this.id, required this.text});

  final String id;
  final String text;

  factory Wildcard.fromJson(Map<String, dynamic> json) =>
      Wildcard(id: json['id'] as String, text: json['text'] as String);
}

class Deck {
  const Deck({required this.cards, required this.wildcards});

  final List<GameCard> cards;
  final List<Wildcard> wildcards;

  factory Deck.fromJson(Map<String, dynamic> json) => Deck(
        cards: (json['cards'] as List<dynamic>)
            .map((c) => GameCard.fromJson(c as Map<String, dynamic>))
            .toList(),
        wildcards: (json['wildcards'] as List<dynamic>? ?? const [])
            .map((w) => Wildcard.fromJson(w as Map<String, dynamic>))
            .toList(),
      );

  List<GameCard> forLevel(int level, PlayMode mode) =>
      cards.where((c) => c.level == level && c.fits(mode)).toList();

  GameCard? byId(String id) {
    for (final card in cards) {
      if (card.id == id) {
        return card;
      }
    }
    return null;
  }
}
