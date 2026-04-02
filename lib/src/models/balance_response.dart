/// Represents the response from the DevCode SMS **check balance** endpoint.
///
/// ```dart
/// final balance = await sms.getBalance();
/// if (balance.isSuccess) {
///   print('You have ${balance.balance} SMS credits remaining.');
/// }
/// ```
class BalanceResponse {
  /// HTTP-like status code returned by the API (e.g. `200` for success).
  final int status;

  /// Short status string returned by the API.
  final String code;

  /// Remaining SMS credits on the account.
  final int balance;

  /// Human-readable result message from the API.
  final String message;

  /// `true` when [status] is `200`.
  bool get isSuccess => status == 200;

  /// Creates a [BalanceResponse].
  const BalanceResponse({
    required this.status,
    required this.code,
    required this.balance,
    required this.message,
  });

  /// Deserialises a [BalanceResponse] from the raw API JSON map.
  ///
  /// Handles both `"solde"` and `"balance"` field names for forward
  /// compatibility.
  factory BalanceResponse.fromJson(Map<String, dynamic> json) {
    final rawBalance =
        json['solde'] ?? json['balance'] ?? json['credit'] ?? 0;

    int parsedBalance = 0;
    if (rawBalance is int) {
      parsedBalance = rawBalance;
    } else if (rawBalance is double) {
      parsedBalance = rawBalance.toInt();
    } else {
      parsedBalance = int.tryParse(rawBalance.toString()) ?? 0;
    }

    return BalanceResponse(
      status: _parseInt(json['status']),
      code: (json['code'] ?? json['status'] ?? '').toString(),
      balance: parsedBalance,
      message: (json['message'] ?? json['ressage'] ?? '').toString(),
    );
  }

  /// Serialises this response to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'status': status,
        'code': code,
        'balance': balance,
        'message': message,
      };

  @override
  String toString() =>
      'BalanceResponse(status: $status, balance: $balance, message: $message)';
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}
