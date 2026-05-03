import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Initializes the service locator.
/// Call this once at app startup.
Future<void> setupLocator() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  GetIt.I.registerSingleton<SharedPreferences>(prefs);
}
