import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final diarizationProvider = StateProvider<bool>((_) => false);

// Endpoint providers
final endpointDetectionProvider = StateProvider<bool>((_) => false);
final maxIntervalProvider = StateProvider<double>((_) => 1000);

// Language providers
final languagesProvider = StateProvider<List<String>>((_) => []);
final localeProvider = StateProvider<Locale>((_) => const Locale('en'));
final languageStrictProvider = StateProvider<bool>((_) => false);
final languageIdentificationProvider = StateProvider((_) => false);

// Context providers
final textProvider = StateProvider<String>((_) => '');
final termsProvider = StateProvider<List<String>>((_) => []);
