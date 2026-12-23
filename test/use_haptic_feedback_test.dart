import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Note: Haptic feedback cannot be fully tested as it requires device capabilities.
  // These tests verify the hook behavior without triggering actual haptics.

  group('useHapticFeedback', () {
    testWidgets('returns a VoidCallback', (tester) async {
      late VoidCallback feedback;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            feedback = useHapticFeedback();
            return const SizedBox();
          },
        ),
      );

      expect(feedback, isA<VoidCallback>());
    });

    testWidgets('returns a VoidCallback with custom type', (tester) async {
      late VoidCallback feedback;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            feedback = useHapticFeedback(HapticsType.success);
            return const SizedBox();
          },
        ),
      );

      expect(feedback, isA<VoidCallback>());
    });

    testWidgets('callback can be called without throwing', (tester) async {
      late VoidCallback feedback;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            feedback = useHapticFeedback();
            return const SizedBox();
          },
        ),
      );

      // Should not throw even on test environment
      expect(() => feedback(), returnsNormally);
    });

    testWidgets('callback with different haptic types can be called', (
      tester,
    ) async {
      final feedbacks = <VoidCallback>[];

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            feedbacks.add(useHapticFeedback(HapticsType.light));
            feedbacks.add(useHapticFeedback(HapticsType.medium));
            feedbacks.add(useHapticFeedback(HapticsType.heavy));
            feedbacks.add(useHapticFeedback(HapticsType.success));
            feedbacks.add(useHapticFeedback(HapticsType.warning));
            feedbacks.add(useHapticFeedback(HapticsType.error));
            return const SizedBox();
          },
        ),
      );

      for (final feedback in feedbacks) {
        expect(() => feedback(), returnsNormally);
      }
    });
  });

  group('useValueChangedHapticFeedback', () {
    testWidgets('does not trigger on initial render', (tester) async {
      // We can't actually test haptics, but we verify no exceptions
      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useValueChangedHapticFeedback(42);
            return const SizedBox();
          },
        ),
      );

      await tester.pump();
      // No exception means success
    });

    testWidgets('can be used with changing values', (tester) async {
      final valueNotifier = ValueNotifier(1);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final value = useValueListenable(valueNotifier);
            useValueChangedHapticFeedback(value);
            return const SizedBox();
          },
        ),
      );

      valueNotifier.value = 2;
      await tester.pump();

      valueNotifier.value = 3;
      await tester.pump();

      // No exception means success
    });

    testWidgets('can be used with custom haptic type', (tester) async {
      final valueNotifier = ValueNotifier(1);

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final value = useValueListenable(valueNotifier);
            useValueChangedHapticFeedback(value, HapticsType.success);
            return const SizedBox();
          },
        ),
      );

      valueNotifier.value = 2;
      await tester.pump();

      // No exception means success
    });
  });

  group('useOnMountHaptic', () {
    testWidgets('can be called without throwing', (tester) async {
      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useOnMountHaptic();
            return const SizedBox();
          },
        ),
      );

      await tester.pump();
      // No exception means success
    });

    testWidgets('can be called with custom haptic type', (tester) async {
      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useOnMountHaptic(HapticsType.success);
            return const SizedBox();
          },
        ),
      );

      await tester.pump();
      // No exception means success
    });
  });
}
