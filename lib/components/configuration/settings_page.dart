import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/components/configuration/device_selector.dart';
import 'package:soniox_sandbox/repositories/recorder_repository.dart';

import 'diarization_switch.dart';
import 'endpoint_detection_switch.dart';
import 'language_strict_switch.dart';
import 'languages_list.dart';

class SettingsPage extends ConsumerWidget {
  final RecorderRepository recorder;
  const SettingsPage({super.key, required this.recorder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: .start,
          spacing: 20,
          children: [
            DeviceSelector(recorder: recorder),
            Row(
              spacing: 20,
              children: const [EndpointDetectionSwitch(), DiarizationSwitch()],
            ),
            LanguagesList(),
            const LanguageStrictSwitch(),
          ],
        ),
      ),
    );
  }
}
