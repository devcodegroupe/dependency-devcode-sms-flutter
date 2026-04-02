/// Exception thrown when the DevCode SMS API returns an error,
/// or when a network or parsing issue occurs.
///
/// ```dart
/// try {
///   await sms.sendSms(sender: 'App', phone: '+237...', message: 'Hi');
/// } on DevcodeSmsException catch (e) {
///   print('Error ${e.statusCode}: ${e.message}');
/// }
/// ```
class DevcodeSmsException implements Exception {
  /// HTTP status code returned by the API, or `null` for network-level errors.
  final int? statusCode;

  /// Human-readable error message.
  final String message;

  /// Raw response body from the server, useful for debugging.
  final String? rawResponse;

  /// Creates a [DevcodeSmsException].
  const DevcodeSmsException({
    required this.message,
    this.statusCode,
    this.rawResponse,
  });

  @override
  String toString() =>
      'DevcodeSmsException(statusCode: $statusCode, message: $message)';
}
