import 'package:flutter/material.dart';
import 'package:folio/app/app_extensions.dart';

import '../../app/app_constants.dart';
import '../../app/app_dimensions.dart';
import '../../app/space.dart';
import '../../widget/section_heading.dart';
import '../../widget/section_sub_heading.dart';
import '../../widget/two_column_grid.dart';
import 'contact_card.dart';

class ContactTablet extends StatelessWidget {
  const ContactTablet({super.key});

  @override
  Widget build(BuildContext context) {
    context.watchWindowSize();
    return Padding(
      padding: Space.all(1, 1),
      child: Column(
        children: [
          const SectionHeading('contact_section_header'),
          const SectionSubHeading('contact_section_sub_header'),
          Space.y1!,
          TwoColumnGrid(
            itemCount: contactItems.length,
            spacing: AppDimensions.space(),
            itemBuilder: (context, index, width) {
              final item = contactItems[index];
              return ContactCard(
                width: width - Space.h!.horizontal,
                iconData: item.iconData,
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
