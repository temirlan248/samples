import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_channels_demo/src/native_channels.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  group('MethodChannel', () {
    tearDown(() => messenger.setMockMethodCallHandler(DeviceApi.channel, null));

    test('возвращает заряд', () async {
      messenger.setMockMethodCallHandler(DeviceApi.channel, (call) async {
        expect(call.method, 'batteryLevel');
        return 87;
      });

      expect(await const DeviceApi().batteryLevel(), 87);
    });

    test('result.error превращается в PlatformException с кодом', () async {
      messenger.setMockMethodCallHandler(
        DeviceApi.channel,
        (call) async => throw PlatformException(code: 'DEMO_ERROR'),
      );

      await expectLater(
        const DeviceApi().failOnPurpose(),
        throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', 'DEMO_ERROR'),
        ),
      );
    });

    test('Map из канала превращается в модель', () async {
      messenger.setMockMethodCallHandler(
        DeviceApi.channel,
        (call) async => {'manufacturer': 'Google', 'model': 'Pixel', 'sdk': 36},
      );

      final info = await const DeviceApi().deviceInfo();
      expect(
        (info.manufacturer, info.model, info.sdk),
        ('Google', 'Pixel', 36),
      );
    });

    test('неверный тип поля: FormatException на границе', () async {
      messenger.setMockMethodCallHandler(
        DeviceApi.channel,
        (call) async => {
          'manufacturer': 'Google',
          'model': 'Pixel',
          'sdk': '36',
        },
      );

      await expectLater(const DeviceApi().deviceInfo(), throwsFormatException);
    });

    test('поток выбирает канал и метод', () async {
      final calls = <String>[];
      Future<Object?> handler(MethodCall call) async {
        calls.add(call.method);
        return {'count': 4, 'thread': 'test'};
      }

      messenger
        ..setMockMethodCallHandler(DeviceApi.channel, handler)
        ..setMockMethodCallHandler(DeviceApi.heavyChannel, handler);
      addTearDown(
        () => messenger.setMockMethodCallHandler(DeviceApi.heavyChannel, null),
      );

      for (final thread in NativeThread.values) {
        final result = await const DeviceApi().countPrimes(10, thread);
        expect(result.count, 4);
      }
      expect(calls, [
        'countPrimesOnMain',
        'countPrimesOnExecutor',
        'countPrimes',
      ]);
    });

    test('без обработчика приходит MissingPluginException', () async {
      await expectLater(
        const DeviceApi().batteryLevel(),
        throwsA(isA<MissingPluginException>()),
      );
    });
  });

  group('EventChannel', () {
    tearDown(
      () => messenger.setMockStreamHandler(AccelerometerApi.channel, null),
    );

    test('события приходят, cancel доходит до натива', () async {
      var cancelled = false;
      messenger.setMockStreamHandler(
        AccelerometerApi.channel,
        MockStreamHandler.inline(
          onListen: (arguments, events) =>
              events.success(Float64List.fromList([1, 2, 3])),
          onCancel: (arguments) => cancelled = true,
        ),
      );

      // first сам отменяет подписку после первого события.
      final value = await const AccelerometerApi().watch().first;
      await pumpEventQueue();

      expect((value.x, value.y, value.z), (1.0, 2.0, 3.0));
      expect(cancelled, isTrue);
    });

    test('EventSink.error приходит ошибкой стрима', () async {
      messenger.setMockStreamHandler(
        AccelerometerApi.channel,
        MockStreamHandler.inline(
          onListen: (arguments, events) => events.error(code: 'NO_SENSOR'),
        ),
      );

      await expectLater(
        const AccelerometerApi().watch(sensorMissing: true),
        emitsError(
          isA<PlatformException>().having((e) => e.code, 'code', 'NO_SENSOR'),
        ),
      );
    });
  });

  group('BasicMessageChannel', () {
    test('Dart пишет, натив отвечает', () async {
      messenger.setMockDecodedMessageHandler<String?>(
        ChatApi.channel,
        (message) async => 'эхо: $message',
      );
      addTearDown(
        () => messenger.setMockDecodedMessageHandler<String?>(
          ChatApi.channel,
          null,
        ),
      );

      expect(await const ChatApi().send('привет'), 'эхо: привет');
    });

    test('натив пишет, Dart отвечает', () async {
      const ChatApi().listen((message) => 'ответ на $message');
      addTearDown(const ChatApi().stopListening);

      const codec = StringCodec();
      String? reply;
      await messenger.handlePlatformMessage(
        ChatApi.channel.name,
        codec.encodeMessage('вопрос'),
        (data) => reply = codec.decodeMessage(data),
      );

      expect(reply, 'ответ на вопрос');
    });
  });
}
