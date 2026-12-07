/// Socket settings for live driver tracking.
///
/// TODO: put the real server URL and event names here. While [url] is still
/// the placeholder, the socket is NOT connected (polling keeps working).
class SocketConstants {
  SocketConstants._();

  /// e.g. 'http://158.220.92.206:5000'
  static const String url = 'YOUR_SOCKET_URL';

  /// Client -> server: join the driver's room after connecting.
  static const String joinEvent = 'join_driver';

  /// Server -> client: driver location / status updates.
  static const String driverUpdateEvent = 'driver_location';

  static bool get isConfigured => url.isNotEmpty && url != 'YOUR_SOCKET_URL';
}
