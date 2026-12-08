# Practice 15 notes

Lab 2 is **Travel planner** — github.com/zhangirxan/travel-planner (solo, also my
final project). README, release and CV point at it.

Parts marked **TODO (me)** can only be done by me in person.

## Level 1 — ninety seconds on GitHub

Lab 2 repository, already done:
- name says what it is: `travel-planner`, not `lab2_final_v3`;
- README in the starter's order: what it is, screenshots (list and offline + detail
  and trips), run lines including `USE_FAKES=true`, architecture in five lines, the
  test count (51), the team table, a Decisions link;
- `features/`, `core/`, `test/` at the top; no build/, no key.properties, no .jks in
  history (`git log --all --diff-filter=A --name-only | grep -e jks -e key.properties`
  prints nothing);
- `git log --oneline` reads like a plan (skeleton → destinations → trips → auth →
  screens → tests → release setup → docs → v1.1.0);
- tags v1.0.0 and v1.1.0 pushed.

Still to do in person:
- the GitHub Releases themselves, with the arm64 APK attached — **TODO (me)**
- repository description and three topics (flutter, dart, provider) in the repo
  settings — **TODO (me)**
- profile: real name, photo, one line "Flutter developer · KBTU · 2026"; pin
  travel-planner and flutter-2026-zhangirxan — **TODO (me)**
- contribution graph, what a reviewer would conclude: **TODO (me)**
- my profile in a private window, 90 seconds — what I saw / didn't see: **TODO (me)**
- a classmate's profile, 90 seconds, three sentences of what I'd ask first: **TODO (me)**

## Level 2 — CV

`docs/cv.md`, Travel planner as the first project. The brackets (email, LinkedIn,
degree, year, English level) are mine to fill; then export to `docs/cv.pdf`.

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

In `INTERVIEW.md`: a bug (the build number 4002), a design decision (the
repository takes an http.Client), one thing I'd do differently in Lab 2 (proposal
first, curl every API first). Told to the group, timed: **TODO (me)**
