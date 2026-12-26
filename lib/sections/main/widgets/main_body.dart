import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../provider/scroll_provider.dart';
import '../../../widget/footer.dart';
import '../../about/about.dart';
import '../../contact/contact.dart';
import '../../home/home.dart';
import '../../projects/projects.dart';
import '../../skills/skills.dart';
import 'section_visibility.dart';

class MainBody extends StatelessWidget {
  const MainBody({super.key});

  @override
  Widget build(BuildContext context) {
    final scrollProvider = Provider.of<ScrollProvider>(context);
    final sections = [
      Builder(builder: (context) => TickerMode(enabled: SectionVisibility.of(context), child: const Home())),
      const About(),
      const Skills(),
      const Projects(),
      const Contacts(),
    ];

    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) {
          scrollProvider.layoutChanges.value++;
        }
        return false;
      },
      child: SingleChildScrollView(
        controller: scrollProvider.controller,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, section) in sections.indexed)
              RepaintBoundary(
                key: scrollProvider.sectionKeys[index],
                child: SectionVisibility(
                  controller: scrollProvider.controller,
                  layoutChanges: scrollProvider.layoutChanges,
                  child: section,
                ),
              ),
            const Footer(),
          ],
        ),
      ),
    );
  }
}
