import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soniox_sandbox/components/configuration/endpoint/endpoint_max_delay_slider.dart';

import '../../../providers/configuration_providers.dart';
import '../../core/vit_card.dart';
import 'endpoint_detection_switch.dart';

class EndpointControls extends ConsumerWidget {
  const EndpointControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return VitCard(
      title: 'Fim de fala',
      child: Row(
        spacing: 30,
        crossAxisAlignment: .center,
        children: [
          EndpointDetectionSwitch(),
          AnimatedCrossFade(
            crossFadeState: ref.watch(endpointDetectionProvider)
                ? .showFirst
                : .showSecond,
            duration: const Duration(milliseconds: 300),
            sizeCurve: Curves.decelerate,
            firstChild: EndpointMaxDelaySlider(),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
