import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// We will inject SharedPreferences during app startup
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(); // overridden in main.dart
});

class UsernameNotifier extends Notifier<String?> {
  static const _key = 'username';

  @override
  String? build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getString(_key);
  }

  Future<void> setUsername(String name) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_key, name);
    state = name;
  }

  Future<void> clearUsername() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_key);
    state = null;
  }
}

final usernameProvider = NotifierProvider<UsernameNotifier, String?>(() {
  return UsernameNotifier();
});
