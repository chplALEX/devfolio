import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class SectionVisibility extends StatefulWidget {
  final ScrollController controller;
  final Listenable layoutChanges;
  final Widget child;

  const SectionVisibility({super.key, required this.controller, required this.layoutChanges, required this.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SectionVisibilityScope>()?.notifier?.value ?? true;

  @override
  State<SectionVisibility> createState() => _SectionVisibilityState();
}

class _SectionVisibilityState extends State<SectionVisibility> {
  final _isVisible = ValueNotifier(false);
  late final _changes = Listenable.merge([widget.controller, widget.layoutChanges]);

  @override
  void initState() {
    super.initState();
    _changes.addListener(_update);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.sizeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _changes.removeListener(_update);
    _isVisible.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted || !widget.controller.hasClients) {
      return;
    }
    final position = widget.controller.position;
    final box = context.findRenderObject() as RenderBox?;
    if (!position.hasViewportDimension || box == null || !box.hasSize) {
      return;
    }
    final top = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
    _isVisible.value = top < position.pixels + position.viewportDimension && top + box.size.height > position.pixels;
  }

  @override
  Widget build(BuildContext context) => _SectionVisibilityScope(notifier: _isVisible, child: widget.child);
}

class _SectionVisibilityScope extends InheritedNotifier<ValueNotifier<bool>> {
  const _SectionVisibilityScope({required super.notifier, required super.child});
}
