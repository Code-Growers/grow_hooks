import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useSyncedRef', () {
    testWidgets('returns an ObjectRef with the initial value', (tester) async {
      late ObjectRef<int> ref;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            ref = useSyncedRef(42);
            return const SizedBox();
          },
        ),
      );

      expect(ref.value, 42);
    });

    testWidgets('updates ref value when input value changes', (tester) async {
      late ObjectRef<int> ref;
      final valueNotifier = ValueNotifier(1);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final value = useValueListenable(valueNotifier);
            ref = useSyncedRef(value);
            return const SizedBox();
          },
        ),
      );

      expect(ref.value, 1);

      valueNotifier.value = 2;
      await tester.pump();

      expect(ref.value, 2);

      valueNotifier.value = 3;
      await tester.pump();

      expect(ref.value, 3);
    });

    testWidgets('maintains the same ObjectRef instance across rebuilds', (
      tester,
    ) async {
      final refs = <ObjectRef<int>>[];
      final valueNotifier = ValueNotifier(1);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final value = useValueListenable(valueNotifier);
            final ref = useSyncedRef(value);
            refs.add(ref);
            return const SizedBox();
          },
        ),
      );

      valueNotifier.value = 2;
      await tester.pump();

      valueNotifier.value = 3;
      await tester.pump();

      expect(refs.length, 3);
      expect(identical(refs[0], refs[1]), true);
      expect(identical(refs[1], refs[2]), true);
    });

    testWidgets('works with different types', (tester) async {
      late ObjectRef<String> stringRef;
      late ObjectRef<List<int>> listRef;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            stringRef = useSyncedRef('hello');
            listRef = useSyncedRef([1, 2, 3]);
            return const SizedBox();
          },
        ),
      );

      expect(stringRef.value, 'hello');
      expect(listRef.value, [1, 2, 3]);
    });

    testWidgets('can be used to access latest value in callbacks', (
      tester,
    ) async {
      late ObjectRef<int> ref;
      int? capturedValue;
      final valueNotifier = ValueNotifier(1);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final value = useValueListenable(valueNotifier);
            ref = useSyncedRef(value);
            return const SizedBox();
          },
        ),
      );

      // Change value
      valueNotifier.value = 100;
      await tester.pump();

      // Access the ref after value change - should have latest synced value
      capturedValue = ref.value;

      expect(capturedValue, 100);
    });

    testWidgets('handles null values', (tester) async {
      late ObjectRef<String?> ref;
      final valueNotifier = ValueNotifier<String?>('initial');

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final value = useValueListenable(valueNotifier);
            ref = useSyncedRef(value);
            return const SizedBox();
          },
        ),
      );

      expect(ref.value, 'initial');

      valueNotifier.value = null;
      await tester.pump();

      expect(ref.value, null);

      valueNotifier.value = 'back';
      await tester.pump();

      expect(ref.value, 'back');
    });

    testWidgets('syncs value on every change', (tester) async {
      late ObjectRef<int> ref;
      final valueNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final value = useValueListenable(valueNotifier);
            ref = useSyncedRef(value);
            return const SizedBox();
          },
        ),
      );

      for (var i = 1; i <= 10; i++) {
        valueNotifier.value = i;
        await tester.pump();
        expect(ref.value, i);
      }
    });
  });
}
