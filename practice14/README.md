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

## Pre-release checklist

- [x] **applicationId** is mine and final — `kz.zhangirxan.users` (build.gradle.kts)
- [x] **version bumped** — pubspec `1.0.1+2`, About shows `1.0.1 (2)`
- [x] **versionCode / versionName from pubspec** — `flutter.versionCode`, `flutter.versionName`
- [x] **signed with my upload key** — apksigner: `CN=Zhangirkhan Askarbek, O=KBTU`
- [x] **key never committed** — `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` → nothing
- [ ] **key backed up off this laptop** — see NOTES.md, Level 2
- [x] **prod environment baked in** — About: `release · prod · jsonplaceholder.typicode.com`
- [x] **no debug tools in release** — Developer host tile absent in the release build (`kDebugMode`)
- [x] **INTERNET in the main manifest** — AndroidManifest.xml; without it release = Offline forever
- [x] **own icon and splash, Android 12 too** — flutter_launcher_icons, flutter_native_splash
- [x] **display name** — `Users` (android:label, CFBundleDisplayName)
- [x] **obfuscated, symbols archived with the APK** — `releases/1.0.1+2/symbols/`
- [x] **installed from the file on a real phone** — Redmi Note 8 Pro, package installer, Wi-Fi (no mobile data on that phone); screenshot_about_release.png
- [ ] **GitHub Release v1.0.1 with the arm64 APK** — screenshot_release_page.png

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
