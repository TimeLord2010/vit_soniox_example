import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

import '../../core/vit_switch.dart';

class EndpointDetectionSwitch extends ConsumerWidget {
  const EndpointDetectionSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return VitSwitch(
      label: 'Detecção de fim de fala',
      value: ref.watch(endpointDetectionProvider),
      onChanged: (value) {
        ref.read(endpointDetectionProvider.notifier).state = value;
      },
    );
  }
}
