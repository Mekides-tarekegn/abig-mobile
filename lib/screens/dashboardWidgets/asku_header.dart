import 'package:flutter/material.dart';

class AskuHeader extends StatelessWidget {
  const AskuHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final headerHeight = (constraints.maxWidth * 0.14).clamp(60.0, 66.0);

        return Container(
          width: double.infinity,
          height: headerHeight,
          decoration: const BoxDecoration(color: Color(0xFF4C9B48)),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 16),
          child: const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'ASKU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextSpan(
                  text: ' Reports',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
