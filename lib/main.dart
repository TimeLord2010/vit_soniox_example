import 'package:flutter/material.dart';
import 'package:soniox_sandbox/repositories/soniox_websocket.dart';

import 'local_storage.dart';
import 'locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  runApp(const MyApp());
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

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _controller = TextEditingController();
  String? _savedKey;

  SonioxWebsocket? _webSocket;

  bool get isConnected => _webSocket?.isConnected ?? false;

  @override
  void initState() {
    super.initState();
    _loadKey();
  }

  Future<void> _loadKey() async {
    final key = await LocalStorage.getSonioxKey();
    setState(() {
      _savedKey = key;
      if (key != null) {
        _controller.text = key;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 8,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(labelText: 'Soniox Key'),
                  ),
                ),
                _saveSonioxKeyButton(),
                _deleteSonioxKeyButton(),
              ],
            ),
            if (_savedKey != null) Text('Saved key: $_savedKey'),
            Divider(),
            if (isConnected)
              Text('Server connected!', style: TextStyle(color: Colors.green))
            else
              ElevatedButton(
                onPressed: _savedKey == null
                    ? null
                    : () {
                        _webSocket?.dispose();
                        var websocket = _webSocket = SonioxWebsocket(
                          sonioxKey: _savedKey!,
                        );
                        websocket.addListener(_updateUI);
                        websocket.connect();
                      },
                child: Text('Connect to server'),
              ),
          ],
        ),
      ),
    );
  }

  ElevatedButton _deleteSonioxKeyButton() {
    return ElevatedButton(
      onPressed: () async {
        await LocalStorage.setSonioxKey(null);
        _controller.clear();
        setState(() {
          _savedKey = null;
        });
      },
      child: Icon(Icons.delete, color: Colors.red),
    );
  }

  ElevatedButton _saveSonioxKeyButton() {
    return ElevatedButton(
      onPressed: () async {
        final key = _controller.text;
        await LocalStorage.setSonioxKey(key);
        setState(() {
          _savedKey = key;
        });
      },
      child: Icon(Icons.save),
    );
  }

  void _updateUI() {
    setState(() {});
  }
}
