import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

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

  bool get isConnected => _webSocket?.isConnected ?? false;

  @override
  void dispose() {
    _webSocket?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final savedKey = ref.watch(sonioxKeyProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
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
          ),
          Gap(5),
          IconButton(
            icon: Icon(
              isConnected ? Icons.wifi_off : Icons.wifi,
              color: isConnected ? Colors.red : null,
            ),
            onPressed: isConnected
                ? () async {
                    _webSocket?.disconnect();
                    _webSocket?.dispose();
                    _webSocket = null;
                    setState(() {});
                  }
                : (savedKey == null || savedKey.isEmpty
                      ? null
                      : () async {
                          _webSocket?.dispose();
                          _webSocket = SonioxWebsocket(sonioxKey: savedKey);
                          _webSocket!.addListener(() => setState(() {}));
                          _webSocket!.connect();
                          setState(() {});
                        }),
          ),
          Gap(10),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [],
        ),
      ),
    );
  }
}
