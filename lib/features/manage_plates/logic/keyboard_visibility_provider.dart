import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notifier to manage the visibility of the custom keyboard panel
class KeyboardVisibilityNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void show() => state = true;
  void hide() => state = false;
  void toggle() => state = !state;
}

/// Provider to manage the visibility of the custom keyboard panel
/// Used to hide the panel when discarding or saving a draft collection
final keyboardVisibilityProvider =
    NotifierProvider<KeyboardVisibilityNotifier, bool>(
      KeyboardVisibilityNotifier.new,
    );
