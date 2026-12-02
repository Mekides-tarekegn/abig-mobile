import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/connectivity_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final connectivityProvider = StreamProvider<List<ConnectivityResult>>((
  ref,
) async* {
  final service = ref.watch(connectivityServiceProvider);

  // Check the current connection when the provider starts.
  yield await service.checkConnectivity();

  // Then listen for future connectivity changes.
  yield* service.onConnectivityChanged;
});
