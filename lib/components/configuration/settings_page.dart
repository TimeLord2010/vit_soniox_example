import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/components/configuration/context/context_controls.dart';
import 'package:soniox_sandbox/components/configuration/device_selector.dart';
import 'package:soniox_sandbox/components/configuration/endpoint/endpoint_controls.dart';
import 'package:soniox_sandbox/components/configuration/language/language_controls.dart';
import 'package:soniox_sandbox/l10n/app_localizations.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';
import 'package:soniox_sandbox/repositories/recorder_repository.dart';

import 'diarization_switch.dart';

class SettingsPage extends ConsumerWidget {
  final RecorderRepository recorder;
  const SettingsPage({super.key, required this.recorder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settings),
        actions: [
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language),
            onSelected: (locale) =>
                ref.read(localeProvider.notifier).state = locale,
            itemBuilder: (context) => [
              const PopupMenuItem(value: Locale('en'), child: Text('English')),
              const PopupMenuItem(
                value: Locale('pt'),
                child: Text('Português'),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: .start,
          spacing: 20,
          children: [
            Row(
              children: [
                Expanded(child: DeviceSelector(recorder: recorder)),
                DiarizationSwitch(),
              ],
            ),
            Row(
              spacing: 20,
              children: [
                Expanded(child: EndpointControls()),
                Expanded(child: LanguageControls()),
              ],
            ),
            ContextControls(),
          ],
        ),
      ),
    );
  }
}
