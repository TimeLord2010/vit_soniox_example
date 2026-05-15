import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:record/record.dart';
import 'package:soniox_sandbox/components/configuration/diarization_switch.dart';
import 'package:soniox_sandbox/components/configuration/endpoint_detection_switch.dart';
import 'package:soniox_sandbox/components/configuration/languages_list.dart';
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
          _deviceSelector(),
          Gap(5),
          _apiKeyButton(),
          Gap(5),
          _connectButton(),
          Gap(10),
        ],
      ),
      body: Padding(padding: const EdgeInsets.all(10.0), child: _content()),
    );
  }

  Widget _content() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color.fromARGB(150, 137, 124, 124),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(10),
            color: const Color.fromARGB(100, 231, 231, 231),
          ),
          padding: .all(10),
          child: Row(
            spacing: 40,
            children: [
              EndpointDetectionSwitch(),
              DiarizationSwitch(),
              LanguagesList(),
            ],
          ),
        ),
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
            finalTranscriptionStream:
                _webSocket?.finalTranscription ?? Stream.empty(),
            nonFinalTranscriptionStream:
                _webSocket?.nonFinaltranscription ?? Stream.empty(),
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
                        endpointDetection: ref.read(endpointDetectionProvider),
                        speakerDiarization: ref.read(diarizationProvider),
                        languageHints: languages,
                        languageStrict: languages.isNotEmpty,
                      ),
                    );
                    _webSocket!.addListener(() => setState(() {}));
                    _webSocket!.connect();
                    setState(() {});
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

  Widget _deviceSelector() {
    List<InputDevice> devices = _recorder.devices;
    final selectedDevice = ref.watch(selectedDeviceProvider);
    return DropdownButton<InputDevice?>(
      items: [
        for (var device in devices)
          DropdownMenuItem(value: device, child: Text(device.label)),
      ],
      onChanged: (value) {
        ref.read(selectedDeviceProvider.notifier).state = value;
        setState(() {});
      },
      value: selectedDevice,
    );
  }
}
