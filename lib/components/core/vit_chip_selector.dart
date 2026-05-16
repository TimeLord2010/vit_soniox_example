import 'package:flutter/material.dart';

class VitChipSelector extends StatefulWidget {
  const VitChipSelector({
    super.key,
    required this.decoration,
    required this.onValue,
    required this.onRemove,
    required this.values,
  });

  final InputDecoration decoration;
  final void Function(String value) onValue;
  final void Function(String value) onRemove;
  final List<String> values;

  @override
  State<VitChipSelector> createState() => _VitChipSelectorState();
}

class _VitChipSelectorState extends State<VitChipSelector> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          decoration: widget.decoration,
          onSubmitted: (value) {
            final trimmed = value.trim();
            if (trimmed.isEmpty) return;
            widget.onValue(trimmed);
            _controller.clear();
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: widget.values.map((x) {
            return Chip(label: Text(x), onDeleted: () => widget.onRemove(x));
          }).toList(),
        ),
      ],
    );
  }
}
