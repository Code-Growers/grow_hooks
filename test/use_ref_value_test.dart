import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useRefValue', () {
    testWidgets('returns the value', (tester) async {
      late int result;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            result = useRefValue(42);
            return const SizedBox();
          },
        ),
      );

      expect(result, 42);
    });

    testWidgets('maintains the same value across rebuilds', (tester) async {
      final instances = <Object>[];
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useListenable(rebuildNotifier);
            // Each rebuild creates a new Object(), but useRefValue should return the same one
            final instance = useRefValue(Object());
            instances.add(instance);
            return const SizedBox();
          },
        ),
      );

      rebuildNotifier.value = 1;
      await tester.pump();

      rebuildNotifier.value = 2;
      await tester.pump();

      expect(instances.length, 3);
      expect(identical(instances[0], instances[1]), true);
      expect(identical(instances[1], instances[2]), true);
    });

    testWidgets('works with different types', (tester) async {
      late String stringResult;
      late List<int> listResult;
      late Map<String, int> mapResult;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            stringResult = useRefValue('hello');
            listResult = useRefValue([1, 2, 3]);
            mapResult = useRefValue({'a': 1, 'b': 2});
            return const SizedBox();
          },
        ),
      );

      expect(stringResult, 'hello');
      expect(listResult, [1, 2, 3]);
      expect(mapResult, {'a': 1, 'b': 2});
    });

    testWidgets('preserves mutable state', (tester) async {
      late List<int> result;
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useListenable(rebuildNotifier);
            result = useRefValue(<int>[]);
            return const SizedBox();
          },
        ),
      );

      result.add(1);

      rebuildNotifier.value = 1;
      await tester.pump();

      result.add(2);

      rebuildNotifier.value = 2;
      await tester.pump();

      expect(result, [1, 2]);
    });

    testWidgets('can hold null values', (tester) async {
      late String? result;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            result = useRefValue<String?>(null);
            return const SizedBox();
          },
        ),
      );

      expect(result, null);
    });

    testWidgets('works as singleton pattern', (tester) async {
      late _TestController controller;
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useListenable(rebuildNotifier);
            controller = useRefValue(_TestController());
            return const SizedBox();
          },
        ),
      );

      final firstController = controller;
      controller.value = 10;

      rebuildNotifier.value = 1;
      await tester.pump();

      expect(identical(firstController, controller), true);
      expect(controller.value, 10);
    });
  });
}

class _TestController {
  int value = 0;
}
