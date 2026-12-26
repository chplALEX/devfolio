import 'dart:math';

import 'package:flutter/material.dart';
import 'package:folio/provider/app_provider.dart';
import 'package:provider/provider.dart';

import '../../app/app_dimensions.dart';
import '../../app/app_theme.dart';
import '../../app/app_typography.dart';
import '../../app/space.dart';
import '../../utils/utils.dart';
import '../../widget/localized_text.dart';

class ContactCard extends StatefulWidget {
  final String? banner;
  final String? link;
  final String? icon;
  final String title;
  final String description;
  final IconData? iconData;
  final double? width;

  const ContactCard({
    super.key,
    this.banner,
    this.icon,
    this.link,
    this.iconData,
    required this.title,
    required this.description,
    this.width,
  });

  @override
  ContactCardState createState() => ContactCardState();
}

class ContactCardState extends State<ContactCard> {
  bool _isHover = false;

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final contentHeight = widget.width == null ? min(height, AppDimensions.normalize(90) * 4.4) : height;
    final isInline = widget.icon != null && width >= 950 && width <= 1135;

    return InkWell(
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: widget.link != null ? () => openURL(widget.link!) : () {},
      onHover: (isHovering) => setState(() => _isHover = isHovering),
      child: Container(
        margin: Space.h,
        padding: Space.all(),
        width: widget.width ?? AppDimensions.normalize(150),
        height: widget.width == null ? AppDimensions.normalize(90) : null,
        constraints: widget.width == null ? null : BoxConstraints(minHeight: AppDimensions.normalize(90)),
        decoration: BoxDecoration(
          color: appProvider.isDark ? Colors.grey[900] : Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: (_isHover ? AppTheme.c!.primary! : Colors.black).withAlpha(100),
              blurRadius: 12.0,
              offset: const Offset(0.0, 0.0),
            )
          ],
        ),
        child: Stack(
          fit: widget.width == null ? StackFit.expand : StackFit.passthrough,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null)
                  !isInline
                      ? Image.asset(widget.icon!, height: height * 0.05)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(widget.icon!, height: height * 0.03),
                            SizedBox(width: width * 0.01),
                            LocalizedText(widget.title, style: AppText.b2b, textAlign: TextAlign.center),
                          ],
                        ),
                if (widget.iconData != null)
                  Icon(widget.iconData, color: AppTheme.c!.primary!, size: contentHeight * 0.1),
                if (!isInline) ...[
                  SizedBox(height: contentHeight * 0.02),
                  LocalizedText(widget.title, style: AppText.b2b, textAlign: TextAlign.center),
                ],
                SizedBox(height: contentHeight * 0.01),
                LocalizedText(widget.description, textAlign: TextAlign.center),
                SizedBox(height: contentHeight * 0.01),
              ],
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 400),
              opacity: _isHover ? 0.0 : 1.0,
              child: FittedBox(
                fit: BoxFit.fill,
                child: widget.banner != null ? Image.asset(widget.banner!) : Container(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
