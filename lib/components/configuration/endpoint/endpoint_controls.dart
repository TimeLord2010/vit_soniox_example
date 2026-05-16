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
      child: LayoutBuilder(
        builder: (context, constraints) {
          var isWide = constraints.maxWidth > 650;
          if (isWide) {
            return _wideLayout(ref);
          }
          return Column(
            spacing: 10,
            children: [EndpointDetectionSwitch(), _endpointSlider(ref)],
          );
        },
      ),
    );
  }

  Row _wideLayout(WidgetRef ref) {
    return Row(
      spacing: 30,
      crossAxisAlignment: .center,
      children: [EndpointDetectionSwitch(), _endpointSlider(ref)],
    );
  }

  AnimatedCrossFade _endpointSlider(WidgetRef ref) {
    return AnimatedCrossFade(
      crossFadeState: ref.watch(endpointDetectionProvider)
          ? .showFirst
          : .showSecond,
      duration: const Duration(milliseconds: 300),
      sizeCurve: Curves.decelerate,
      firstChild: EndpointMaxDelaySlider(),
      secondChild: const SizedBox.shrink(),
    );
  }
}
