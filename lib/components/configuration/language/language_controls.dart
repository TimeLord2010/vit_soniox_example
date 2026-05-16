import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/components/configuration/language/language_identification_switch.dart';
import 'package:soniox_sandbox/components/core/vit_card.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

import 'language_strict_switch.dart';
import 'languages_list.dart';

class LanguageControls extends ConsumerWidget {
  const LanguageControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var languages = ref.watch(languagesProvider);
    var hasLanguages = languages.isNotEmpty;
    return VitCard(
      title: 'Língua',
      child: Row(
        spacing: 20,
        children: [
          Expanded(child: LanguagesList()),
          AnimatedCrossFade(
            crossFadeState: hasLanguages ? .showFirst : .showSecond,
            duration: Duration(milliseconds: 300),
            sizeCurve: Curves.decelerate,
            firstChild: Row(children: [_divider(), LanguageStrictSwitch()]),
            secondChild: SizedBox.shrink(),
          ),
          LanguageIdentificationSwitch(),
        ],
      ),
    );
  }

  Container _divider() {
    return Container(
      height: 50,
      width: 2,
      color: const Color.fromARGB(255, 89, 89, 89),
      margin: .only(right: 20),
    );
  }
}
