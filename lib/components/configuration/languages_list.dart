import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

class LanguagesList extends ConsumerWidget {
  const LanguagesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: 100,
      child: TextField(
        decoration: InputDecoration(
          labelText: 'Línguas',
          hintText: 'pt,en,...',
        ),
        onChanged: (value) {
          var languages = value.split(',').map((x) => x.trim());
          ref.read(languagesProvider.notifier).state = languages.toList();
        },
      ),
    );
  }
}
