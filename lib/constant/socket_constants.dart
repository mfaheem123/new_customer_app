/// Websocket settings for live driver tracking.
class SocketConstants {
  SocketConstants._();

  /// Raw websocket endpoint (bookingId & customerId are added as query params).
  static const String baseUrl =
      'wss://www.nexustechnologys.com/websocket/customer-tracking';

  static String trackingUrl(String bookingId, String customerId) =>
      '$baseUrl?bookingId=$bookingId&customerId=$customerId';

  /// Server -> client events.
  static const String eventTrackingInit = 'BOOKING_TRACKING_INIT';
  static const String eventDriverLocation = 'BOOKING_DRIVER_LOCATION_UPDATE';
  static const String eventStatusUpdate = 'BOOKING_STATUS_UPDATE';
}
