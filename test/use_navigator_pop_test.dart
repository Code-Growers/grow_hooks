import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_hooks/grow_hooks.dart';

void main() {
  group('useNavigatorPop', () {
    testWidgets('returns a function', (tester) async {
      late Function pop;

      await tester.pumpWidget(
        MaterialApp(
          home: HookBuilder(
            builder: (context) {
              pop = useNavigatorPop();
              return const SizedBox();
            },
          ),
        ),
      );

      expect(pop, isA<Function>());
    });

    testWidgets('pops the current route', (tester) async {
      late Function pop;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => HookBuilder(
                        builder: (context) {
                          pop = useNavigatorPop();
                          return const Text('Second Page');
                        },
                      ),
                    ),
                  );
                },
                child: const Text('Go to Second Page'),
              );
            },
          ),
        ),
      );

      // Navigate to second page
      await tester.tap(find.text('Go to Second Page'));
      await tester.pumpAndSettle();

      expect(find.text('Second Page'), findsOneWidget);

      // Pop back
      pop();
      await tester.pumpAndSettle();

      expect(find.text('Second Page'), findsNothing);
      expect(find.text('Go to Second Page'), findsOneWidget);
    });

    testWidgets('pops with return data', (tester) async {
      late Function({bool returnData}) pop;
      bool? returnedData;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  returnedData = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => HookBuilder(
                        builder: (context) {
                          pop = useNavigatorPop<bool>();
                          return ElevatedButton(
                            onPressed: () => pop(returnData: true),
                            child: const Text('Return True'),
                          );
                        },
                      ),
                    ),
                  );
                },
                child: const Text('Go to Second Page'),
              );
            },
          ),
        ),
      );

      // Navigate to second page
      await tester.tap(find.text('Go to Second Page'));
      await tester.pumpAndSettle();

      // Pop with data
      await tester.tap(find.text('Return True'));
      await tester.pumpAndSettle();

      expect(returnedData, true);
    });

    testWidgets('does not pop when context is not mounted', (tester) async {
      late Function pop;
      var didPop = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => HookBuilder(
                        builder: (context) {
                          pop = useNavigatorPop();
                          return const Text('Second Page');
                        },
                      ),
                    ),
                  );
                },
                child: const Text('Go to Second Page'),
              );
            },
          ),
        ),
      );

      // Navigate to second page
      await tester.tap(find.text('Go to Second Page'));
      await tester.pumpAndSettle();

      // Replace the widget tree (unmount the HookBuilder)
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return const Text('New Page');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Try to pop after unmount - should not throw
      expect(() => pop(), returnsNormally);
    });

    testWidgets('pops with null return data by default', (tester) async {
      late Function({String returnData}) pop;
      String? returnedData = 'initial';

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  returnedData = await Navigator.of(context).push<String>(
                    MaterialPageRoute(
                      builder: (_) => HookBuilder(
                        builder: (context) {
                          pop = useNavigatorPop<String>();
                          return ElevatedButton(
                            onPressed: () => pop(),
                            child: const Text('Pop Without Data'),
                          );
                        },
                      ),
                    ),
                  );
                },
                child: const Text('Go to Second Page'),
              );
            },
          ),
        ),
      );

      // Navigate to second page
      await tester.tap(find.text('Go to Second Page'));
      await tester.pumpAndSettle();

      // Pop without data
      await tester.tap(find.text('Pop Without Data'));
      await tester.pumpAndSettle();

      expect(returnedData, null);
    });
  });
}
