import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:grow_hooks/grow_hooks.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends HookWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final (isToggled, toggle) = useToggle();

    useOnMount(() {
      debugPrint('Mounted');
    });

    return Directionality(
      textDirection: TextDirection.ltr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: Center(child: Text(isToggled ? 'On' : 'Off')),
      ),
    );
  }
}
