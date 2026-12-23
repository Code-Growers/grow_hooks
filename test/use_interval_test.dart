import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useInterval', () {
    testWidgets('calls callback periodically when enabled', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useInterval(
              () => callCount++,
              const Duration(milliseconds: 100),
              enabled: true,
            );
            return const SizedBox();
          },
        ),
      );

      expect(callCount, 0);

      // Wait for first interval
      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 1);

      // Wait for second interval
      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 2);

      // Wait for third interval
      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 3);
    });

    testWidgets('does not call callback when disabled', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useInterval(
              () => callCount++,
              const Duration(milliseconds: 100),
              enabled: false,
            );
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));
      expect(callCount, 0);
    });

    testWidgets('starts calling when enabled changes from false to true', (
      tester,
    ) async {
      var callCount = 0;
      final enabledNotifier = ValueNotifier(false);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final enabled = useValueListenable(enabledNotifier);
            useInterval(
              () => callCount++,
              const Duration(milliseconds: 100),
              enabled: enabled,
            );
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 200));
      expect(callCount, 0);

      enabledNotifier.value = true;
      await tester.pump();

      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 1);
    });

    testWidgets('stops calling when enabled changes from true to false', (
      tester,
    ) async {
      var callCount = 0;
      final enabledNotifier = ValueNotifier(true);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final enabled = useValueListenable(enabledNotifier);
            useInterval(
              () => callCount++,
              const Duration(milliseconds: 100),
              enabled: enabled,
            );
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 1);

      enabledNotifier.value = false;
      await tester.pump();

      await tester.pump(const Duration(milliseconds: 200));
      expect(callCount, 1);
    });

    testWidgets('cancels timer when widget unmounts', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useInterval(
                () => callCount++,
                const Duration(milliseconds: 100),
                enabled: true,
              );
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 1);

      // Unmount
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      await tester.pump(const Duration(milliseconds: 200));
      expect(callCount, 1);
    });

    testWidgets('enabled defaults to true', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useInterval(() => callCount++, const Duration(milliseconds: 100));
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 1);
    });

    testWidgets('resets timer when callback changes', (tester) async {
      final callbacks = <String>[];
      final callbackNotifier = ValueNotifier('first');

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final callbackName = useValueListenable(callbackNotifier);
            useInterval(
              useCallback(() => callbacks.add(callbackName), [callbackName]),
              const Duration(milliseconds: 100),
              enabled: true,
            );
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(callbacks, ['first']);

      callbackNotifier.value = 'second';
      await tester.pump();

      await tester.pump(const Duration(milliseconds: 100));
      expect(callbacks, ['first', 'second']);
    });
  });
}
