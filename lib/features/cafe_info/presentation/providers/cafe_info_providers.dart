import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Launches an external [uri] in an external browser or native application.
typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);

/// Provides an injectable launcher for external Google Maps and Review links.
final externalUrlLauncherProvider = Provider<ExternalUrlLauncher>((ref) {
  return (Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
});

/// Returns `true` when [results] indicates there is no active network transport.
bool isConnectivityOffline(List<ConnectivityResult> results) {
  return results.isEmpty ||
      results.every((result) => result == ConnectivityResult.none);
}

/// Emits the live offline status (`true` when offline) for Cafe Info screens.
///
/// Falls back to online (`false`) if the platform connectivity plugin is
/// unavailable (for example, in widget tests without mocked method channels).
final cafeInfoOfflineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  try {
    final initial = await connectivity.checkConnectivity();
    yield isConnectivityOffline(initial);

    await for (final results in connectivity.onConnectivityChanged) {
      yield isConnectivityOffline(results);
    }
  } catch (_) {
    yield false;
  }
});
