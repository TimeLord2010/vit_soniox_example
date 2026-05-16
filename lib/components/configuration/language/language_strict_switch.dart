import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

import '../../core/vit_switch.dart';

class LanguageStrictSwitch extends ConsumerWidget {
  const LanguageStrictSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languages = ref.watch(languagesProvider);
    final isEnabled = languages.isNotEmpty;
    return VitSwitch(
      label: 'Língua estrita',
      value: isEnabled ? ref.watch(languageStrictProvider) : false,
      onChanged: isEnabled
          ? (value) {
              ref.read(languageStrictProvider.notifier).state = value;
            }
          : null,
    );
  }
}
