# devcode_sms

A Flutter plugin for the [DevCode SMS API](https://devcodesms.com/en/documentation).  
Easily send SMS messages and check your balance from any Flutter application.

---

## Features

- ✉️ **Send a single SMS** to any phone number
- 📦 **Bulk SMS** — send the same message to multiple recipients
- 💳 **Check balance** — query remaining SMS credits
- 🧪 **Fully testable** — injectable HTTP client for unit tests
- 🛡️ **Typed exceptions** — `DevcodeSmsException` with status codes

---

## Getting started

### 1. Add the dependency

```yaml
dependencies:
  devcode_sms: ^0.0.1
```

### 2. Get your API key

1. Create an account at [devcodesms.com](https://devcodesms.com/en/sign-up)
2. Subscribe to an SMS plan
3. Generate your API key in the **"API Key"** section

---

## Usage

### Initialize the client

```dart
import 'package:devcode_sms/devcode_sms.dart';

final sms = DevcodeSms(apiKey: 'YOUR_API_KEY');
```

### Send an SMS

```dart
try {
  final result = await sms.sendSms(
    sender: 'MyApp',          // Sender ID (max ~11 chars)
    phone: '+237659373726',   // International format
    message: 'Hello from Flutter!',
  );

  if (result.isSuccess) {
    print('Sent! ${result.message}');
  } else {
    print('Failed: ${result.message}');
  }
} on DevcodeSmsException catch (e) {
  print('Error ${e.statusCode}: ${e.message}');
}
```

### Send bulk SMS

```dart
final results = await sms.sendBulkSms(
  sender: 'MyApp',
  phones: ['+237659000001', '+237659000002', '+237659000003'],
  message: 'Promotional offer just for you!',
);

for (final r in results) {
  print('${r.isSuccess ? "✅" : "❌"} ${r.message}');
}
```

### Check balance

```dart
final balance = await sms.getBalance();

if (balance.isSuccess) {
  print('Remaining credits: ${balance.balance} SMS');
}
```

---

## Error handling

All API methods throw `DevcodeSmsException` on failure:

| Property | Description |
|---|---|
| `message` | Human-readable description |
| `statusCode` | HTTP status code (null for network errors) |
| `rawResponse` | Raw body from the server (for debugging) |

```dart
try {
  await sms.sendSms(...);
} on DevcodeSmsException catch (e) {
  print('Code: ${e.statusCode}, Message: ${e.message}');
}
```

---

## Testing

The client accepts an optional `httpClient` parameter for easy mocking:

```dart
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

class MockHttpClient extends Mock implements http.Client {}

final mockClient = MockHttpClient();
final sms = DevcodeSms(apiKey: 'test', httpClient: mockClient);
```

Run the tests:

```bash
flutter test
```

---

## API Reference

### `DevcodeSms`

| Constructor parameter | Type | Required | Description |
|---|---|---|---|
| `apiKey` | `String` | ✅ | Your DevCode SMS API key |
| `httpClient` | `http.Client?` | No | Custom HTTP client (testing) |
| `baseUrl` | `String?` | No | Override base URL (testing) |

### Methods

| Method | Returns | Description |
|---|---|---|
| `sendSms(sender, phone, message)` | `Future<SmsResponse>` | Send a single SMS |
| `sendBulkSms(sender, phones, message)` | `Future<List<SmsResponse>>` | Send to multiple recipients |
| `getBalance()` | `Future<BalanceResponse>` | Check remaining credits |

---

## Support

- 📧 support@devcodesms.com
- 📞 (+237) 659 373 726
- 🌐 [devcodesms.com](https://devcodesms.com)
