## [0.3.1] - Update dependencies

- Allow `haptic_feedback` 1.x, versions from 0.6.4 still work. From 0.7.0 on it needs Flutter 3.47+ and Android API 24+
- Replace deprecated `material.dart` imports
- Add example

## [0.3.0] - Update dependencies and add tests

- Add tests
- Require to dart 3.10+
- Bump `haptic_feedback` library

## [0.2.0] - Update dependencies and cleanup logic

- Update interval logic for `useTimeout`
- Require to dart 3.9+
- Update dependencies
- Update lint and format cpde

## [0.1.3] - New hooks

- Add **enabled** param to `useInterval` hook

## [0.1.2] - New hooks

- Add `useOnMountHaptic` hook

## [0.1.1] - Update dependencies

- Update `flutter_hooks` dependency

## [0.1.0] - Update rerender hooks return

- `useRerender`, `usePeriodicRerender` now return int key

## [0.0.5] - New hooks

- Add `useTimeout`, `useInterval` and `useToggle` hooks
- Add `onMount` callback to `useDisposableRef`

## [0.0.4] - Bump flutter-hooks

- Use `flutter-hooks` pre version to fix flutter 3.27 issues

## [0.0.3] - New hooks

- Add `useLocale` and `useValueChangedHapticFeedback` hooks
- Add `dartdoc` to all hooks

## [0.0.2] - Switch vibrate package

- Replace `flutter-vibrate` with `haptic_feedback` package
  - Should be a non-breaking as hooks API remains the same

## [0.0.1] - Initial release

- Initial release.
