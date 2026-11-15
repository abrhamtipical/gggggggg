# Architecture

## The shape of it

Two kinds of thing live here, and they meet at a single point.

**Doctrinal guards** answer, in code, a small set of questions a language model
reliably gets wrong. **Context pieces** decide how much of a conversation is
worth sending and tidy what comes back. A caller wires them around whatever it
uses to generate text; this library is deliberately ignorant of that part.

```
                       user's question
                              |
                      AmharicNormalizer          fold ሀ/ሃ/ኀ, ሰ/ሠ, አ/ዐ, ጸ/ፀ
                              |
                DoctrineGuard.fixedAnswerFor  --> answer from the Church, done
                              |  (no guard claims it)
                      AiResponseCache          --> previous answer, done
                              |
                  InFlightRequestManager       --> join an identical request
                              |
                      ContextSelector              how much history?
                              |
                      PromptOptimizer              tidy it
                              |
                     TokenBudgetManager            trim to the ceiling
                              |
                       [ generation ]              supplied by the caller
                              |
                 DoctrineGuard.contradicts    --> correctionFor, replace it
                              |
                     BibleLinkNormalizer           repair bible:// refs
                              |
                        TextFormatter              whitespace, punctuation
                              |
                           answer
```

Two properties are worth stating plainly:

1. A guarded question never reaches a generator. The Church's answer is
   returned as written, so there is nothing to drift.
2. A generated answer that contradicts a guard is **replaced**, not corrected
   in place or softened with a caveat. A correct paragraph following an
   incorrect one still taught the incorrect one.

## The guard contract

Five members, the same for every guard:

| Member | Returns | Used for |
| --- | --- | --- |
| `promptRule` | `String` | Stating the rule up front |
| `isXQuestion(text, {context})` | `bool` | Claiming a question |
| `answerFor(question)` | `String` | The fixed answer |
| `saysX(answer, {question})` | `bool` | Detecting the error |
| `referenceFor(text)` | `String?` | Scripture and the fathers |

`DoctrineGuard` holds the list and exposes `fixedAnswerFor`, `contradicts`,
`correctionFor`, `referenceFor` and `promptRules`. Its `_selfCheck` asserts
during development that every registered guard's own `answerFor` output does
not trip its own `saysX` — a guard whose answer its own detector rejects is a
bug that would otherwise surface as a loop.

## Matching Ethiopic text

`DoctrineText` exists because `\b` is meaningless here. It supplies the start
and end boundary classes, and `re()` / `prepare()` build every guard's patterns
from them. Guards do not write raw regexes.

The subtle failure is over-reach. Each guard keeps an `_otherSubject` notion so
that sound teaching is left alone:

- The saints intercede for us. The angels intercede for us. St. Mary intercedes
  for us. All true, all must pass untouched.
- Christ intercedes for us *now*, as one petitioner among them. False, and the
  only thing `ChristIntercessionGuard` is looking for.

A guard that corrects the first group is worse than no guard, because it
teaches against the Church while appearing to defend it. Every change to a
pattern needs a test on both sides.

## Adding a guard

1. Write the teaching — the answer and its references — in its own file, prose
   first. If it cannot be stated cleanly it is not ready to be enforced.
2. Implement the five members, building patterns through `DoctrineText`.
3. Register it with `DoctrineGuard`.
4. Test the error, the correct answer, and at least two neighbouring subjects
   that must *not* be claimed.

## Conventions

- Teaching text lives apart from detection logic, so the wording can be
  reviewed by someone who does not read Dart.
- No guard depends on another.
- `IChatLocalDatabase` is an interface and nothing here implements it; storage
  is the caller's concern.
