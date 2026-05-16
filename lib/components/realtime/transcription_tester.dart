import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:soniox_sandbox/components/configuration/settings_page.dart';
import 'package:soniox_sandbox/components/realtime/transcription_viewer.dart';
import 'package:soniox_sandbox/providers/configuration_providers.dart';

import '../../data/soniox_session_config.dart';
import '../../local_storage.dart';
import '../../providers/selected_device_provider.dart';
import '../../providers/soniox_key_provider.dart';
import '../../repositories/recorder_repository.dart';
import '../../repositories/soniox_websocket.dart';
import '../soniox_key_selector.dart';
import 'events_list.dart';

class TranscriptionTester extends ConsumerStatefulWidget {
  const TranscriptionTester({super.key});

  @override
  ConsumerState<TranscriptionTester> createState() => _State();
}

class _State extends ConsumerState<TranscriptionTester> {
  SonioxWebsocket? _webSocket;
  final _recorder = RecorderRepository();

  bool get isConnected => _webSocket?.isConnected ?? false;

  @override
  void initState() {
    _loadKey();
    _recorder.listInputDevices().then((_) {
      // If no device is selected yet and we have devices, select the first one.
      if (ref.read(selectedDeviceProvider) == null &&
          _recorder.devices.isNotEmpty) {
        ref.read(selectedDeviceProvider.notifier).state = _recorder.devices[0];
      }
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        setState(() {});
      });
    });
    super.initState();
  }

  Future<void> _loadKey() async {
    final key = await LocalStorage.getSonioxKey();
    ref.read(sonioxKeyProvider.notifier).state = key;
  }

  @override
  void dispose() {
    _webSocket?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Testador de transcrição'),
        actions: [
          _apiKeyButton(),
          Gap(5),
          _connectButton(),
          Gap(5),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsPage(recorder: _recorder),
                ),
              );
            },
          ),
          Gap(10),
        ],
      ),
      body: Padding(padding: const EdgeInsets.all(10.0), child: _content()),
    );
  }

  Widget _content() {
    return Column(
      children: [
        SizedBox.shrink(),
        Gap(10),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              Expanded(flex: 2, child: _transcriptionPanel()),
              VerticalDivider(),
              Expanded(child: _eventsPanel()),
            ],
          ),
        ),
      ],
    );
  }

  Column _transcriptionPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transcrição',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Expanded(
          child: TranscriptionViewer(
            transcriptionStream: _webSocket?.transcription ?? Stream.empty(),
          ),
        ),
      ],
    );
  }

  Widget _eventsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Eventos do WebSocket',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Expanded(
          child: EventsList(
            stream: _webSocket?.rawMessages ?? Stream<String>.empty(),
          ),
        ),
      ],
    );
  }

  IconButton _apiKeyButton() {
    return IconButton(
      icon: const Icon(Icons.vpn_key),
      onPressed: isConnected
          ? null
          : () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text('Mudar chave do soniox'),
                  contentPadding: EdgeInsets.zero,
                  content: const SonioxKeySelector(),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Fechar'),
                    ),
                  ],
                ),
              );
            },
    );
  }

  IconButton _connectButton() {
    final savedKey = ref.watch(sonioxKeyProvider);
    debugPrint('Saved key: $savedKey');
    return IconButton(
      icon: Icon(
        isConnected ? Icons.wifi_off : Icons.wifi,
        color: isConnected ? Colors.red : null,
      ),
      onPressed: isConnected
          ? () async {
              _recorder.stop();
              _recorder.reset();
              _webSocket?.disconnect();
              _webSocket?.dispose();
              _webSocket = null;
              setState(() {});
            }
          : (savedKey == null || savedKey.isEmpty
                ? null
                : () async {
                    _webSocket?.dispose();
                    List<String> languages = ref.read(languagesProvider);
                    var soniox = _webSocket = SonioxWebsocket(
                      SonioxSessionConfig(
                        apiKey: savedKey,
                        audio: AudioConfig.pcms16le(),
                        speakerDiarization: ref.read(diarizationProvider),
                        endpointDetection: ref.read(endpointDetectionProvider),
                        maxEndpointDelayMs: ref
                            .read(maxIntervalProvider)
                            .toInt(),
                        languageHints: languages,
                        languageStrict: languages.isNotEmpty
                            ? ref.read(languageStrictProvider)
                            : false,
                        languageIdentification: ref.read(
                          languageIdentificationProvider,
                        ),
                        context: SessionContext(
                          text: ref.read(textProvider),
                          terms: ref.read(termsProvider),
                        ),
                      ),
                    );
                    _webSocket!.addListener(() => setState(() {}));
                    _webSocket!.connect();
                    setState(() {});
                    _recorder.reset();
                    _recorder.recordStream.listen((data) {
                      soniox.addAudio(data);
                    });
                    Future.delayed(Duration(seconds: 1), () {
                      _recorder.selectedDevice = ref.watch(
                        selectedDeviceProvider,
                      );
                      _recorder.start();
                    });
                  }),
    );
  }
}
