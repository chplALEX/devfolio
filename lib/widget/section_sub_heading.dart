import 'package:flutter/material.dart';
import 'package:folio/app/app_extensions.dart';

import '../app/app_typography.dart';
import 'localized_text.dart';

class SectionSubHeading extends StatelessWidget {
  final String textKey;

  const SectionSubHeading(this.textKey, {super.key});

  @override
  Widget build(BuildContext context) {
    context.watchWindowSize();
    return LocalizedText(textKey, style: AppText.l1!.copyWith(fontFamily: 'Montserrat'));
  }
}
