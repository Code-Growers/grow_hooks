import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useTimeout', () {
    testWidgets('calls callback after duration elapses', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useTimeout(() => callCount++, const Duration(milliseconds: 100));
            return const SizedBox();
          },
        ),
      );

      expect(callCount, 0);

      await tester.pump(const Duration(milliseconds: 50));
      expect(callCount, 0);

      await tester.pump(const Duration(milliseconds: 50));
      expect(callCount, 1);
    });

    testWidgets('calls callback exactly once', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useTimeout(() => callCount++, const Duration(milliseconds: 100));
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 1);

      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 1);

      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 1);
    });

    testWidgets('cancels timer when widget unmounts before timeout', (
      tester,
    ) async {
      var callCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useTimeout(() => callCount++, const Duration(milliseconds: 100));
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      expect(callCount, 0);

      // Unmount before timeout
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      await tester.pump(const Duration(milliseconds: 100));
      expect(callCount, 0);
    });

    testWidgets('restarts timer when callback changes', (tester) async {
      final callbacks = <String>[];
      final callbackNotifier = ValueNotifier('first');

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final callbackName = useValueListenable(callbackNotifier);
            useTimeout(
              useCallback(() => callbacks.add(callbackName), [callbackName]),
              const Duration(milliseconds: 100),
            );
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      expect(callbacks, isEmpty);

      // Change callback - should restart timer
      callbackNotifier.value = 'second';
      await tester.pump();

      // Old timer should be cancelled, new timer starts from 0
      await tester.pump(const Duration(milliseconds: 50));
      expect(callbacks, isEmpty);

      await tester.pump(const Duration(milliseconds: 50));
      expect(callbacks, ['second']);
    });

    testWidgets('works with zero duration', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useTimeout(() => callCount++, Duration.zero);
            return const SizedBox();
          },
        ),
      );

      expect(callCount, 0);

      await tester.pump(Duration.zero);
      expect(callCount, 1);
    });

    testWidgets('multiple timeouts work independently', (tester) async {
      var count1 = 0;
      var count2 = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useTimeout(() => count1++, const Duration(milliseconds: 50));
            useTimeout(() => count2++, const Duration(milliseconds: 100));
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      expect(count1, 1);
      expect(count2, 0);

      await tester.pump(const Duration(milliseconds: 50));
      expect(count1, 1);
      expect(count2, 1);
    });
  });
}
