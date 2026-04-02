/// DevCode SMS — Flutter plugin for the DevCode SMS API.
///
/// Usage:
/// ```dart
/// import 'package:devcode_sms/devcode_sms.dart';
///
/// final client = DevcodeSms(apiKey: 'YOUR_API_KEY');
///
/// // Send an SMS
/// final result = await client.sendSms(
///   sender: 'MyApp',
///   phone: '+237659373726',
///   message: 'Hello from Flutter!',
/// );
///
/// // Check balance
/// final balance = await client.getBalance();
/// ```
library devcode_sms;

export 'src/devcode_sms_client.dart';
export 'src/models/sms_response.dart';
export 'src/models/balance_response.dart';
export 'src/exceptions/devcode_sms_exception.dart';
