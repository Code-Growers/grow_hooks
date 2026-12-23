import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useRerender', () {
    testWidgets('returns a function and initial key of 0', (tester) async {
      late VoidCallback rerender;
      late int key;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final (r, k) = useRerender();
            rerender = r;
            key = k;
            return const SizedBox();
          },
        ),
      );

      expect(rerender, isA<VoidCallback>());
      expect(key, 0);
    });

    testWidgets('increments key when rerender is called', (tester) async {
      late VoidCallback rerender;
      final keys = <int>[];

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final (r, k) = useRerender();
            rerender = r;
            keys.add(k);
            return const SizedBox();
          },
        ),
      );

      expect(keys, [0]);

      rerender();
      await tester.pump();

      expect(keys, [0, 1]);

      rerender();
      await tester.pump();

      expect(keys, [0, 1, 2]);
    });

    testWidgets('actually triggers a rebuild', (tester) async {
      late VoidCallback rerender;
      var buildCount = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            buildCount++;
            final (r, _) = useRerender();
            rerender = r;
            return const SizedBox();
          },
        ),
      );

      expect(buildCount, 1);

      rerender();
      await tester.pump();

      expect(buildCount, 2);
    });
  });

  group('usePeriodicRerender', () {
    testWidgets('returns initial key of 0', (tester) async {
      late int key;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            key = usePeriodicRerender(const Duration(milliseconds: 100));
            return const SizedBox();
          },
        ),
      );

      expect(key, 0);
    });

    testWidgets('increments key periodically when enabled', (tester) async {
      final keys = <int>[];

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final key = usePeriodicRerender(
              const Duration(milliseconds: 100),
              isEnabled: true,
            );
            keys.add(key);
            return const SizedBox();
          },
        ),
      );

      expect(keys, [0]);

      await tester.pump(const Duration(milliseconds: 100));
      expect(keys.last, 1);

      await tester.pump(const Duration(milliseconds: 100));
      expect(keys.last, 2);

      await tester.pump(const Duration(milliseconds: 100));
      expect(keys.last, 3);
    });

    testWidgets('does not increment when disabled', (tester) async {
      final keys = <int>[];

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final key = usePeriodicRerender(
              const Duration(milliseconds: 100),
              isEnabled: false,
            );
            keys.add(key);
            return const SizedBox();
          },
        ),
      );

      expect(keys, [0]);

      await tester.pump(const Duration(milliseconds: 300));

      expect(keys, [0]);
    });

    testWidgets('starts incrementing when enabled changes to true', (
      tester,
    ) async {
      final keys = <int>[];
      final enabledNotifier = ValueNotifier(false);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final enabled = useValueListenable(enabledNotifier);
            final key = usePeriodicRerender(
              const Duration(milliseconds: 100),
              isEnabled: enabled,
            );
            keys.add(key);
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 200));
      expect(keys.last, 0);

      enabledNotifier.value = true;
      await tester.pump();

      await tester.pump(const Duration(milliseconds: 100));
      expect(keys.last, 1);
    });

    testWidgets('stops incrementing when enabled changes to false', (
      tester,
    ) async {
      final keys = <int>[];
      final enabledNotifier = ValueNotifier(true);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final enabled = useValueListenable(enabledNotifier);
            final key = usePeriodicRerender(
              const Duration(milliseconds: 100),
              isEnabled: enabled,
            );
            keys.add(key);
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      final keyAfterFirstInterval = keys.last;
      expect(keyAfterFirstInterval, 1);

      enabledNotifier.value = false;
      await tester.pump();

      await tester.pump(const Duration(milliseconds: 200));
      expect(keys.last, keyAfterFirstInterval);
    });

    testWidgets('cancels timer when widget unmounts', (tester) async {
      var buildCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              buildCount++;
              usePeriodicRerender(
                const Duration(milliseconds: 100),
                isEnabled: true,
              );
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      final countBeforeUnmount = buildCount;

      // Unmount
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      await tester.pump(const Duration(milliseconds: 200));

      expect(buildCount, countBeforeUnmount);
    });

    testWidgets('isEnabled defaults to true', (tester) async {
      final keys = <int>[];

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final key = usePeriodicRerender(const Duration(milliseconds: 100));
            keys.add(key);
            return const SizedBox();
          },
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(keys.last, 1);
    });
  });
}
