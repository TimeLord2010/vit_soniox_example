import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A utility class for persisting and retrieving the Soniox key using
/// `shared_preferences` accessed via a GetIt singleton.
///
/// The key is stored under the identifier `'sonioxKey'` in the shared
/// preferences. This class provides static async methods for getting and
/// setting the value.
class LocalStorage {
  // Retrieve the SharedPreferences instance from GetIt.
  static SharedPreferences get _prefs => GetIt.I.get<SharedPreferences>();

  /// Retrieves the stored Soniox key.
  ///
  /// Returns a [String] if a key has been saved, otherwise returns `null`.
  static Future<String?> getSonioxKey() async {
    // SharedPreferences is already initialized by the service locator.
    return _prefs.getString('sonioxKey');
  }

  /// Saves or removes the Soniox key.
  ///
  /// If [key] is `null`, the stored entry is removed. Otherwise, the key is
  /// saved under the `'sonioxKey'` identifier.
  static Future<void> setSonioxKey(String? key) async {
    if (key == null) {
      await _prefs.remove('sonioxKey');
    } else {
      await _prefs.setString('sonioxKey', key);
    }
  }
}
