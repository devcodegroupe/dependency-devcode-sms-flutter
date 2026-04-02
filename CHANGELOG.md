## 1.0.0

* Initial stable release.
* `DevcodeSms` client with full API-key authentication.
* `sendSms` — send a single SMS via the DevCode SMS API.
* `sendBulkSms` — send to multiple recipients in parallel.
* `getBalance` — query remaining SMS credits.
* `SmsResponse` and `BalanceResponse` typed models with `toJson` / `fromJson`.
* `DevcodeSmsException` with `statusCode` and `rawResponse` for debugging.
* Full unit-test suite with mocked HTTP client.
* Example Flutter app included.
