# Lalim: project summary

**What it is:** an offline conversation card game in Flutter. Players work through three levels, Ice breakers, then Confessions, then Getting deep, and pass one phone around. All questions are original, with some Taglish ones. "Lalim" is Tagalog for "depth." The name is a placeholder until a store name check is done.

## Status

| Item | State |
|---|---|
| MVP code | `flutter analyze` clean and `flutter test` passing (Flutter 3.27.1). Not yet run on a device |
| Repo | Pushed to `main` |
| Platform folders | Missing. Run `flutter create .` locally |
| tara setup (`docs/tara-knowledge/`) | Proposed, not written yet |
| Review fixes | 5 open (see below) |

## What's built

- **Screens:** splash, choose who's playing (Couples, Barkada, Family, plus a locked Work pack), pick a level, play, level done, saved cards
- **Cards:** the first card flips with a 3D animation and haptics; after that each question shows straight away. Swipe, tap the right side or press Next for the next card; tap the left side to go back
- **Rounds:** 12 shuffled cards per round, filtered by mode
- **Wildcards:** random action cards between questions
- **Unlocking:** each level unlocks after the one before it
- **Storage:** progress, mode and saved cards are kept with `shared_preferences`. No accounts and no backend.
- **Content:** 60 cards and 8 wildcards, all in `assets/decks/core.json`
- **Tests:** checks on the deck (unique IDs, at least 12 cards per level in every mode)

## Run

```bash
flutter create . --platforms=ios,android --org com.yourname
flutter pub get && flutter test && flutter run
```

## Open review findings (/tara:review)

- **P2:** move the round and wildcard logic out of `PlayScreen` into a `GameSession` class, and add unit tests for it
- ~~**P2:** long questions overflow the card at large text sizes.~~ Fixed: `FitText` shrinks the text to fit, and scrolls if it still doesn't fit at 15 pt.
- **P2:** screen-reader users can't use the card. Add `Semantics` and a visible "Next" button.
- **P2:** "Reset progress" has no confirmation dialog
- **P3:** the saved count can go negative when a card saved in an earlier round is unsaved. Track saved IDs per round in a set.
- **P3:** in dark mode, the Level 3 card is hard to see against the background. Add a thin border.

## Plan

1. **Get it running (this week):** compile, fix errors, run `/tara:init`, apply the review fixes, and test on real phones
2. **Questions (1–2 weeks):** about 45 cards per level, play-test with friends, add a Tagalog/Taglish deck
3. **Polish (1 week):** icon, native splash, name check, sound, a stronger swipe animation, an "End game" button
4. **Launch (1–2 weeks):** TestFlight and Play closed testing, store listing, privacy policy, age rating (Level 3 is mature)
5. **Making money (after launch):** paid packs through RevenueCat at ₱99–149 each, marketing through TikTok, multiplayer with Supabase later
