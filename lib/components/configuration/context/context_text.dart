import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

class ContextText extends ConsumerWidget {
  const ContextText({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      decoration: InputDecoration(labelText: 'Texto'),
      maxLines: 4,
      onChanged: (value) {
        ref.read(textProvider.notifier).state = value;
      },
    );
  }
}
