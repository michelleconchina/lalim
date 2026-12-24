<!-- tara-schema: 1 -->
# Learnings
<!-- One line per lesson: - YYYY-MM-DD · [area] · lesson · evidence: <test / command / commit> -->
<!-- Added by /tara:test and /tara:learn after verification. No entry without evidence. Prune with /tara:learn --prune. -->
- 2026-12-19 · [testing] · In a ListView, scrollUntilVisible stops as soon as the item is built in the cache area, even if it's still off screen; call ensureVisible + pumpAndSettle after it before hitTestable or tap · evidence: test/large_text_test.dart "mode select fits at 2x text on 320x568" (failed with 0 hit-testable widgets until both calls were used)
- 2026-12-19 · [a11y] · The play card must be one Semantics node (excludeSemantics plus its own onTap) labelled in both states, with the question text as the face-up label; otherwise labeledTapTargetGuideline fails on the face-up card · evidence: test/semantics_test.dart "play screen meets tap target and label guidelines"
- 2026-12-19 · [tooling] · lib/models.dart and test/deck_test.dart are not formatted to the current dart format, so run dart format only on the files you edited, not on lib/ or test/ · evidence: git diff after running dart format on lib/ and test/ during the large-text plan (formatting-only changes, reverted)
