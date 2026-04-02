/// Represents the response from the DevCode SMS **send SMS** endpoint.
///
/// Use [isSuccess] as the primary way to determine the outcome:
///
/// ```dart
/// final result = await sms.sendSms(...);
/// if (result.isSuccess) {
///   print('Delivered: ${result.message}');
/// }
/// ```
class SmsResponse {
  /// HTTP-like status code returned by the API (e.g. `200` for success).
  final int status;

  /// Short status string returned by the API (e.g. `"Success"`, `"Erreur"`).
  final String code;

  /// Human-readable result message from the API.
  final String message;

  /// `true` when [status] is `200`, indicating the SMS was accepted.
  bool get isSuccess => status == 200;

  /// Creates a [SmsResponse].
  const SmsResponse({
    required this.status,
    required this.code,
    required this.message,
  });

  /// Deserialises an [SmsResponse] from the raw API JSON map.
  factory SmsResponse.fromJson(Map<String, dynamic> json) {
    return SmsResponse(
      status: _parseInt(json['status']),
      code: (json['code'] ?? json['status'] ?? '').toString(),
      // The DevCode SMS API uses both "message" and "ressage" keys
      message: (json['message'] ?? json['ressage'] ?? '').toString(),
    );
  }

  /// Serialises this response to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'status': status,
        'code': code,
        'message': message,
      };

  @override
  String toString() =>
      'SmsResponse(status: $status, code: $code, message: $message)';
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}
