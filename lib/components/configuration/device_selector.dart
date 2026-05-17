import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:soniox_sandbox/l10n/app_localizations.dart';

import '../../providers/selected_device_provider.dart';
import '../../repositories/recorder_repository.dart';

class DeviceSelector extends ConsumerStatefulWidget {
  final RecorderRepository recorder;
  const DeviceSelector({super.key, required this.recorder});

  @override
  ConsumerState<DeviceSelector> createState() => _DeviceSelectorState();
}

class _DeviceSelectorState extends ConsumerState<DeviceSelector> {
  @override
  Widget build(BuildContext context) {
    final List<InputDevice> devices = widget.recorder.devices;
    final selectedDevice = ref.watch(selectedDeviceProvider);
    return Row(
      spacing: 10,
      children: [
        Tooltip(
          message: 'Atualizar dispositivos',
          child: IconButton(
            onPressed: () async {
              await widget.recorder.listInputDevices();
              setState(() {});
            },
            icon: Icon(Icons.refresh),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context)!.device),
              _selectedList(devices, selectedDevice, ref),
            ],
          ),
        ),
      ],
    );
  }

  Wrap _selectedList(
    List<InputDevice> devices,
    InputDevice? selectedDevice,
    WidgetRef ref,
  ) {
    return Wrap(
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
    );
  }
}
