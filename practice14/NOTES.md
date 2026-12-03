# Practice 14 notes

## Level 1 — identity and version

`applicationId = "kz.zhangirxan.users"`, namespace the same, MainActivity moved to
`kotlin/kz/zhangirxan/users/`. minSdk, targetSdk, versionCode, versionName all come
from `flutter.*`, i.e. from pubspec.

`version: 1.0.1+2`:
- `1.0.1` is the **versionName** — for people. Shown in the store and in About,
  semantic: major.minor.patch.
- `2` is the **versionCode** (build number) — for the store and Android. An integer
  that must go **up on every upload**, even if the name stays the same. Android also
  refuses to install a lower one over a higher one.

Checked on the emulator, About:
- `1.0.0+1` -> `Version 1.0.0 (1) · debug · local · jsonplaceholder.typicode.com`
- changed only pubspec to `1.0.1+2` -> `Version 1.0.1 (2)`

Broken on purpose: `versionCode = 1` hard-coded in build.gradle.kts and pubspec `+3`.
The phone didn't even let me install it:

```
Failure [INSTALL_FAILED_VERSION_DOWNGRADE: Downgrade detected: Update version code 1 is older than current 2]
```

Same thing the store does on the third upload: pubspec says 3, the APK says 1, and
1 is not higher than what's already there. Put `flutter.versionCode` back.

Surprise: with `--split-per-abi` Flutter adds 1000 × ABI to the build number. The
x86_64 APK showed `1.0.1 (4002)`, arm64 would be `(2002)`. Fine for the Play Store
(each ABI needs its own code), confusing for an APK on GitHub. The release is built
with `--android-project-arg=force-version-code-ignoring-abi=true`, then About says `(2)`.

## Level 2 — the key

`.gitignore` got `*.jks`, `*.keystore`, `android/key.properties`, `env/*.local.json`
in a commit **before** the key existed (c09382e).

Key: `keytool -genkey -v -keystore %USERPROFILE%\upload-keystore.jks -keyalg RSA
-keysize 2048 -validity 10000 -alias upload`, outside the project folder.
Backup: a copy of upload-keystore.jks is in my university OneDrive (folder Keys/), synced to the cloud, so it survives this laptop. Checked: same SHA-256 as the original.
The password is not written anywhere in the repo.

build.gradle.kts loads `android/key.properties` into `keystoreProperties`,
`signingConfigs { create("release") { … } }`, and the release build type uses
`signingConfigs.getByName("release")` (not "debug") with `isMinifyEnabled = true`.

`keytool -printcert -jarfile app-release.apk` prints `Not a signed jar file`:
minSdk is high enough that Gradle signs only with APK Signature Scheme v2, not the
old jar signature. apksigner shows it:

```
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Signer #1 certificate DN: CN=Zhangirkhan Askarbek, OU=Students, O=KBTU, L=Almaty, ST=Almaty, C=KZ
```

My name and KBTU, not "Android Debug".

`git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints
nothing — no key was ever committed.

**If I had committed the key and key.properties:** anyone could build an APK with
my applicationId, sign it with my key, and Android would accept it as an update of
my app — over a user's real installation, with access to its data. Without Play
App Signing that's the end: the key can't be revoked. **With Play App Signing**
Google keeps the real app signing key; mine is only the upload key, so if it leaks
I ask Google to reset the upload key and the users' app stays safe.

Scrubbing a file from history (then force-push and rotate the key anyway):

```
git filter-repo --invert-paths --path android/key.properties
git push --force --all
```

(older way: `git filter-branch --index-filter "git rm --cached --ignore-unmatch android/key.properties" -- --all`)

## Level 3 — environments

`lib/core/env.dart` is the only file with `fromEnvironment`
(`grep -rn fromEnvironment lib/` -> 3 lines, all in env.dart). main.dart picks
`FakeUserRepository` or `HttpUserRepository` by `Env.useFakes`, ApiClient gets
`host: Env.host`.

Checked on the emulator:
- `--dart-define=USE_FAKES=true`, airplane mode on: two users, About has
  "Fake data · no network". Nothing tried the network.
- `--dart-define=ENV=staging --dart-define=API_HOST=example.invalid`: About says
  `staging · example.invalid`, the list is the Offline view, the host doesn't exist.
- release from `env/prod.json`: `Version 1.0.1 (2) · release · prod · jsonplaceholder.typicode.com`.
- release **without** the env file: About says `release · local`. The list still
  works because my local.json uses the public host. With `10.0.2.2:8080` in it, a
  phone would show an empty / Offline list (10.0.2.2 only means "the laptop" inside
  the emulator), and About would tell why in one line: `local · 10.0.2.2:8080`.

Developer switch: Settings -> "Developer: API host", only `if (kDebugMode)`. Saves the
host in shared_preferences, main.dart reads it on the next start (debug only).
- Why not fromEnvironment: those values are constants compiled into the build. A
  tester can't change them without a new build; prefs can be changed at runtime.
- Why never in release: a user could point the app at any server, including one
  that collects their token. In the release APK the tile is gone (checked:
  Settings shows About, no Developer tile), and `kDebugMode` is a const, so the
  code isn't even compiled in.

## Level 4 — icon, splash, name

My own images, drawn by a script (two people and a dot on #3949AB): `assets/icon/icon.png`
1024² without alpha, `foreground.png` for the adaptive icon, `assets/splash/splash.png`
and `android12.png` 1152² with the logo inside the 768 circle. Generated with
`dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`, the
generated files are committed.

Name "Users" in `android:label` and `CFBundleDisplayName`. On the emulator (Android
API 37): my icon on the home screen, cold start shows my logo on the blue colour,
no white screen with the Flutter logo.

INTERNET was already in the main manifest since Practice 12. Removed it on purpose,
`flutter build apk --release`, installed: the Offline view right away and on every
Retry, with a working network. Debug builds don't show this because the debug
manifest adds INTERNET for hot reload. Put it back.

## Level 5 — the release

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols \
  --dart-define-from-file=env/prod.json --android-project-arg=force-version-code-ignoring-abi=true
```

| file | size |
|---|---|
| app-arm64-v8a-release.apk | 17.2 MB |
| app-armeabi-v7a-release.apk | 14.5 MB |
| app-x86_64-release.apk | 18.7 MB |
| app-release.apk (fat, all ABIs) | 51.2 MB |
| app-debug.apk | 177.2 MB |
| app-release.aab | 50.1 MB |

The arm64 one is 10× smaller than debug: no JIT, no debug info, one CPU architecture,
R8 shrink on.

`releases/1.0.1+2/` (gitignored) holds `users-1.0.1+2-arm64-v8a.apk` and
`symbols/app.android-arm64.symbols` (+ arm, x64) — the symbols belong to exactly
this build, a new build makes new ones.

Without symbols an obfuscated crash log has no file names, the frames look like
`#00 abs 0000000000a3c3f4 _kDartIsolateSnapshotInstructions+0x2a33f4` and minified
class names. To read it:

```
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

The .aab can't be installed: `adb install app-release.aab` ->
`filename doesn't end .apk or .apex`. It's for the store, which builds APKs per
device from it.

## On a real phone

Redmi Note 8 Pro. The arm64 APK was copied to Download and installed by tapping the file (installer: `com.google.android.packageinstaller`, versionCode=2, versionName=1.0.1). Over Wi-Fi: that phone has no mobile data. The host is public, so the network type doesn't change anything — nothing points at the laptop. Signed in, list loaded; airplane mode + reopen: the saved list with the strip; Take photo -> Deny: the SnackBar; rotation fine; About: `Version 1.0.1 (2) · release · prod · jsonplaceholder.typicode.com` (screenshot_about_release.png).
