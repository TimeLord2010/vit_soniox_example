import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

/// Provider that holds the currently selected audio input device.
final selectedDeviceProvider = StateProvider<InputDevice?>((ref) => null);
