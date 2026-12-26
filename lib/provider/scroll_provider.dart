import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app/app_constants.dart';

class ScrollProvider extends ChangeNotifier {
  final scrollController = ScrollController();
  final headerKey = GlobalKey();
  final layoutChanges = ValueNotifier(0);
  final sectionKeys = List.generate(drawerItems.length, (_) => GlobalKey(), growable: false);

  ScrollController get controller => scrollController;

  void scrollTo(int index) {
    if (!controller.hasClients) {
      return;
    }
    var offset = 0.0;
    if (index != 0) {
      final section = sectionKeys[index].currentContext?.findRenderObject();
      if (section == null) {
        return;
      }
      final header = headerKey.currentContext?.findRenderObject() as RenderBox?;
      offset = RenderAbstractViewport.of(section).getOffsetToReveal(section, 0).offset - (header?.size.height ?? 0);
    }
    final position = controller.position;
    controller.animateTo(
      offset.clamp(position.minScrollExtent, position.maxScrollExtent),
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
  }
}
