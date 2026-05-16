import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

import '../../providers/selected_device_provider.dart';
import '../../repositories/recorder_repository.dart';

class DeviceSelector extends ConsumerWidget {
  final RecorderRepository recorder;
  const DeviceSelector({super.key, required this.recorder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<InputDevice> devices = recorder.devices;
    final selectedDevice = ref.watch(selectedDeviceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Dispositivo'),
        Wrap(
          spacing: 8.0,
          children: [
            for (var device in devices)
              ChoiceChip(
                label: Text(device.label),
                selected: selectedDevice == device,
                onSelected: (_) {
                  ref.read(selectedDeviceProvider.notifier).state = device;
                },
              ),
          ],
        ),
      ],
    );
  }
}
