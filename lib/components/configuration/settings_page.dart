import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/components/configuration/device_selector.dart';
import 'package:soniox_sandbox/components/configuration/language/language_controls.dart';
import 'package:soniox_sandbox/components/core/vit_card.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';
import 'package:soniox_sandbox/repositories/recorder_repository.dart';

import 'diarization_switch.dart';
import 'endpoint_detection_switch.dart';

class SettingsPage extends ConsumerWidget {
  final RecorderRepository recorder;
  const SettingsPage({super.key, required this.recorder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maxInterval = ref.watch(maxIntervalProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: .start,
          spacing: 20,
          children: [
            DeviceSelector(recorder: recorder),
            Row(spacing: 20, children: const [DiarizationSwitch()]),
            VitCard(
              title: 'Fim de fala',
              child: Row(
                spacing: 30,
                crossAxisAlignment: .center,
                children: [
                  EndpointDetectionSwitch(),
                  AnimatedCrossFade(
                    crossFadeState: ref.watch(endpointDetectionProvider)
                        ? .showFirst
                        : .showSecond,
                    duration: const Duration(milliseconds: 300),
                    sizeCurve: Curves.decelerate,
                    firstChild: Row(
                      children: [
                        const Text('Intervalo máximo'),
                        SizedBox(
                          width: 200,
                          child: Slider(
                            min: 500,
                            max: 3000,
                            divisions: 25,
                            value: maxInterval,
                            label: '${maxInterval.round()} ms',
                            onChanged: (value) {
                              ref.read(maxIntervalProvider.notifier).state =
                                  value;
                            },
                          ),
                        ),
                        SizedBox(
                          width: 64,
                          child: Text('${maxInterval.round()} ms'),
                        ),
                      ],
                    ),
                    secondChild: const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            LanguageControls(),
          ],
        ),
      ),
    );
  }
}
