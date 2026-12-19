# Large text and screen-reader fixes
Status: done
## Context
- `lib/screens/play_screen.dart`: card faces are helper methods (`_face`, `_questionBack`, …) that centre fixed 22–28 pt text in a non-scrolling `Expanded`; the footer is `SizedBox(height: 48)` with an inflexible Row; swiping (`Dismissible`) is the only way to reach the next card.
- `lib/screens/mode_select_screen.dart` and `lib/screens/level_complete_screen.dart`: plain `Column`s that cannot scroll, so they overflow on small phones at large text. `level_select_screen.dart` already uses a `ListView`, so only its semantics need work.
- `_LevelTile` (`level_select_screen.dart`) and `_ModeTile` (`mode_select_screen.dart`) show locked, completed and selected state only through opacity, colour and unlabelled icons.
- `lib/widgets/level_pill.dart`: the AppBar title text has no `maxLines` or ellipsis.
- Tests: `test/widget_test.dart` shows the pattern (mock `SharedPreferences`, `tester.runAsync(state.load)`, pump `LalimApp`). There are no accessibility tests yet.
- Learnings applied: none relevant (`learnings.md` is empty).
## Phases
- [x] Phase 1: screens scroll instead of overflowing at large text
  - Files: `test/helpers/pump_app.dart` (new: loads `AppState`, wraps the widget in `AppScope` + `MaterialApp`, sets surface size and text scale), `lib/screens/mode_select_screen.dart` (`Column` → `ListView`), `lib/screens/level_complete_screen.dart` (`LayoutBuilder` + `SingleChildScrollView` + `ConstrainedBox(minHeight)`, still centred), `test/large_text_test.dart` (new)
  - Acceptance: tests `mode select fits at 2x text on 320x568` and `level complete buttons reachable at 2x text` pass with no overflow exceptions (`tester.takeException()` is null, and "Take a break" can be scrolled into view and tapped). `flutter analyze` and `flutter test` pass.
  - Done: 2026-12-19 · evidence: `flutter analyze` clean, `flutter test` 8 passed (both new tests failed before the fix with 512 px / 106 px overflow)
- [x] Phase 2: the play screen handles large text
  - Files: `lib/widgets/card_face.dart` (new `CardFace` widget extracted from `_face`; its content scrolls vertically when too tall), `lib/screens/play_screen.dart` (use `CardFace`; footer becomes `ConstrainedBox(minHeight: 48)` with the hint in `Flexible` + ellipsis), `lib/widgets/level_pill.dart` (`maxLines: 1`, ellipsis), `test/large_text_test.dart`
  - Acceptance: tests `card face scrolls a long question at 2x text`, `play footer has no overflow at 2x text` and `level pill stays one line at 2x text` pass. `flutter analyze` and `flutter test` pass.
  - Done: 2026-12-19 · evidence: `flutter analyze` clean, `flutter test` 11 passed (includes a swipe-still-works check on the scrollable face)
- [x] Phase 3: screen-reader and switch users can play a full round
  - Files: `lib/screens/play_screen.dart` (once the card is flipped, a visible "Next" `TextButton` calling `_advance()` replaces the "Swipe for next" hint; the card gets a `Semantics` label such as "Level 1 card, double tap to flip" on the front and the question text on the back), `test/semantics_test.dart` (new)
  - Acceptance: test `next button advances without swiping` passes (tap card → tap "Next" → counter shows `2 / 12`). Test `play screen meets tap target and label guidelines` passes with `labeledTapTargetGuideline` and `androidTapTargetGuideline`. `flutter test` passes.
  - Done: 2026-12-19 · evidence: `flutter analyze` clean, `flutter test` 13 passed (both new tests failed before the change)
- [x] Phase 4: level and mode tiles announce their state
  - Files: `lib/screens/level_select_screen.dart` (`_LevelTile` in `Semantics(button: true, label: '<label>, <title>, <n> cards, locked|completed')`), `lib/screens/mode_select_screen.dart` (`_ModeTile` in `Semantics(button: true, selected: …, hint: 'Coming soon')` for locked modes), `test/semantics_test.dart`
  - Acceptance: tests `locked level is announced as locked`, `completed level is announced as completed` and `selected mode is marked selected` pass (`find.bySemanticsLabel` / `SemanticsFlag.isSelected`). Both screens pass `labeledTapTargetGuideline` and `androidTapTargetGuideline`. `flutter analyze` and `flutter test` pass.
  - Done: 2026-12-19 · evidence: `flutter analyze` clean, `flutter test` 16 passed (all 3 new tests failed before the change)
## Risks
- A vertical scroll inside the horizontal `Dismissible` and the tap-to-flip `GestureDetector`: the axes differ, so it should work, but a Phase 2 test must confirm that swipe and tap still behave.
- The back face is drawn mirrored inside `FlipCard`'s transform. Scrolling and semantics should still work, but check them on a real device.
- Running `textContrastGuideline` may flag the level colours (for example the Level 3 card in dark mode, already noted in `SUMMARY.md`). Contrast is not in scope; any failures will be recorded, not fixed here.
- Extracting `CardFace` touches the most complex screen. Phase 2 keeps the behaviour identical apart from scrolling.
## Decisions
- No new packages. Only Flutter's built-in `Semantics`, `LayoutBuilder` and the test guidelines.
- **Confirm:** when the card is flipped, the "Swipe for next" hint becomes a "Next" button. Swiping still works. The front keeps its "Tap to flip" hint, because tapping the card already works with screen readers.
- A visible button instead of a hidden custom semantics action, so switch-access and motor-impaired users benefit too.
- Tests use a 320x568 logical surface at 2x text scale as the worst case.
- Out of scope (separate items): the reset-progress confirmation, the saved-count bug, undo when removing a saved card, the P3 perf items, and contrast.
- Phase 3: the card is one labelled semantics node in both states (face up its label is the question text), because the tap-target guideline flagged the face-up card as tappable but unlabelled.
- Phase 3: the face-up footer (Save + Next) is a `Wrap`, not a `Row`. At 2x text on 320 pt the Row overflowed by 4.8 px; the Wrap moves Next to a second line instead of truncating the labels.
- Phase 4: tests use `isSemantics` (`containsSemantics` is deprecated in Flutter 3.41).
