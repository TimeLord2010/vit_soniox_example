import 'dart:async';

import 'package:flutter/material.dart';

class EventsList extends StatefulWidget {
  final Stream<String> stream;

  const EventsList({super.key, required this.stream});

  @override
  State<EventsList> createState() => _EventsListState();
}

class _EventsListState extends State<EventsList> {
  final List<String> _events = [];

  StreamSubscription<String>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscribe(widget.stream);
  }

  void _subscribe(Stream<String> stream) {
    _subscription?.cancel();
    _subscription = stream.listen((data) {
      final timestamp = DateTime.now()
          .toIso8601String()
          .split('T')[1]
          .split('.')[0];
      final entry = '$timestamp - $data';
      setState(() {
        _events.insert(0, entry);
        if (_events.length > 50) {
          _events.removeLast();
        }
      });
    });
  }

  @override
  void didUpdateWidget(covariant EventsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stream != widget.stream) {
      _subscribe(widget.stream);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _events.length,
      itemBuilder: (context, index) {
        final event = _events[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0),
          child: Text(event, style: Theme.of(context).textTheme.bodySmall),
        );
      },
    );
  }
}
