import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('useDisposableRef', () {
    testWidgets('returns the instance value', (tester) async {
      late int result;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            result = useDisposableRef(42);
            return const SizedBox();
          },
        ),
      );

      expect(result, 42);
    });

    testWidgets('calls onMount callback when widget mounts', (tester) async {
      var mountCalled = false;
      int? mountedValue;

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            useDisposableRef(
              100,
              onMount: (value) {
                mountCalled = true;
                mountedValue = value;
              },
            );
            return const SizedBox();
          },
        ),
      );

      expect(mountCalled, true);
      expect(mountedValue, 100);
    });

    testWidgets('calls onDispose callback when widget unmounts', (
      tester,
    ) async {
      var disposeCalled = false;
      int? disposedValue;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useDisposableRef(
                200,
                onDispose: (value) {
                  disposeCalled = true;
                  disposedValue = value;
                },
              );
              return const SizedBox();
            },
          ),
        ),
      );

      expect(disposeCalled, false);

      // Unmount the widget
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      expect(disposeCalled, true);
      expect(disposedValue, 200);
    });

    testWidgets('maintains the same instance across rebuilds', (tester) async {
      final instances = <Object>[];

      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final instance = useDisposableRef(Object());
            instances.add(instance);
            return const SizedBox();
          },
        ),
      );

      // Trigger a rebuild
      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            final instance = useDisposableRef(Object());
            instances.add(instance);
            return const SizedBox();
          },
        ),
      );

      expect(instances.length, 2);
      expect(identical(instances[0], instances[1]), true);
    });

    testWidgets('calls both onMount and onDispose in lifecycle', (
      tester,
    ) async {
      final callOrder = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              useDisposableRef(
                'test',
                onMount: (value) => callOrder.add('mount:$value'),
                onDispose: (value) => callOrder.add('dispose:$value'),
              );
              return const SizedBox();
            },
          ),
        ),
      );

      expect(callOrder, ['mount:test']);

      // Unmount
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      expect(callOrder, ['mount:test', 'dispose:test']);
    });
  });
}
