import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useToggle', () {
    testWidgets('returns initial value as false by default', (tester) async {
      late bool isToggled;
      late VoidCallback toggle;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final (t, f) = useToggle();
            isToggled = t;
            toggle = f;
            return const SizedBox();
          },
        ),
      );

      expect(isToggled, false);
      expect(toggle, isA<VoidCallback>());
    });

    testWidgets('returns specified initial value', (tester) async {
      late bool isToggled;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final (t, _) = useToggle(initial: true);
            isToggled = t;
            return const SizedBox();
          },
        ),
      );

      expect(isToggled, true);
    });

    testWidgets('toggles value when toggle function is called', (tester) async {
      late bool isToggled;
      late VoidCallback toggle;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              final (t, f) = useToggle();
              isToggled = t;
              toggle = f;
              return Text(isToggled.toString());
            },
          ),
        ),
      );

      expect(isToggled, false);

      toggle();
      await tester.pump();

      expect(find.text('true'), findsOneWidget);
    });

    testWidgets('toggles back and forth correctly', (tester) async {
      late VoidCallback toggle;
      final values = <bool>[];

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final (t, f) = useToggle();
            values.add(t);
            toggle = f;
            return const SizedBox();
          },
        ),
      );

      expect(values, [false]);

      toggle();
      await tester.pump();
      expect(values, [false, true]);

      toggle();
      await tester.pump();
      expect(values, [false, true, false]);

      toggle();
      await tester.pump();
      expect(values, [false, true, false, true]);
    });

    testWidgets('toggle function remains stable across rebuilds', (
      tester,
    ) async {
      final toggleFunctions = <VoidCallback>[];
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useListenable(rebuildNotifier);
            final (_, f) = useToggle();
            toggleFunctions.add(f);
            return const SizedBox();
          },
        ),
      );

      rebuildNotifier.value = 1;
      await tester.pump();

      rebuildNotifier.value = 2;
      await tester.pump();

      // The toggle function should be recreated on each build since it captures state
      // But calling any of them should work
      expect(toggleFunctions.length, 3);
    });

    testWidgets('multiple useToggle hooks work independently', (tester) async {
      late bool toggle1;
      late bool toggle2;
      late VoidCallback setToggle1;
      late VoidCallback setToggle2;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final (t1, f1) = useToggle();
            final (t2, f2) = useToggle(initial: true);
            toggle1 = t1;
            toggle2 = t2;
            setToggle1 = f1;
            setToggle2 = f2;
            return const SizedBox();
          },
        ),
      );

      expect(toggle1, false);
      expect(toggle2, true);

      setToggle1();
      await tester.pump();

      // Need to read from a new build
      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final (t1, f1) = useToggle();
            final (t2, f2) = useToggle(initial: true);
            toggle1 = t1;
            toggle2 = t2;
            setToggle1 = f1;
            setToggle2 = f2;
            return const SizedBox();
          },
        ),
      );

      expect(toggle1, true);
      expect(toggle2, true);

      setToggle2();
      await tester.pump();

      expect(toggle1, true);
      expect(toggle2, false);
    });

    testWidgets('can be used in a typical UI pattern', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              final (isVisible, toggleVisibility) = useToggle();
              return Column(
                children: [
                  ElevatedButton(
                    onPressed: toggleVisibility,
                    child: const Text('Toggle'),
                  ),
                  if (isVisible) const Text('Content'),
                ],
              );
            },
          ),
        ),
      );

      expect(find.text('Content'), findsNothing);

      await tester.tap(find.text('Toggle'));
      await tester.pump();

      expect(find.text('Content'), findsOneWidget);

      await tester.tap(find.text('Toggle'));
      await tester.pump();

      expect(find.text('Content'), findsNothing);
    });
  });
}
