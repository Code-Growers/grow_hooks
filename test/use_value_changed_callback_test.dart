import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useValueChangedCallback', () {
    testWidgets('does not call callback on initial render', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useValueChangedCallback(42, () => callCount++);
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pump();
      expect(callCount, 0);
    });

    testWidgets('calls callback when value changes', (tester) async {
      var callCount = 0;
      final valueNotifier = ValueNotifier(1);

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              final value = useValueListenable(valueNotifier);
              useValueChangedCallback(value, () => callCount++);
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pump();
      expect(callCount, 0);

      valueNotifier.value = 2;
      await tester.pump();
      await tester.pump();
      expect(callCount, 1);

      valueNotifier.value = 3;
      await tester.pump();
      await tester.pump();
      expect(callCount, 2);
    });

    testWidgets('does not call callback when value stays the same', (
      tester,
    ) async {
      var callCount = 0;
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useListenable(rebuildNotifier);
              useValueChangedCallback('constant', () => callCount++);
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pump();
      expect(callCount, 0);

      rebuildNotifier.value = 1;
      await tester.pump();
      await tester.pump();
      expect(callCount, 0);

      rebuildNotifier.value = 2;
      await tester.pump();
      await tester.pump();
      expect(callCount, 0);
    });

    testWidgets('callback is called after value changes', (tester) async {
      final order = <String>[];
      final valueNotifier = ValueNotifier(1);

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              final value = useValueListenable(valueNotifier);
              useValueChangedCallback(value, () => order.add('callback'));
              order.add('build:$value');
              return const SizedBox();
            },
          ),
        ),
      );

      expect(order, ['build:1']);

      valueNotifier.value = 2;
      await tester.pump();
      // In test environment, post frame callback executes during pump
      expect(order.contains('build:2'), true);
      expect(order.contains('callback'), true);
    });

    testWidgets('does not call callback if context is unmounted', (
      tester,
    ) async {
      var callCount = 0;
      final showWidget = ValueNotifier(true);
      final valueNotifier = ValueNotifier(1);

      await tester.pumpWidget(
        MaterialApp(
          home: ValueListenableBuilder<bool>(
            valueListenable: showWidget,
            builder: (context, show, _) {
              if (!show) return const SizedBox();
              return HookBuilder(
                builder: (context) {
                  final value = useValueListenable(valueNotifier);
                  useValueChangedCallback(value, () => callCount++);
                  return const SizedBox();
                },
              );
            },
          ),
        ),
      );

      await tester.pump();
      expect(callCount, 0);

      // Change value and unmount before post frame callback
      valueNotifier.value = 2;
      showWidget.value = false;
      await tester.pump();
      await tester.pump();

      // Callback should not be called because context is unmounted
      expect(callCount, 0);
    });

    testWidgets('works with different types', (tester) async {
      final callbacks = <String>[];
      final stringNotifier = ValueNotifier('a');
      final intNotifier = ValueNotifier(1);

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              final stringValue = useValueListenable(stringNotifier);
              final intValue = useValueListenable(intNotifier);
              useValueChangedCallback(
                stringValue,
                () => callbacks.add('string'),
              );
              useValueChangedCallback(intValue, () => callbacks.add('int'));
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pump();
      expect(callbacks, isEmpty);

      stringNotifier.value = 'b';
      await tester.pump();
      await tester.pump();
      expect(callbacks, ['string']);

      intNotifier.value = 2;
      await tester.pump();
      await tester.pump();
      expect(callbacks, ['string', 'int']);
    });

    testWidgets('handles null value changes', (tester) async {
      var callCount = 0;
      final valueNotifier = ValueNotifier<String?>('initial');

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              final value = useValueListenable(valueNotifier);
              useValueChangedCallback(value, () => callCount++);
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pump();
      expect(callCount, 0);

      valueNotifier.value = null;
      await tester.pump();
      await tester.pump();
      expect(callCount, 1);

      valueNotifier.value = 'back';
      await tester.pump();
      await tester.pump();
      expect(callCount, 2);
    });
  });
}
