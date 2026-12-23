import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useOnUnmount', () {
    testWidgets('calls callback when widget unmounts', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useOnUnmount(() => callCount++);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(callCount, 0);

      // Unmount the widget
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      expect(callCount, 1);
    });

    testWidgets('does not call callback on rebuild', (tester) async {
      var callCount = 0;
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useListenable(rebuildNotifier);
              useOnUnmount(() => callCount++);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(callCount, 0);

      rebuildNotifier.value = 1;
      await tester.pump();

      expect(callCount, 0);

      rebuildNotifier.value = 2;
      await tester.pump();

      expect(callCount, 0);
    });

    testWidgets('calls callback exactly once on unmount', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useOnUnmount(() => callCount++);
              return const SizedBox();
            },
          ),
        ),
      );

      // Multiple pumps before unmount
      await tester.pump();
      await tester.pump();
      expect(callCount, 0);

      // Unmount
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      expect(callCount, 1);
    });

    testWidgets('multiple useOnUnmount hooks all get called', (tester) async {
      final callOrder = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useOnUnmount(() => callOrder.add('first'));
              useOnUnmount(() => callOrder.add('second'));
              useOnUnmount(() => callOrder.add('third'));
              return const SizedBox();
            },
          ),
        ),
      );

      expect(callOrder, isEmpty);

      // Unmount
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      expect(callOrder, containsAll(['first', 'second', 'third']));
    });

    testWidgets('captures values from closure at mount time', (tester) async {
      String? capturedValue;
      final valueNotifier = ValueNotifier('initial');

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              final value = useValueListenable(valueNotifier);
              useOnUnmount(() => capturedValue = value);
              return const SizedBox();
            },
          ),
        ),
      );

      valueNotifier.value = 'changed';
      await tester.pump();

      // Unmount
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      // Due to empty deps, callback was created at mount, capturing 'initial'
      expect(capturedValue, 'initial');
    });
  });
}
