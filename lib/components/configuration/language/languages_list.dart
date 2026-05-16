import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/components/core/vit_chip_selector.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

class LanguagesList extends ConsumerStatefulWidget {
  const LanguagesList({super.key});

  @override
  ConsumerState<LanguagesList> createState() => _LanguagesListState();
}

class _LanguagesListState extends ConsumerState<LanguagesList> {
  @override
  Widget build(BuildContext context) {
    final languages = ref.watch(languagesProvider);
    return VitChipSelector(
      decoration: const InputDecoration(
        labelText: 'Línguas',
        hintText: 'Digite uma língua (pt, en, etc...) e pressione Enter',
      ),
      values: languages,
      onValue: (value) {
        final newList = List<String>.from(languages)..add(value);
        ref.read(languagesProvider.notifier).state = newList;
      },
      onRemove: (lang) {
        final newList = List<String>.from(languages)..remove(lang);
        ref.read(languagesProvider.notifier).state = newList;
      },
    );
  }
}
