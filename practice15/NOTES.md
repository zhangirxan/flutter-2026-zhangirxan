# Practice 15 notes

Lab 2 isn't done yet (deadline next week, solo), so for now everything here points
at the Users app (practices 11–14, release v1.0.1). When Lab 2 is defended the
README, the release and the CV switch to its repository.

Parts marked **TODO (me)** can only be done by me in person.

## Level 1 — ninety seconds on GitHub

- Profile: real name, photo, one line "Flutter developer · KBTU · 2026" — **TODO (me)**
- Pinned: the Lab 2 repository (after the defence) + flutter-2026-zhangirxan — **TODO (me)**
- Contribution graph, what a reviewer would conclude: **TODO (me)**
- My profile in a private window, 90 seconds — what I saw / didn't see: **TODO (me)**
- A classmate's profile, 90 seconds, three sentences of what I'd ask first: **TODO (me)**

Already true about the course repository: one folder per practice, commits spread
over the semester (practice 2 in September to practice 14 in December), no keystore
or key.properties in history (`git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing).

## Level 2 — CV

Draft in `docs/cv.md` → export to `docs/cv.pdf` when the Lab 2 link exists.

- Person who hires developers — "what would you ask me first?": **TODO (me)**
- Person who doesn't — same question: **TODO (me)**

## Level 3 — twenty questions

Answers in `INTERVIEW.md`. Lecture 15 slides weren't available, so the bank is
mine, built from the course topics; 10 and 14 are the ones named in the brief.

- Pair practice, 10 rounds, 40 s each — stars in INTERVIEW.md: **TODO (me)**
- Recorded five answers on the phone, the two things I'd change: **TODO (me)**

## Level 4 — three warm-ups (20 min each, timer on, out loud)

From an empty `flutter create`, committed when the timer stops, whatever state it's in.

**Warm-up 1 — counter with a ChangeNotifier.** Plan to say in the first two minutes:
`CounterModel extends ChangeNotifier` with `count` and `increment()`;
`ChangeNotifierProvider` above MaterialApp; screen A and screen B both
`context.watch<CounterModel>().count` in build and `context.read<CounterModel>().increment()`
in onPressed; push B from A. Run after each step.

**Warm-up 2 — list from a fake that fails on demand.** `Item` model;
`abstract interface class ItemRepository`; `FakeItemRepository({fail})` with a
delay; `ItemsModel(this._repo)` with loading / error / items; screen:
`if loading -> spinner`, `switch` → error with Retry, empty with a sentence, list.
No `mounted` in the model.

**Warm-up 3 — form with two fields.** StatefulWidget, `GlobalKey<FormState>`, two
controllers created as fields and disposed; `validateEmail` / `validatePassword` as
top-level functions; one `test()` for the email rule.

At minute 18, if not finished: "I'd extract this into a ChangeNotifier and test
it — want me to start?"

| warm-up | how far in 20 min | where I stalled |
|---|---|---|
| 1 | **TODO (me)** | |
| 2, first try | **TODO (me)** | |
| 3 | **TODO (me)** | |
| 2, second try (two days later) | **TODO (me)** | |

Difference between the two tries of warm-up 2, in minutes: **TODO (me)**

## Level 5 — stories

In `INTERVIEW.md`. Told to the group, timed: **TODO (me)**
