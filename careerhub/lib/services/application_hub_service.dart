import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../config/app_config.dart';

/// Wraps a SignalR connection to the CareerHub API's applications hub, so
/// the /applications screen can be told about status changes the instant
/// they happen server-side instead of waiting for a manual pull-to-refresh.
class ApplicationHubService {
  HubConnection? _connection;

  /// Builds the hub connection, registers its event handlers, and starts
  /// it. [onApplicationUpdated] is invoked every time the server raises
  /// 'ApplicationStatusUpdated' for the connected user.
  ///
  /// Connection failures are caught and logged, not rethrown — a broken
  /// real-time channel should degrade to "no live updates", never crash
  /// the screen that's trying to show applications the normal way.
  Future<void> connect(VoidCallback onApplicationUpdated) async {
    final url = '${AppConfig.apiBaseUrl}/hubs/applications';

    final connection = HubConnectionBuilder()
        .withUrl(url)
        .withAutomaticReconnect()
        .build();

    connection.on('ApplicationStatusUpdated', (_) => onApplicationUpdated());

    connection.onclose(({error}) {
      debugPrint(
        'ApplicationHubService: connection closed'
        '${error != null ? ' ($error)' : ''}',
      );
    });

    connection.onreconnecting(({error}) {
      debugPrint(
        'ApplicationHubService: reconnecting'
        '${error != null ? ' ($error)' : ''}',
      );
    });

    _connection = connection;

    try {
      await connection.start();
      debugPrint('ApplicationHubService: connected to $url');
    } on Exception catch (e) {
      debugPrint('ApplicationHubService: connection failed: $e');
      debugPrint(
        'ApplicationHubService: real-time updates are unavailable — '
        'falling back to manual refresh.',
      );
    }
  }

  /// Stops the hub connection, if one was ever started, and drops the
  /// reference so a later [connect] call starts clean.
  Future<void> disconnect() async {
    if (_connection != null) {
      await _connection!.stop();
    }
    _connection = null;
  }
}
