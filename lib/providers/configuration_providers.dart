import 'package:flutter_riverpod/flutter_riverpod.dart';

final diarizationProvider = StateProvider<bool>((ref) => false);

final endpointDetectionProvider = StateProvider<bool>((ref) => false);

final maxIntervalProvider = StateProvider<double>((ref) => 1000);

final languagesProvider = StateProvider<List<String>>((ref) => []);
final languageStrictProvider = StateProvider<bool>((ref) => false);
