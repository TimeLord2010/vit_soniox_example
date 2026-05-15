import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

import '../core/vit_switch.dart';

class DiarizationSwitch extends ConsumerWidget {
  const DiarizationSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return VitSwitch(
      label: 'Diarização',
      value: ref.watch(diarizationProvider),
      onChanged: (value) {
        ref.read(diarizationProvider.notifier).state = value;
      },
    );
  }
}
