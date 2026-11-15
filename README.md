# tewahedo_ai

A Dart library for keeping a conversational assistant doctrinally correct in
Amharic and Ge'ez, according to the teaching of the Ethiopian Orthodox Tewahedo
Church.

Language models are fluent in Amharic but they are not catechised. Asked a
question of faith they reach for whatever is most common on the web, which for
Ethiopian Orthodox subjects is usually the teaching of some other confession.
Two answers in particular come back wrong almost every time:

- **"Does Christ intercede for us now?"** — He does not. Intercession is what
  the saints and the angels do *before* Him. Christ is the one to whom
  intercession is made; He is Judge and Mediator by His own blood, not a
  petitioner alongside the saints.
- **"Was St. Mary conceived without original sin?"** — She was conceived
  without ጥንተ አብሶ. The Church's own terms are not the Latin dogma, and an
  answer that borrows the Latin framing is wrong even when it sounds pious.

This library does not ask a model to be careful. It decides these questions in
code, before and after the model is involved.

## How a guard works

Each guard owns one subject and answers five questions about a piece of text:

| Member | Purpose |
| --- | --- |
| `promptRule` | The rule stated in plain language, for inclusion in a prompt |
| `isXQuestion(text)` | Is the user asking about this subject at all? |
| `answerFor(question)` | The Church's answer, written out — returned instead of generating one |
| `saysX(answer)` | Does a candidate answer assert the error? |
| `referenceFor(text)` | The scriptural and patristic ground for the answer |

`DoctrineGuard` fans the registered guards out over one text and gives the
caller four decisions: `fixedAnswerFor` (answer this from the Church, do not
generate), `contradicts` (what came back is wrong), `correctionFor` (say this
instead), and `promptRules` (the rules to state up front).

The order matters. A question that a guard recognises never reaches a model —
the Church's answer is returned verbatim. Anything that is generated is checked
on the way back, and a contradiction is replaced rather than appended to.

## Working in Amharic and Ge'ez

Matching Ethiopic text is the hard part of the whole library.

`AmharicNormalizer` folds the homophones a writer chooses freely between —
ሀ/ሃ/ኀ, ሰ/ሠ, አ/ዐ, ጸ/ፀ — so that one spelling of a question matches all of
them, with a bounded memo cache for repeated phrases.

`DoctrineText` holds the boundary machinery. Ethiopic has no word space in the
sense that `\b` assumes, so the guards use explicit start and end character
classes and build their patterns through `re()` and `prepare()` instead of each
writing its own regex and getting the edges subtly wrong.

Both guards distinguish a question *about* their subject from a question that
merely mentions it. "Do the saints intercede for us?" is sound teaching and
must not be corrected; only a claim about Christ interceding now is.

## Context budgeting

The same directory holds the pieces that decide what a model is told:

| Piece | Responsibility |
| --- | --- |
| `TokenBudgetManager` | Estimates tokens and trims a conversation to a ceiling, newest first |
| `PromptOptimizer` | Collapses and tidies what is about to be sent |
| `ContextSelector` | Picks how much history a turn needs; a topic shift resets it |
| `AiResponseCache` | Returns a previous answer to a repeated question |
| `InFlightRequestManager` | Collapses duplicate concurrent requests into one |
| `BibleLinkNormalizer` | Repairs malformed `bible://` references in generated text |
| `TextFormatter` | Normalises whitespace and punctuation for display |
| `IChatLocalDatabase` | The storage interface, so none of this depends on a database |

## Layout

```
lib/src/
  christ_intercession_guard.dart     christ_intercession_teaching.dart
  mary_purity_guard.dart             mary_purity_teaching.dart
  doctrine_guard.dart                doctrine_text.dart
  amharic_normalizer.dart            text_formatter.dart
  token_budget_manager.dart          prompt_optimizer.dart
  context_selector.dart              ai_response_cache.dart
  in_flight_request_manager.dart     bible_link_normalizer.dart
  i_chat_local_database.dart
  models/chat_message.dart           models/chat_session.dart
```

The library has no dependencies beyond Flutter and its test framework. It makes
no network calls, touches no files, and knows nothing about any particular
model, provider or backend — a caller supplies those.

## Tests

```sh
flutter pub get
flutter test
```

55 tests, covering both guards' positive and negative cases, the budget
arithmetic, the prompt optimiser and the reference repair.

## About

Written by Abraham Sisay. The doctrinal content is the teaching of the
Ethiopian Orthodox Tewahedo Church, not the author's opinion; errors in how it
is expressed here are the author's. See `LICENSE` — this is published to be
read, not reused.
