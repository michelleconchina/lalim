# Your own questions and AI-made questions
Status: proposed (not started)

## Goal
- **Your own questions ("self input"):** players can write their own cards, pick a level and who they're for, and play them in a round next to the built-in deck.
- **AI questions:** players type a theme ("first trip together", "Noche Buena", "new job") and get a short set of fresh questions for the level and mode they're playing. They keep the ones they like as their own cards.

Your own questions work offline and need nothing new. AI questions are the first feature that needs the internet and a small server, so they come second and stay optional: the game still works fully without them.

## Context
- `lib/models.dart`: `GameCard` (`id`, `level`, `text`, `modes`), `Deck.forLevel(level, mode)`. Every card today comes from `assets/decks/core.json`.
- `lib/app_state.dart`: `AppState` loads the deck at startup and keeps mode, completed levels and saved card IDs in `shared_preferences`. `savedCards` looks IDs up in the built-in deck, so a card that isn't in it can't be saved yet.
- `lib/screens/play_screen.dart`: a round is 12 cards from `deck.forLevel(...)`, plus wildcards.
- `docs/tara-knowledge/project.md`: "Local persistence only, no backend". AI questions change that rule, so it needs your OK (see Decisions).

## Phases
- [ ] **Phase 1: write your own questions (offline)**
  - Files: `lib/models.dart` (a card can be built-in or yours: IDs for your cards start with `my-`), `lib/app_state.dart` (`myCards` stored as JSON in `shared_preferences`; add, edit, delete; `deck.forLevel` results include your cards), new `lib/screens/my_cards_screen.dart` (list by level, with an add button), new `lib/screens/edit_card_screen.dart` (text box up to 200 characters, level picker, "for" chips: everyone, couples, barkada, family), a "My cards" entry on the level list, `test/my_cards_test.dart` (new)
  - In a round: your cards are shuffled in with the built-in ones. A small "Yours" tag shows on the card face.
  - Acceptance: you can add a Level 1 couples card, see it in a Couples Level 1 round, edit it, delete it, and it's still there after restarting the app. Saving (heart) works on your cards too. A bad saved value resets only your cards, like the other saved settings. `flutter analyze` and `flutter test` pass.
- [ ] **Phase 2: a small server for AI (no app changes yet)**
  - Why a server: the AI service needs a secret API key. A key inside the app can be pulled out of it and used to run up your bill, so the app talks to your server and only the server holds the key.
  - What it does: one endpoint, `POST /questions`, with `level`, `mode`, `language` (English or Taglish), `theme` (optional, up to 80 characters) and `count` (up to 12). It returns a list of questions.
  - AI call: Claude Opus 5.6 (`claude-opus-5-6`) through Anthropic's official SDK, at low or medium effort. The answer is forced into a fixed JSON shape (structured outputs), so the app always gets a clean list. The system prompt carries the level descriptions, Lalim's tone ("warm and kind, a touch of humor only where it fits") and a few cards from `core.json` as examples. Server-side fallbacks are on, so a request the model declines can be retried on another model automatically.
  - Limits: a per-device daily cap (for example 10 requests), a size cap on every field, and a global monthly spend cap set in the Anthropic Console.
  - Files: new `server/` folder (code, tests, deploy config). Language and host depend on the decision below.
  - Acceptance: a test call for each level and mode returns 1–12 questions in the expected shape. Over-limit, too-long themes and empty or declined AI answers come back as clear errors, not crashes. The key isn't in the repo or the app.
- [ ] **Phase 3: "Make questions with AI" in the app**
  - Files: new `lib/services/ai_questions.dart` (calls the server with `http`; timeouts and friendly errors), new `lib/screens/ai_questions_screen.dart`, an entry on the "My cards" screen, `test/ai_questions_test.dart` (fake server, no real AI calls in tests)
  - Flow: pick level and mode (prefilled from the current game), type an optional theme, pick English or Taglish, tap **Make questions**. While it waits, show a short loading state. The results show as a list where each question has **Keep** and **Skip**. Kept questions become your own cards (Phase 1), so they stay offline after that.
  - Offline or error: "Can't reach the question maker right now. Your cards still work offline." The rest of the app is unaffected.
  - The UAT app talks to a UAT server and the prod app to the prod server, so testing never touches real users' limits.
  - Acceptance: with a fake server, keep 3 of 6 questions and see the 3 in My cards and in a round. Offline, timeout and over-limit each show their message. `flutter analyze` and `flutter test` pass.
- [ ] **Phase 4: safety, privacy and store readiness**
  - Content: the system prompt rules out sexual, hateful and harassing content and anything that targets someone in the room. Level 3 stays deep but not explicit. The server rejects themes that hit a short blocklist. Every AI card in the keep list has a **Report** option that logs the text (no personal info) for you to review.
  - Privacy: the theme text goes to your server and to Anthropic. Claude Opus 5.6 needs Anthropic's 30-day data retention, so the privacy policy has to say that themes are kept up to 30 days. Players are told not to type real names or private details in the theme. Nothing else (saved cards, progress) leaves the phone.
  - Store: Apple and Google both ask about AI-made content. Note it in the review notes, keep the age rating in line with Level 3, and keep a way to report content.
  - Acceptance: privacy policy and store notes updated. A list of 20 tricky themes, run by hand, gives no question that breaks the content rules.

## Cost and speed (estimate)
- One request of 12 questions is about 1,500 tokens in and about 1,000 out, including the model's thinking at low effort. At Opus 5.6 prices ($4 in, $20 out per million tokens), that's about **3 US cents per request**. 1,000 requests a month costs about $30. The per-device cap and the monthly spend cap keep it predictable.
- Expect about 5–15 seconds per request, so the app shows a loading state rather than a spinner with no context.
- Changing the model to save money is your call. Measure question quality before and after, because cheaper models write blander questions.

## Risks
- **It's the app's first online feature.** The game stays fully offline, and AI is a separate screen, so a server outage only affects that screen.
- **The model might write a question that's off-tone or not okay.** Mitigations: the content rules, the keep/skip step (nothing reaches a round unless a player keeps it) and the Report option.
- **People can abuse the server** (spam, long themes, scripts). Mitigations: per-device caps, field limits and the Console spend cap. A device ID can be reset, so the spend cap is the real backstop.
- **Taglish quality** needs a human check by a native speaker before launch.
- **Store review** can be slower for apps with AI content.

## Decisions
- **Confirm:** it's okay to add a server and the internet for this one feature. That changes the "no backend" rule in `project.md`.
- **Confirm:** which host runs the server. Options include Cloudflare Workers, Firebase Cloud Functions and Vercel. All have a free tier that fits this. The language follows the host (TypeScript fits all three).
- **Confirm:** is AI free for everyone, or part of a paid pack? `SUMMARY.md` already plans paid packs through RevenueCat.
- **Confirm:** the daily cap per device (proposed: 10 requests a day).
- Your own cards and kept AI cards live only on the phone, with no accounts. Deleting the app deletes them. Backup or sharing between phones is out of scope.
- Built in this order: Phase 1 is useful on its own and ships first, even if AI waits.
- Out of scope for now: AI follow-up questions after someone answers, AI reading answers aloud, sharing decks between players.
