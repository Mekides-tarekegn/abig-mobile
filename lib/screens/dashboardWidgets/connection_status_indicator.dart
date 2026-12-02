import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/connectivity_provider.dart';

class ConnectionStatusIndicator extends ConsumerWidget {
  const ConnectionStatusIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivity = ref.watch(connectivityProvider);

    return connectivity.when(
      loading: () => _buildIndicator(icon: Icons.wifi_tethering),
      error: (_, __) => _buildIndicator(icon: Icons.portable_wifi_off),
      data: (results) {
        final isOnline = results.any(
          (result) => result != ConnectivityResult.none,
        );

        return _buildIndicator(
          icon: isOnline ? Icons.wifi_tethering : Icons.portable_wifi_off,
        );
      },
    );
  }

  Widget _buildIndicator({required IconData icon}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      padding: const EdgeInsets.all(6),
      child: Icon(icon, size: 20, color: Colors.white),
    );
  }
}
