import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useFormField', () {
    testWidgets('returns a TextEditingController and FocusNode', (
      tester,
    ) async {
      late TextEditingController controller;
      late FocusNode focusNode;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              final (c, f) = useFormField();
              controller = c;
              focusNode = f;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(controller, isA<TextEditingController>());
      expect(focusNode, isA<FocusNode>());
    });

    testWidgets('sets default value on TextEditingController', (tester) async {
      late TextEditingController controller;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              final (c, _) = useFormField('initial text');
              controller = c;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(controller.text, 'initial text');
    });

    testWidgets('returns empty text when no default value provided', (
      tester,
    ) async {
      late TextEditingController controller;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              final (c, _) = useFormField();
              controller = c;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(controller.text, '');
    });

    testWidgets('maintains same instances across rebuilds', (tester) async {
      late TextEditingController controller1;
      late FocusNode focusNode1;
      late TextEditingController controller2;
      late FocusNode focusNode2;

      final rebuildNotifier = ValueNotifier(0);

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useListenable(rebuildNotifier);
              final (c, f) = useFormField('test');
              if (rebuildNotifier.value == 0) {
                controller1 = c;
                focusNode1 = f;
              } else {
                controller2 = c;
                focusNode2 = f;
              }
              return const SizedBox();
            },
          ),
        ),
      );

      rebuildNotifier.value = 1;
      await tester.pump();

      expect(identical(controller1, controller2), true);
      expect(identical(focusNode1, focusNode2), true);
    });

    testWidgets('controller can be used to update text', (tester) async {
      late TextEditingController controller;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HookBuilder(
              builder: (context) {
                final (c, _) = useFormField();
                controller = c;
                return TextField(controller: c);
              },
            ),
          ),
        ),
      );

      controller.text = 'new text';
      await tester.pump();

      expect(controller.text, 'new text');
    });

    testWidgets('focusNode can be used to focus TextField', (tester) async {
      late FocusNode focusNode;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HookBuilder(
              builder: (context) {
                final (c, f) = useFormField();
                focusNode = f;
                return TextField(controller: c, focusNode: f);
              },
            ),
          ),
        ),
      );

      expect(focusNode.hasFocus, false);

      focusNode.requestFocus();
      await tester.pump();

      expect(focusNode.hasFocus, true);
    });
  });
}
