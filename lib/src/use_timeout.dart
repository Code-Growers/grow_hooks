import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// Trigger a callback when duration elapses
/// ```dart
/// useTimeout(() => print('elapsed'), const Duration(seconds: 1));
/// ```
void useTimeout(VoidCallback callback, Duration duration) {
  useEffect(() {
    final timer = Timer(duration, callback);
    return timer.cancel;
  }, [callback]);
}
