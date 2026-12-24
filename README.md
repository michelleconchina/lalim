# Lalim

A conversation card game with three levels that get deeper as you go. Offline, with no accounts and no backend.

## Run

```bash
cd lalim
flutter create . --platforms=ios,android --org com.yourname   # adds ios/ and android/ only, keeps lib/
flutter pub get
flutter test
flutter run
```

## Flow

Splash → pick mode (Couples / Barkada / Family / Work pack, which is locked) → pick level → card loop → level complete → next level

- **Card loop:** the first card of a round starts face down; tap it to flip. After that each question shows straight away. Swipe, tap the right side of the card, or press Next to go to the next one. Tap the left side to go back to the previous card; going forward again returns to the cards already seen before drawing new ones.
- **Rounds:** 12 cards, shuffled, filtered by mode.
- **Wildcards:** after the 3rd card, with at least 4 cards between wildcards and a 35% chance each draw.
- **Unlocking:** a level unlocks once the one before it is done. Progress, mode, and saved cards are kept in `shared_preferences`.

## Structure

```
assets/decks/core.json      all content: cards (id, level, text, optional modes) + wildcards
lib/models.dart             PlayMode, Level (colors), GameCard, Wildcard, Deck
lib/app_state.dart          ChangeNotifier + InheritedNotifier (AppScope)
lib/widgets/flip_card.dart  3D Y-axis flip
lib/screens/                splash, mode select, level select, play, level complete, saved
test/deck_test.dart         content sanity checks
```

## Adding content

Add entries to `core.json`. A card with no `modes` fits every mode. The test makes sure every mode has at least 12 cards per level.

## Next steps

- App icon and native splash (`flutter_launcher_icons`, `flutter_native_splash`)
- Paid packs through RevenueCat. Put each pack in its own JSON and gate it in `Deck`
- Sound and a stronger swipe animation (rotate and fade)
- A Tagalog-only deck as a separate pack
