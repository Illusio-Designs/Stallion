import 'package:flutter/material.dart';

import '../../../utils/responsive.dart';

/// Responsive KPI layout sized to content (avoids GridView aspect-ratio gaps).
class DashboardKpiGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const DashboardKpiGrid({super.key, required this.children, this.spacing = 8});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = _columnsForWidth(constraints.maxWidth, children.length);
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += cols) {
          final rowChildren = <Widget>[];
          for (var c = 0; c < cols; c++) {
            if (c > 0) rowChildren.add(SizedBox(width: spacing));
            final index = i + c;
            rowChildren.add(
              Expanded(
                child: index < children.length
                    ? children[index]
                    : const SizedBox.shrink(),
              ),
            );
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rowChildren,
              ),
            ),
          );
          if (i + cols < children.length) {
            rows.add(SizedBox(height: spacing));
          }
        }
        return Column(children: rows);
      },
    );
  }

  int _columnsForWidth(double width, int count) {
    if (count <= 1) return 1;
    if (width >= Breakpoints.tablet) return count.clamp(1, 4);
    if (width >= Breakpoints.phone) return count.clamp(1, 3);
    return 2.clamp(1, count);
  }
}
