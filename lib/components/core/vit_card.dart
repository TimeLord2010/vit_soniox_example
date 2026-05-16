import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class VitCard extends StatelessWidget {
  const VitCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(title, style: TextStyle(fontWeight: .bold, fontSize: 18)),
            Gap(10),
            child,
          ],
        ),
      ),
    );
  }
}
