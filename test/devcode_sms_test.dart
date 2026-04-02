import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:devcode_sms/devcode_sms.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockHttpClient mockClient;
  late DevcodeSms sms;

  const testApiKey = 'test_api_key_123';

  setUp(() {
    mockClient = MockHttpClient();
    sms = DevcodeSms(apiKey: testApiKey, httpClient: mockClient);
    registerFallbackValue(Uri());
  });

  // ─── sendSms ───────────────────────────────────────────────

  group('sendSms', () {
    test('returns SmsResponse on success', () async {
      when(() => mockClient.post(any(),
              headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async => http.Response(
              jsonEncode({'status': 200, 'code': 'Success', 'message': 'SMS sent'}),
              200));

      final result = await sms.sendSms(
        sender: 'TestApp',
        phone: '+237659373726',
        message: 'Hello!',
      );

      expect(result.isSuccess, isTrue);
      expect(result.code, 'Success');
    });

    test('throws DevcodeSmsException on HTTP error', () async {
      when(() => mockClient.post(any(),
              headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async => http.Response('Unauthorized', 401));

      expect(
        () => sms.sendSms(sender: 'App', phone: '+237000', message: 'Hi'),
        throwsA(isA<DevcodeSmsException>()),
      );
    });

    test('throws on empty sender', () {
      expect(
        () => sms.sendSms(sender: '', phone: '+237000', message: 'Hi'),
        throwsA(isA<DevcodeSmsException>()),
      );
    });

    test('throws on empty phone', () {
      expect(
        () => sms.sendSms(sender: 'App', phone: '', message: 'Hi'),
        throwsA(isA<DevcodeSmsException>()),
      );
    });

    test('throws on empty message', () {
      expect(
        () => sms.sendSms(sender: 'App', phone: '+237000', message: ''),
        throwsA(isA<DevcodeSmsException>()),
      );
    });
  });

  // ─── getBalance ────────────────────────────────────────────

  group('getBalance', () {
    test('parses balance correctly', () async {
      when(() => mockClient.post(any(),
              headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async => http.Response(
              jsonEncode({
                'status': 200,
                'code': 'Success',
                'solde': 150,
                'message': 'OK'
              }),
              200));

      final result = await sms.getBalance();

      expect(result.isSuccess, isTrue);
      expect(result.balance, 150);
    });

    test('throws on network failure', () async {
      when(() => mockClient.post(any(),
              headers: any(named: 'headers'), body: any(named: 'body')))
          .thenThrow(Exception('No internet'));

      expect(() => sms.getBalance(), throwsA(isA<DevcodeSmsException>()));
    });
  });

  // ─── sendBulkSms ───────────────────────────────────────────

  group('sendBulkSms', () {
    test('sends to all numbers', () async {
      when(() => mockClient.post(any(),
              headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async => http.Response(
              jsonEncode({'status': 200, 'code': 'Success', 'message': 'sent'}),
              200));

      final results = await sms.sendBulkSms(
        sender: 'App',
        phones: ['+237659000001', '+237659000002'],
        message: 'Bulk test',
      );

      expect(results.length, 2);
      expect(results.every((r) => r.isSuccess), isTrue);
    });

    test('throws on empty phones list', () {
      expect(
        () => sms.sendBulkSms(sender: 'App', phones: [], message: 'Hi'),
        throwsA(isA<DevcodeSmsException>()),
      );
    });
  });
}
