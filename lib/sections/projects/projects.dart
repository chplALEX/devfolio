import 'package:flutter/material.dart';
import 'package:folio/responsive/responsive.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/project_item.dart';
import 'projects_desktop.dart';
import 'projects_mobile.dart';
import 'projects_tablet.dart';

class Projects extends StatefulWidget {
  const Projects({super.key});

  @override
  State<Projects> createState() => _ProjectsState();
}

class _ProjectsState extends State<Projects> {
  late final Future<List<ProjectItem>> _future = Provider.of<AppRepository>(context, listen: false).getProjects();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ProjectItem>>(
        future: _future,
        builder: (context, snapshot) {
          return snapshot.hasData
              ? Responsive(
                  mobile: ProjectsMobile(projects: snapshot.data!),
                  tablet: ProjectsTablet(projects: snapshot.data!),
                  desktop: ProjectsDesktop(projects: snapshot.data!),
                )
              : const SizedBox.shrink();
        });
  }
}
