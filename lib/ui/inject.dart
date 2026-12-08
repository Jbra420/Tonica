import 'package:flutter/widgets.dart';

/// Hands one shared object (the note bus, a repository, the mic…) to every
/// widget below it. `Inject.of<NoteBus>(context)` finds it.
///
/// This is the `InheritedWidget` that CLAUDE.md asks for before Riverpod.
/// Dart keeps generic types at runtime, so `Inject<NoteBus>` and
/// `Inject<Synth>` are different widget types and never collide.
class Inject<T extends Object> extends InheritedWidget {
  const Inject({required this.value, required super.child, super.key});

  final T value;

  static T of<T extends Object>(BuildContext context) {
    final inject = context.getInheritedWidgetOfExactType<Inject<T>>();
    assert(inject != null, 'No Inject<$T> above this widget.');
    return inject!.value;
  }

  // The injected objects live for the whole app; they never change.
  @override
  bool updateShouldNotify(Inject<T> oldWidget) => value != oldWidget.value;
}
