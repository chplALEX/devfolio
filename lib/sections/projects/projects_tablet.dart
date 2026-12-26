import 'package:flutter/material.dart';
import 'package:folio/app/app_extensions.dart';

import '../../app/app_dimensions.dart';
import '../../app/space.dart';
import '../../models/project_item.dart';
import '../../widget/section_heading.dart';
import '../../widget/section_sub_heading.dart';
import '../../widget/two_column_grid.dart';
import 'project_card.dart';

class ProjectsTablet extends StatelessWidget {
  final List<ProjectItem> projects;

  const ProjectsTablet({super.key, required this.projects});

  @override
  Widget build(BuildContext context) {
    context.watchWindowSize();
    return Padding(
      padding: Space.all(1, 1),
      child: Column(
        children: [
          const SectionHeading('projects_section_header'),
          const SectionSubHeading('projects_section_sub_header'),
          Space.y1!,
          TwoColumnGrid(
            itemCount: projects.length,
            spacing: AppDimensions.space(),
            itemBuilder: (context, index, width) {
              final item = projects[index];
              return ProjectCard(
                width: width - Space.h!.horizontal,
                icon: item.icon,
                link: item.githubLink,
                title: item.titleKey,
                description: item.descriptionKey,
              );
            },
          ),
        ],
      ),
    );
  }
}
