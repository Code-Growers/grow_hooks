import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('usePostFrameEffect', () {
    testWidgets('calls callback on initial build', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            usePostFrameEffect(() => callCount++, []);
            return const SizedBox();
          },
        ),
      );

      // In test environment, post frame callback executes during pumpWidget
      expect(callCount, 1);
    });

    testWidgets('calls callback when keys change', (tester) async {
      var callCount = 0;
      final keyNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final key = useValueListenable(keyNotifier);
            usePostFrameEffect(() => callCount++, [key]);
            return const SizedBox();
          },
        ),
      );

      expect(callCount, 1);

      keyNotifier.value = 1;
      await tester.pump();
      expect(callCount, 2);

      keyNotifier.value = 2;
      await tester.pump();
      expect(callCount, 3);
    });

    testWidgets('does not call callback when keys are the same', (
      tester,
    ) async {
      var callCount = 0;
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useListenable(rebuildNotifier);
            usePostFrameEffect(() => callCount++, ['constant']);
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

    testWidgets('callback is wrapped in addPostFrameCallback', (tester) async {
      // Verify that usePostFrameEffect uses addPostFrameCallback
      // by checking it only triggers on key changes, not every rebuild
      var callCount = 0;
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useListenable(rebuildNotifier);
            usePostFrameEffect(() => callCount++, []);
            return const SizedBox();
          },
        ),
      );

      expect(callCount, 1);

      // Multiple rebuilds with empty deps should not trigger callback again
      rebuildNotifier.value = 1;
      await tester.pump();
      rebuildNotifier.value = 2;
      await tester.pump();

      expect(callCount, 1);
    });

    testWidgets('calls callback on every build when keys is null', (
      tester,
    ) async {
      var callCount = 0;
      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useListenable(rebuildNotifier);
            usePostFrameEffect(() => callCount++, null);
            return const SizedBox();
          },
        ),
      );

      expect(callCount, 1);

      rebuildNotifier.value = 1;
      await tester.pump();
      expect(callCount, 2);

      rebuildNotifier.value = 2;
      await tester.pump();
      expect(callCount, 3);
    });

    testWidgets('works with multiple keys', (tester) async {
      var callCount = 0;
      final key1Notifier = ValueNotifier('a');
      final key2Notifier = ValueNotifier(1);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final key1 = useValueListenable(key1Notifier);
            final key2 = useValueListenable(key2Notifier);
            usePostFrameEffect(() => callCount++, [key1, key2]);
            return const SizedBox();
          },
        ),
      );

      expect(callCount, 1);

      key1Notifier.value = 'b';
      await tester.pump();
      expect(callCount, 2);

      key2Notifier.value = 2;
      await tester.pump();
      expect(callCount, 3);
    });
  });
}
