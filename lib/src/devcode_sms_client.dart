import 'dart:convert';
import 'package:http/http.dart' as http;

import 'models/sms_response.dart';
import 'models/balance_response.dart';
import 'exceptions/devcode_sms_exception.dart';

/// Base URL for all DevCode SMS API endpoints.
const String _kBaseUrl = 'https://devcodesms.com/developpeur';

/// The main entry point for the DevCode SMS Flutter plugin.
///
/// Create an instance with your API key and call [sendSms], [sendBulkSms],
/// or [getBalance].
///
/// ## Quick start
///
/// ```dart
/// import 'package:devcode_sms/devcode_sms.dart';
///
/// final sms = DevcodeSms(apiKey: 'YOUR_API_KEY');
///
/// // Send a single SMS
/// final result = await sms.sendSms(
///   sender: 'MonApp',
///   phone: '+237659373726',
///   message: 'Bonjour depuis Flutter!',
/// );
///
/// if (result.isSuccess) {
///   print('SMS envoyé : \${result.message}');
/// }
/// ```
///
/// Get your API key at <https://devcodesms.com/en/sign-up>.
class DevcodeSms {
  /// Your DevCode SMS API key.
  ///
  /// Obtain one at <https://devcodesms.com/en/sign-up> then visit the
  /// **API Key** section of your account.
  final String apiKey;

  /// The base URL used for all API requests.
  ///
  /// Defaults to `https://devcodesms.com/developpeur`.
  /// Override in tests or to target a staging environment.
  final String baseUrl;

  final http.Client? _httpClient;

  /// Creates a new [DevcodeSms] client.
  ///
  /// - [apiKey]: **Required.** Your DevCode SMS API key.
  /// - [httpClient]: Optional custom HTTP client, useful for unit testing.
  /// - [baseUrl]: Optional override for the API base URL.
  DevcodeSms({
    required this.apiKey,
    http.Client? httpClient,
    String? baseUrl,
  })  : _httpClient = httpClient,
        baseUrl = baseUrl ?? _kBaseUrl;

  http.Client get _client => _httpClient ?? http.Client();

  // ─────────────────────────────────────────────
  // Public API
  // ─────────────────────────────────────────────

  /// Sends an SMS to a single recipient.
  ///
  /// - [sender]: Sender ID visible to the recipient (max ~11 alphanumeric chars).
  /// - [phone]: Recipient number in international format, e.g. `+237659373726`.
  /// - [message]: Text body of the SMS.
  ///
  /// Returns a [SmsResponse]. Check [SmsResponse.isSuccess] to determine
  /// whether the message was accepted.
  ///
  /// Throws [DevcodeSmsException] on network errors, HTTP errors, or
  /// invalid (empty) parameters.
  ///
  /// ```dart
  /// final result = await sms.sendSms(
  ///   sender: 'MyApp',
  ///   phone: '+237659373726',
  ///   message: 'Your verification code is 1234.',
  /// );
  /// ```
  Future<SmsResponse> sendSms({
    required String sender,
    required String phone,
    required String message,
  }) async {
    _validateNotEmpty(sender, 'sender');
    _validateNotEmpty(phone, 'phone');
    _validateNotEmpty(message, 'message');

    final body = {
      'api_key': apiKey,
      'sender': sender,
      'phone': phone,
      'message': message,
    };

    final json = await _post('$baseUrl/Send_sms_dev', body);
    return SmsResponse.fromJson(json);
  }

  /// Sends the same SMS to multiple recipients.
  ///
  /// Calls [sendSms] once per number in [phones]. The returned list preserves
  /// the order of [phones]. Individual failures are returned as [SmsResponse]
  /// with [SmsResponse.isSuccess] == `false` rather than throwing.
  ///
  /// Throws [DevcodeSmsException] if [phones] is empty.
  ///
  /// ```dart
  /// final results = await sms.sendBulkSms(
  ///   sender: 'MyApp',
  ///   phones: ['+237659000001', '+237659000002'],
  ///   message: 'Flash sale — 20 % off today only!',
  /// );
  /// ```
  Future<List<SmsResponse>> sendBulkSms({
    required String sender,
    required List<String> phones,
    required String message,
  }) async {
    if (phones.isEmpty) {
      throw const DevcodeSmsException(
        message: 'phones list must not be empty.',
      );
    }
    final futures = phones.map(
      (phone) => sendSms(sender: sender, phone: phone, message: message),
    );
    return Future.wait(futures);
  }

  /// Returns the remaining SMS credit balance for this API key.
  ///
  /// Throws [DevcodeSmsException] on network errors or API-level failures.
  ///
  /// ```dart
  /// final balance = await sms.getBalance();
  /// if (balance.isSuccess) {
  ///   print('Remaining: \${balance.balance} SMS');
  /// }
  /// ```
  Future<BalanceResponse> getBalance() async {
    final json = await _post('$baseUrl/Solde_sms_dev', {'api_key': apiKey});
    return BalanceResponse.fromJson(json);
  }

  // ─────────────────────────────────────────────
  // Private helpers
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>> _post(
    String url,
    Map<String, String> body,
  ) async {
    final uri = Uri.parse(url);
    late http.Response response;

    try {
      response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
    } catch (e) {
      throw DevcodeSmsException(message: 'Network error: $e');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DevcodeSmsException(
        statusCode: response.statusCode,
        message: 'HTTP error \${response.statusCode}',
        rawResponse: response.body,
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is List && decoded.isNotEmpty) {
        return decoded.first as Map<String, dynamic>;
      }
      throw DevcodeSmsException(
        message: 'Unexpected response format.',
        rawResponse: response.body,
      );
    } catch (e) {
      if (e is DevcodeSmsException) rethrow;
      throw DevcodeSmsException(
        message: 'Failed to parse API response: $e',
        rawResponse: response.body,
      );
    }
  }

  void _validateNotEmpty(String value, String fieldName) {
    if (value.trim().isEmpty) {
      throw DevcodeSmsException(message: '$fieldName must not be empty.');
    }
  }
}
