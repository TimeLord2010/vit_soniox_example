import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:soniox_sandbox/components/transcription_viewer.dart';
import 'package:soniox_sandbox/data/soniox_session_config.dart';
import 'package:soniox_sandbox/local_storage.dart';
import 'package:soniox_sandbox/repositories/recorder_repository.dart';

import 'components/events_list.dart';
import 'components/soniox_key_selector.dart';
import 'locator.dart';
import 'providers/soniox_key_provider.dart';
import 'repositories/soniox_websocket.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'Soniox sandbox'),
    );
  }
}

class MyHomePage extends ConsumerStatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  ConsumerState<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends ConsumerState<MyHomePage> {
  SonioxWebsocket? _webSocket;
  final RecorderRepository _recorder = RecorderRepository();

  bool get isConnected => _webSocket?.isConnected ?? false;

  @override
  void initState() {
    _loadKey();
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
        title: Text(widget.title),
        actions: [_apiKeyButton(), Gap(5), _connectButton(), Gap(10)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Eventos do WebSocket',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Expanded(
                    child: EventsList(
                      stream: _webSocket?.rawMessages ?? Stream<String>.empty(),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transcrição',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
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
              ),
            ),
          ],
        ),
      ),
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
                      child: const Text('Close'),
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
                    var soniox = _webSocket = SonioxWebsocket(
                      SonioxSessionConfig(
                        apiKey: savedKey,
                        audio: AudioConfig.pcms16le(),
                        endpointDetection: true,
                      ),
                    );
                    _webSocket!.addListener(() => setState(() {}));
                    _webSocket!.connect();
                    setState(() {});
                    _recorder.recordStream.listen((data) {
                      soniox.addAudio(data);
                    });
                    Future.delayed(Duration(seconds: 1), () {
                      _recorder.start();
                    });
                  }),
    );
  }
}
