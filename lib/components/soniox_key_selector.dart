import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local_storage.dart';
import '../providers/soniox_key_provider.dart';

class SonioxKeySelector extends ConsumerStatefulWidget {
  const SonioxKeySelector({super.key});

  @override
  ConsumerState<SonioxKeySelector> createState() => _SonioxKeySelectorState();
}

class _SonioxKeySelectorState extends ConsumerState<SonioxKeySelector> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadKey();
  }

  Future<void> _loadKey() async {
    final key = await LocalStorage.getSonioxKey();
    // Initialize provider with persisted key
    ref.read(sonioxKeyProvider.notifier).state = key;
    if (key != null) {
      _controller.text = key;
    }
  }

  ElevatedButton _saveSonioxKeyButton() {
    return ElevatedButton(
      onPressed: () async {
        final key = _controller.text;
        await LocalStorage.setSonioxKey(key);
        ref.read(sonioxKeyProvider.notifier).state = key;
        setState(() {}); // trigger UI update if needed
      },
      child: const Icon(Icons.save),
    );
  }

  ElevatedButton _deleteSonioxKeyButton() {
    return ElevatedButton(
      onPressed: () async {
        await LocalStorage.setSonioxKey(null);
        ref.read(sonioxKeyProvider.notifier).state = null;
        _controller.clear();
        setState(() {});
      },
      child: const Icon(Icons.delete, color: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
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
        ],
      ),
    );
  }
}
