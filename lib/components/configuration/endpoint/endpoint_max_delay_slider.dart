import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/configuration_providers.dart';

class EndpointMaxDelaySlider extends ConsumerWidget {
  const EndpointMaxDelaySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maxInterval = ref.watch(maxIntervalProvider);
    return Row(
      children: [
        const Text('Intervalo máximo'),
        SizedBox(
          width: 200,
          child: Slider(
            min: 500,
            max: 3000,
            divisions: 25,
            value: maxInterval,
            label: '${maxInterval.round()} ms',
            onChanged: (value) {
              ref.read(maxIntervalProvider.notifier).state = value;
            },
          ),
        ),
        SizedBox(width: 64, child: Text('${maxInterval.round()} ms')),
      ],
    );
  }
}
