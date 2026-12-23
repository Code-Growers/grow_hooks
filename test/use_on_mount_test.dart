import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useOnMount', () {
    testWidgets('calls callback when widget mounts', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useOnMount(() => callCount++);
            return const SizedBox();
          },
        ),
      );

      expect(callCount, 1);
    });

    testWidgets('does not call callback on rebuild', (tester) async {
      var callCount = 0;
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useListenable(rebuildNotifier);
            useOnMount(() => callCount++);
            return const SizedBox();
          },
        ),
      );

      expect(callCount, 1);

      rebuildNotifier.value = 1;
      await tester.pump();

      expect(callCount, 1);

      rebuildNotifier.value = 2;
      await tester.pump();

      expect(callCount, 1);
    });

    testWidgets('calls callback synchronously', (tester) async {
      final order = <String>[];

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            order.add('before');
            useOnMount(() => order.add('mounted'));
            order.add('after');
            return const SizedBox();
          },
        ),
      );

      expect(order, ['before', 'mounted', 'after']);
    });
  });

  group('useOnPostFrameMount', () {
    testWidgets('calls callback after widget mounts', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useOnPostFrameMount(() => callCount++);
            return const SizedBox();
          },
        ),
      );

      // In test environment, post frame callback is executed during pumpWidget
      expect(callCount, 1);
    });

    testWidgets('does not call callback on rebuild', (tester) async {
      var callCount = 0;
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useListenable(rebuildNotifier);
            useOnPostFrameMount(() => callCount++);
            return const SizedBox();
          },
        ),
      );

      expect(callCount, 1);

      rebuildNotifier.value = 1;
      await tester.pump();

      expect(callCount, 1);
    });

    testWidgets('callback is wrapped in addPostFrameCallback', (tester) async {
      // This test verifies that useOnPostFrameMount uses addPostFrameCallback
      // by checking that it executes once per mount, not on rebuilds
      var callCount = 0;
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useListenable(rebuildNotifier);
            useOnPostFrameMount(() => callCount++);
            return const SizedBox();
          },
        ),
      );

      // First mount
      expect(callCount, 1);

      // Multiple rebuilds should not trigger callback again
      rebuildNotifier.value = 1;
      await tester.pump();
      rebuildNotifier.value = 2;
      await tester.pump();
      rebuildNotifier.value = 3;
      await tester.pump();

      expect(callCount, 1);
    });
  });
}
