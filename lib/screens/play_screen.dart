import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets/card_face.dart';
import '../widgets/flip_card.dart';
import '../widgets/level_pill.dart';
import 'level_complete_screen.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.level});

  final Level level;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

/// What's on the table right now: a question card or a wildcard.
class _Item {
  const _Item({
    required this.id,
    required this.text,
    this.card,
    this.wildcard,
  });

  final String id;
  final String text;
  final GameCard? card;
  final Wildcard? wildcard;

  bool get isWildcard => card == null;
}

class _PlayScreenState extends State<PlayScreen> {
  static const _roundSize = 12;
  static const _wildcardChance = 0.35;

  final _random = Random();
  late final AppState _state;
  late final List<GameCard> _queue;
  late final List<Wildcard> _wildcards;
  late final int _total;

  _Item? _current;
  bool _flipped = false;
  int _shown = 0;
  int _sinceWildcard = 0;
  int _savedThisRound = 0;
  int _draws = 0;

  /// The card before [_current], kept for a one-step undo.
  _Item? _previous;
  int _previousSinceWildcard = 0;

  @override
  void initState() {
    super.initState();
    _state = AppScope.read(context);
    _queue = _state.deck.forLevel(widget.level.number, _state.mode)
      ..shuffle(_random);
    _wildcards = [..._state.deck.wildcards]..shuffle(_random);
    _total = min(_roundSize, _queue.length);
    if (_total > 0) {
      _current = _draw();
    }
  }

  _Item _draw() {
    _draws++;
    final wildcardDue = _wildcards.isNotEmpty &&
        _shown >= 3 &&
        _sinceWildcard >= 4 &&
        _random.nextDouble() < _wildcardChance;
    if (wildcardDue) {
      _sinceWildcard = 0;
      final w = _wildcards.removeLast();
      return _Item(id: w.id, text: w.text, wildcard: w);
    }
    _sinceWildcard++;
    _shown++;
    final card = _queue.removeLast();
    return _Item(id: card.id, text: card.text, card: card);
  }

  void _flip() {
    HapticFeedback.lightImpact();
    setState(() => _flipped = !_flipped);
  }

  /// Deals the next card. The Next button passes [faceUp] so the next
  /// question shows straight away; a swipe deals it face down.
  void _advance({bool faceUp = false}) {
    HapticFeedback.selectionClick();
    if (_shown >= _total || _queue.isEmpty) {
      _finish();
      return;
    }
    setState(() {
      _previous = _current;
      _previousSinceWildcard = _sinceWildcard;
      _current = _draw();
      _flipped = faceUp;
    });
  }

  /// Brings back the previous card face up and returns the current one to
  /// its pile, so it comes up next again.
  void _undo() {
    final previous = _previous;
    final current = _current;
    if (previous == null || current == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (current.card case final card?) {
        _queue.add(card);
        _shown--;
      } else if (current.wildcard case final wildcard?) {
        _wildcards.add(wildcard);
      }
      _sinceWildcard = _previousSinceWildcard;
      _current = previous;
      _previous = null;
      _flipped = true;
      _draws++; // new keys, so the card shows face up without animating
    });
  }

  void _finish() {
    _state.completeLevel(widget.level.number);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LevelCompleteScreen(
          level: widget.level,
          cardsPlayed: _shown,
          saved: _savedThisRound,
        ),
      ),
    );
  }

  void _toggleSave(String id) {
    HapticFeedback.lightImpact();
    final nowSaved = _state.toggleSaved(id);
    setState(() => _savedThisRound += nowSaved ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    final level = widget.level;
    final current = _current;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: LevelPill(
          label: '${level.label} · ${level.title}',
          background: level.background,
          foreground: level.foreground,
        ),
        actions: [
          IconButton(
            tooltip: 'Previous card',
            icon: const Icon(Icons.undo),
            onPressed: _previous == null ? null : _undo,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(child: Text('$_shown / $_total')),
          ),
        ],
      ),
      body: SafeArea(
        child: current == null
            ? const Center(child: Text('No cards for this mode yet.'))
            : Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  children: [
                    Expanded(child: _buildCard(current)),
                    const SizedBox(height: 16),
                    _buildFooter(current),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCard(_Item item) {
    return Dismissible(
      key: ValueKey('card-$_draws'),
      confirmDismiss: (_) async {
        if (!_flipped) {
          _flip();
          return false;
        }
        return true;
      },
      onDismissed: (_) => _advance(),
      // One labelled node for screen readers: face down it names the card,
      // face up it reads the question. Either way a tap flips it.
      child: Semantics(
        container: true,
        button: true,
        label: _flipped
            ? (item.isWildcard ? 'Wildcard: ${item.text}' : item.text)
            : (item.isWildcard
                ? 'Wildcard card'
                : '${widget.level.label} card'),
        onTapHint: _flipped ? 'flip back' : 'flip',
        onTap: _flip,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: _flip,
          child: FlipCard(
            key: ValueKey('flip-$_draws'),
            flipped: _flipped,
            front: item.isWildcard ? _wildcardFront() : _levelFront(),
            back: item.isWildcard ? _wildcardBack(item) : _questionBack(item),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(_Item item) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 14);
    // read, not of: a notify from completeLevel (inside onDismissed) must not
    // rebuild the dismissed card. _toggleSave calls setState to refresh this.
    final saved = AppScope.read(context).isSaved(item.id);
    // Face up: Save (left) and Next (right). OverflowBar stacks them,
    // right-aligned, when very large text doesn't fit them on one line.
    final Widget content = _flipped
        ? SizedBox(
            width: double.infinity,
            child: OverflowBar(
              alignment: item.isWildcard
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                if (!item.isWildcard)
                  TextButton.icon(
                    onPressed: () => _toggleSave(item.id),
                    icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
                    label: Text(saved ? 'Saved' : 'Save'),
                  ),
                TextButton.icon(
                  onPressed: () => _advance(faceUp: true),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('Next'),
                ),
              ],
            ),
          )
        : Row(
            children: [
              Expanded(
                child: Text(
                  'Tap to flip',
                  style: muted,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.touch_app_outlined,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ],
          );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: content,
    );
  }

  Widget _levelFront() {
    final level = widget.level;
    return CardFace(
      background: level.background,
      foreground: level.foreground,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(level.label, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 6),
          Text(
            level.title,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _questionBack(_Item item) {
    final scheme = Theme.of(context).colorScheme;
    return CardFace(
      background: scheme.surface,
      foreground: scheme.onSurface,
      border: scheme.outlineVariant,
      child: Text(
        item.text,
        style: const TextStyle(
          fontSize: 24,
          height: 1.35,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _wildcardFront() {
    return const CardFace(
      background: wildcardBackground,
      foreground: wildcardForeground,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome_outlined,
              color: wildcardForeground, size: 32),
          SizedBox(height: 10),
          Text(
            'Wildcard',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _wildcardBack(_Item item) {
    return CardFace(
      background: wildcardBackground,
      foreground: wildcardForeground,
      child: Text(
        item.text,
        style: const TextStyle(
          fontSize: 22,
          height: 1.35,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
