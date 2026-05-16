import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/components/core/vit_switch.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

class LanguageIdentificationSwitch extends ConsumerWidget {
  const LanguageIdentificationSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return VitSwitch(
      label: 'Indentificação',
      value: ref.watch(languageIdentificationProvider),
      onChanged: (value) {
        ref.read(languageIdentificationProvider.notifier).state = value;
      },
    );
  }
}
