import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A [StateProvider] that holds the current Soniox key.
///
/// It starts with a null value and can be updated throughout the app.
final sonioxKeyProvider = StateProvider<String?>((ref) => null);
