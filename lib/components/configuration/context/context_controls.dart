import 'package:flutter/material.dart';
import 'package:soniox_sandbox/components/configuration/context/context_text.dart';
import 'package:soniox_sandbox/components/configuration/context/terms_selector.dart';
import 'package:soniox_sandbox/components/core/vit_card.dart';

class ContextControls extends StatelessWidget {
  const ContextControls({super.key});

  @override
  Widget build(BuildContext context) {
    return VitCard(
      title: 'Contexto',
      child: Column(spacing: 20, children: [ContextText(), TermsSelector()]),
    );
  }
}
