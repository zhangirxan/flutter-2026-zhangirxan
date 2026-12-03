# Users — Practice 14: Ship It

Приложение пользователей из практик 11–13, теперь как настоящий релиз: свой `applicationId` (`kz.zhangirxan.users`), подпись своим ключом, иконка, сплэш, окружения через `--dart-define`, экран About и подписанный release APK.

Подробности и замеры — в `NOTES.md`.

## Run it

```
flutter run                                          # defaults: local, public host
flutter run --dart-define=USE_FAKES=true             # no network, two fake users
flutter run --dart-define-from-file=env/local.json   # local environment
flutter build apk --release --dart-define-from-file=env/prod.json
```

Release для телефона:

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols \
  --dart-define-from-file=env/prod.json --android-project-arg=force-version-code-ignoring-abi=true
```

Для подписи нужен `android/key.properties` (в `.gitignore`):

```
storePassword=…
keyPassword=…
keyAlias=upload
storeFile=C:/Users/<you>/upload-keystore.jks
```

## Pre-release checklist (lecture 14, slide 25)

Identity and version
- [x] applicationId final, reverse-domain — `kz.zhangirxan.users`
- [x] version name bumped, +N bumped — `1.0.1+2`, About: `1.0.1 (2)`
- [x] app name and icon are mine — "Users", own adaptive icon (flutter_launcher_icons)
- [x] splash for Android 12+ — flutter_native_splash, `android12.png`, checked on API 37

Code and config
- [x] analyze 0, format clean, tests green — see Quality checklist below (15 tests)
- [x] no print(), logs gated by kDebugMode — `avoid_print`; `log(name: 'api')` only `if (kDebugMode)`
- [x] no secrets in code or repo, env file gitignored — `*.jks`, `key.properties`, `env/*.local.json` ignored; history check prints nothing
- [x] only the permissions I use, iOS usage strings — INTERNET, CAMERA; `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`
- [x] https only, timeout on every request — `Uri.https`, `.timeout(10 s)` in ApiClient

Build and test
- [x] release build with the production define — `--dart-define-from-file=env/prod.json`
- [x] --obfuscate + --split-debug-info, symbols archived — `releases/1.0.1+2/symbols/`
- [x] installed from the APK on a real phone — Redmi Note 8 Pro, from the file (package installer); Wi-Fi, the phone has no mobile data
- [x] first launch, offline launch, denied permission, rotate — done on that phone (NOTES.md)
- [x] About shows the right version and host — `screenshot_about_release.png`: `1.0.1 (2) · release · prod · jsonplaceholder.typicode.com`

Outside the fourteen boxes
- [x] signed with my upload key — apksigner: `CN=Zhangirkhan Askarbek, O=KBTU`
- [x] key backed up off this laptop — OneDrive/Keys (NOTES.md, Level 2)
- [ ] GitHub Release v1.0.1 with the arm64 APK — screenshot_release_page.png
## Quality checklist

```
$ flutter analyze
No issues found!

$ dart format .
(no changes)

$ flutter test
00:01 +15: All tests passed!

$ bash tool/check_layers.sh
(prints nothing)
```
