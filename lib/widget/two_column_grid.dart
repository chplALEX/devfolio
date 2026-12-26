import 'package:flutter/material.dart';

class TwoColumnGrid extends StatelessWidget {
  final int itemCount;
  final double spacing;
  final Widget Function(BuildContext context, int index, double width) itemBuilder;

  const TwoColumnGrid({
    super.key,
    required this.itemCount,
    required this.spacing,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - spacing) / 2;
          return Column(
            children: [
              for (var first = 0; first < itemCount; first += 2)
                Padding(
                  padding: EdgeInsets.only(top: first == 0 ? 0 : spacing),
                  child: IntrinsicHeight(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(width: width, child: itemBuilder(context, first, width)),
                        if (first + 1 < itemCount) ...[
                          SizedBox(width: spacing),
                          SizedBox(width: width, child: itemBuilder(context, first + 1, width)),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      );
}
