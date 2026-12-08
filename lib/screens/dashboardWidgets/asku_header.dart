import 'package:flutter/material.dart';

class AskuHeader extends StatelessWidget {
  const AskuHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final headerHeight = (constraints.maxWidth * 0.130).clamp(55.0, 60.0);

        return Container(
          width: double.infinity,
          height: headerHeight,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(2),
              bottomRight: Radius.circular(2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/logos/asku_header_banner1.png',
            width: double.infinity,
            height: headerHeight,
            fit: BoxFit.fill,
          ),
        );
      },
    );
  }
}
