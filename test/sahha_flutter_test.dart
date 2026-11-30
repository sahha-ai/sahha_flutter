import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahha_flutter/sahha_flutter.dart';

void main() {
  const MethodChannel channel = MethodChannel('sahha_flutter');

  TestWidgetsFlutterBinding.ensureInitialized();

  void mockChannel(Future<Object?>? Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, handler);
  }

  tearDown(() => mockChannel((_) => null));

  group('getDemographic', () {
    test('resolves with the JSON the native bridge returns', () async {
      const json = '{"gender":"female","birthDate":"1990-01-01"}';
      mockChannel((call) async {
        expect(call.method, 'getDemographic');
        return json;
      });

      expect(await SahhaFlutter.getDemographic(), json);
    });

    test('resolves with null when no demographic is stored', () async {
      // Both native bridges answer the no-data case with a null result.
      mockChannel((call) async => null);

      expect(await SahhaFlutter.getDemographic(), isNull);
    });

    test('throws the PlatformException for an SDK error', () async {
      mockChannel((call) async {
        throw PlatformException(code: 'Sahha Error', message: 'Not signed in');
      });

      await expectLater(
        SahhaFlutter.getDemographic(),
        throwsA(
          isA<PlatformException>()
              .having((e) => e.code, 'code', 'Sahha Error')
              .having((e) => e.message, 'message', 'Not signed in'),
        ),
      );
    });
  });
}
