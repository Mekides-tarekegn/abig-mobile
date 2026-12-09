import 'package:flutter/material.dart';

class AskuHeader extends StatelessWidget {
  const AskuHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final headerHeight = (constraints.maxWidth * 0.14).clamp(64.0, 70.0);

        return Container(
          width: double.infinity,
          height: headerHeight,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFF4C9B48), width: 2),
            ),
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 12, top: 4, bottom: 6),
          child: Image.asset(
            'assets/logos/asku-logo.png',
            height: headerHeight - 10,
            fit: BoxFit.contain,
          ),
        );
      },
    );
  }
}
