# Interview prep

The lecture 15 slides weren't available, so this is my own bank of twenty junior
questions built from the course topics (weeks 3–14). Questions 10 and 14 are the
two named in the practice brief. Every answer: definition · where it is in my code ·
one level deeper. Code references are to the Users app (practice14/); the same
patterns are in Lab 2 — github.com/zhangirxan/travel-planner.

★ = took more than 40 seconds or started with "it depends" — rehearse again.

---

### 1. StatelessWidget vs StatefulWidget
A StatelessWidget only depends on its constructor arguments; a StatefulWidget
has a State object that lives on between rebuilds and can call setState.
`ProfileScreen` is stateful because it keeps the picker and reacts to the
permission answer; `UserTile` is stateless, it just draws a User.
The State outlives the widget: a new widget with the same type and key gets the
old State, which is why `didUpdateWidget` exists.

### 2. What setState actually does
It runs the callback and marks the element dirty, so build runs again on the next
frame. In `NewUserScreen._save` I flip `_saving` inside setState to disable the
button. It doesn't rebuild anything synchronously, and calling it after dispose
is an error — that's what `mounted` is for.

### 3. BuildContext
It's the widget's position in the tree, and it's how you look things up above you:
Theme, Navigator, providers. `context.read<AuthModel>()` in `login_screen.dart`
finds the model put above MaterialApp in main.dart. A context from an old screen
is dangerous after an await, the widget may be gone — check `mounted` /
`context.mounted` first.

### 4. initState and dispose
initState runs once when the State is created, dispose once when it's removed.
`NewUserScreen` creates its TextEditingControllers as fields and disposes them in
`dispose`. initState can't be async and can't use inherited widgets that might
change; for that there's `didChangeDependencies`.

### 5. Constraints go down, sizes go up
A parent tells a child the min/max size, the child picks a size inside it, the
parent places it. `users_screen.dart` puts the list in `Expanded` inside a Column,
otherwise ListView gets unbounded height and throws. Most "RenderFlex overflowed"
errors are a child asking for more than its constraint allows.

### 6. Navigator push / pop and returning a value
push puts a route on a stack, pop removes it and can return a value as a Future.
`NewUserScreen` pops after a successful save; the dialog in `profile_screen.dart`
returns `bool?` through `Navigator.pop(ctx, true)`. The result is nullable
because the user can close it with Back — always handle null.

### 7. Forms and validators
`Form` + `GlobalKey<FormState>` + `TextFormField(validator:)`; `validate()` runs
every validator and shows the messages. `login_screen.dart` has `_validateEmail`
and `_validatePassword`. A validator returns a String for an error and null for
OK, and it should be a plain function so it can be unit-tested.

### 8. Future, async, await
A Future is a value that arrives later; `await` pauses this function, not the app.
`UsersModel.load` awaits `_repo.getAll()` while the spinner keeps spinning.
Code before the first await runs synchronously, and an error in a Future nobody
awaits is lost — that's why `unawaited_futures` is on in analysis_options.

### 9. FutureBuilder and why the Future is a field ★
FutureBuilder rebuilds from a Future's snapshot: waiting, data, error. In
`about_screen.dart` `PackageInfo.fromPlatform()` is stored in a field `_info`.
If you create the Future inside build, every rebuild starts a new request and
the spinner never ends.

### 10. watch vs read vs select
`watch` subscribes: the widget rebuilds when the model notifies; `read` just gets
the model once, no subscription; `select` subscribes to one value only.
`users_screen.dart` watches UsersModel in build; buttons use `read` in onPressed
(`settings_screen.dart` → `read<AuthModel>().logout()`). `read` in build is a bug
(no rebuilds), `watch` in a callback throws — and `select` saves rebuilds for a
badge that only cares about a count.

### 11. ChangeNotifier and notifyListeners
A class that holds state and tells listeners when it changed. `UsersModel` has
`items`, `error`, `loading` and calls `notifyListeners()` before and after the load.
It has no BuildContext, Navigator or SnackBar, so it can be tested with plain
`test()` — `users_model_test.dart` does exactly that.

### 12. Streams and cancelling a subscription ★
A Stream delivers many values over time; you listen and get a subscription.
Practice 10's countdown used `listen` and cancelled the subscription in dispose.
Without cancel the stream keeps calling setState on a dead widget — "setState()
called after dispose()" every second, a leak. StreamBuilder cancels by itself.

### 13. What a repository is and why it's an interface
The class that owns the data source and returns models, not Responses. `UserRepository`
is an `abstract interface class` with `HttpUserRepository` and `FakeUserRepository`.
The model gets it through the constructor, so tests pass the fake and main.dart
picks the real one — or the fake with `USE_FAKES=true` on a machine without Wi-Fi.

### 14. JSON: int vs double
JSON has one number type; Dart decodes `3` as int and `3.0` or `3.5` as double.
In my model the id is `as int`; coordinates come as strings, so `double.parse`.
A price like `5` that is sometimes `5.5` breaks `as double` — read it `as num`
and call `.toDouble()`.

### 15. fromJson / toJson and casts
fromJson turns a Map into a model, every `as` is a claim about the type.
`user.dart` reads `json['id'] as int`, `json['website'] as String?`. A wrong type
throws TypeError right at the field; the repository's `_parse` turns it into
`BadResponseException` so the screen shows an error, not a crash.

### 16. Errors from http: timeout, status, decode
`api_client.dart` does three things: `_send` with a 10 s timeout
(SocketException/TimeoutException → NoConnectionException), `_check` the status
(401, 404, 5xx), `_decode` the body. Status goes first — a 404 body is `{}`, valid
JSON, and would fail later with a misleading message.

### 17. sealed classes ★
A sealed class says "these subclasses and no others", so a switch on it must
cover every case and needs no default. `ApiException` in `api_exception.dart`;
`UsersErrorView` switches on it. Add a new subclass and every switch stops
compiling until it's handled — the compiler finds the screens for you.

### 18. shared_preferences vs secure storage vs files
Prefs: small settings, plain text (dark mode, city). Secure storage: anything that
lets someone be you — the token, encrypted with Keystore/Keychain. Files in
Documents: data — `users.json` cache and `avatar.jpg`. Temporary is a cache the
OS may wipe; I tested it, the list disappeared.

### 19. Unit test vs widget test, and what a fake is for
A unit test runs a function or a model with no UI; a widget test pumps widgets in
a fake environment without a device. `users_model_test.dart` vs
`users_screen_test.dart`. A unit test never touches the network, the disk or the
clock — MockClient, MemoryUsersCache and FakeUserRepository replace them.

### 20. versionName vs versionCode, and the signing key
`1.0.1+2`: 1.0.1 is for people, 2 is the build number the store and Android
compare, it must go up every upload. The release is signed with my upload key
from `key.properties`, both gitignored. Lose the key and you can't update the app;
Play App Signing keeps the real key and lets you reset the upload key.

---

## Three stories

### A bug in five beats
**Symptom.** pubspec said `1.0.1+2`, but the release APK's About screen said
`Version 1.0.1 (4002)`.
**Wrong first guess.** That my earlier experiment — `versionCode = 1` hard-coded in
build.gradle.kts — was still there, or pubspec hadn't been saved.
**What found it.** Both files were fine. The comment in build.gradle.kts itself:
with `--split-per-abi` Flutter adds 1000 × the ABI number to the build code, so
x86_64 got 4002 and arm64 would get 2002. Good for the Play Store, confusing for an
APK handed to a person.
**Fix.** `--android-project-arg=force-version-code-ignoring-abi=true` on the release
build; About said `1.0.1 (2)` on the phone.
**Habit.** I check the About screen of the exact file I'm going to ship, not the
build I ran from the IDE.

(Backup story: `launchUrl(Uri.parse('kbtu.edu.kz'))` — the docs say it returns
false, on Android it threw `PlatformException(ACTIVITY_NOT_FOUND)` and the error went
unhandled. Fix: catch PlatformException and treat it as false. Habit: read what the
device actually does, not only the doc.)

### A design decision
**Decision.** The repository takes an `http.Client` (and ApiClient takes a
SecureStore) through the constructor instead of creating them inside.
**Alternative.** `final _client = http.Client();` inside ApiClient — less code,
works the same in the app.
**What it would have cost.** No way to test status mapping without a real server:
the 404/500/SocketException tests in `user_repository_test.dart` exist only
because I can pass a MockClient. Same idea one level up — UsersModel takes the
repository, so `FakeUserRepository(fail: true)` tests the error state in one line.

### One thing I would do differently (Lab 2)
I started Lab 2 late and wrote PROPOSAL.md after the code instead of getting it
approved first — and I picked the catalogue API from the brief's list without
calling it. REST Countries turned out to have moved to v5 with an API key, so I
switched to Open-Meteo in the middle of the work. Next time: on day one, one `curl`
to every API I plan to use, then the proposal, approved, then the fakes. In Lab 2 the
fakes did come first (`FakeDestinationRepository`, `FakeTripRepository`), and that
part I'd keep — the whole app ran with `USE_FAKES=true` before the real API was wired.

(From the practices: in the Users app I wrote the fake repository late, in Practice
13, and some screens had grown around the API's quirks — strings for coordinates,
`{}` on a 404.)
