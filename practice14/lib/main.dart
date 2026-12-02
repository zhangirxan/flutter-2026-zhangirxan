import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'features/users/fake_user_repository.dart';
import 'features/settings/settings_model.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // before any plugin

  // read from disk before the first frame, so there is no light flash
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter'); // String?
  final avatar = await prefs.getString('avatarPath');

  // the developer host switch only exists in debug builds
  final devHost = kDebugMode ? await prefs.getString('devApiHost') : null;

  const store = SecureStore();
  final token = await store.readToken();

  // composition root: the only place that picks the real classes.
  // USE_FAKES is a const, so a release build without it has no fake code path
  final api = ApiClient(store, host: devHost ?? Env.host);
  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(api, const UsersCache());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            city: city,
            avatarPath: avatar,
            devHost: devHost,
          ),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
        ChangeNotifierProvider(create: (_) => UsersModel(repo)..load()),
      ],
      child: const App(),
    ),
  );
}
