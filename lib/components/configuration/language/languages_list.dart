import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

class LanguagesList extends ConsumerStatefulWidget {
  const LanguagesList({super.key});

  @override
  ConsumerState<LanguagesList> createState() => _LanguagesListState();
}

class _LanguagesListState extends ConsumerState<LanguagesList> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languages = ref.watch(languagesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          decoration: const InputDecoration(
            labelText: 'Línguas',
            hintText: 'Digite uma língua (pt, en, etc...) e pressione Enter',
          ),
          onSubmitted: (value) {
            final trimmed = value.trim();
            if (trimmed.isEmpty) return;
            final newList = List<String>.from(languages)..add(trimmed);
            ref.read(languagesProvider.notifier).state = newList;
            _controller.clear();
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: languages
              .map(
                (lang) => Chip(
                  label: Text(lang),
                  onDeleted: () {
                    final newList = List<String>.from(languages)..remove(lang);
                    ref.read(languagesProvider.notifier).state = newList;
                  },
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
