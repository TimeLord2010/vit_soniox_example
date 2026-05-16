import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

import '../../core/vit_chip_selector.dart';

class TermsSelector extends ConsumerWidget {
  const TermsSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var terms = ref.watch(termsProvider);
    return VitChipSelector(
      decoration: InputDecoration(
        labelText: 'Termos',
        hintText: 'SDK, AWS S3, ...',
      ),
      onValue: (value) {
        ref.read(termsProvider.notifier).state = [...terms, value];
      },
      onRemove: (value) {
        ref.read(termsProvider.notifier).state = [...terms]..remove(value);
      },
      values: terms,
    );
  }
}
