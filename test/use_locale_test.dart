import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useLocale', () {
    testWidgets('returns the locale from Localizations', (tester) async {
      late Locale result;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: HookBuilder(
            builder: (context) {
              result = useLocale();
              return const SizedBox();
            },
          ),
        ),
      );

      expect(result, const Locale('en', 'US'));
    });

    testWidgets('returns locale language code correctly', (tester) async {
      late Locale result;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          home: HookBuilder(
            builder: (context) {
              result = useLocale();
              return const SizedBox();
            },
          ),
        ),
      );

      expect(result.languageCode, 'en');
    });

    testWidgets(
      'throws when Localizations provider is not in widget tree scope',
      (tester) async {
        await tester.pumpWidget(
          HookBuilder(
            builder: (context) {
              expect(() => useLocale(), throwsA(isA<FlutterError>()));
              return const SizedBox();
            },
          ),
        );
      },
    );

    testWidgets('locale is accessible through context', (tester) async {
      late Locale result;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: HookBuilder(
            builder: (context) {
              result = useLocale();
              return const SizedBox();
            },
          ),
        ),
      );

      expect(result.languageCode, 'en');
      expect(result.countryCode, 'US');
    });
  });
}
