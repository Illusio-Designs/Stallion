import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Hosts a wide [DataTable2] so it can scroll horizontally when nested inside
/// a vertical [SingleChildScrollView].
///
/// Do not set [DataTable2.minWidth] on the child — this host applies the width
/// and owns horizontal scrolling so [DataTable2]'s built-in scrollbar (which
/// renders between header and rows) is never shown.
class ScrollableDataTableHost extends StatefulWidget {
  final double height;
  final double minWidth;
  final Widget child;

  const ScrollableDataTableHost({
    super.key,
    required this.height,
    required this.minWidth,
    required this.child,
  });

  @override
  State<ScrollableDataTableHost> createState() =>
      _ScrollableDataTableHostState();
}

class _HideScrollbarsBehavior extends ScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class _ScrollableDataTableHostState extends State<ScrollableDataTableHost> {
  final _horizontalController = ScrollController();

  @override
  void initState() {
    super.initState();
    _horizontalController.addListener(_onHorizontalScroll);
  }

  @override
  void dispose() {
    _horizontalController.removeListener(_onHorizontalScroll);
    _horizontalController.dispose();
    super.dispose();
  }

  void _onHorizontalScroll() {
    if (!_horizontalController.hasClients) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hideScrollbars = Theme.of(context).copyWith(
      platform: TargetPlatform.android,
      scrollbarTheme: const ScrollbarThemeData(
        thumbVisibility: WidgetStatePropertyAll(false),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final needsScroll = constraints.maxWidth < widget.minWidth;
        final table = Theme(
          data: hideScrollbars,
          child: ScrollConfiguration(
            behavior: _HideScrollbarsBehavior(),
            child: widget.child,
          ),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: double.infinity,
              height: widget.height,
              child: needsScroll
                  ? SingleChildScrollView(
                      controller: _horizontalController,
                      scrollDirection: Axis.horizontal,
                      physics: const ClampingScrollPhysics(),
                      child: SizedBox(
                        width: widget.minWidth,
                        height: widget.height,
                        child: table,
                      ),
                    )
                  : table,
            ),
            if (needsScroll)
              _HorizontalScrollTrack(
                metrics: _horizontalController.hasClients
                    ? _horizontalController.position
                    : null,
                viewportWidth: constraints.maxWidth,
                contentWidth: widget.minWidth,
              ),
          ],
        );
      },
    );
  }
}

class _HorizontalScrollTrack extends StatelessWidget {
  final ScrollMetrics? metrics;
  final double viewportWidth;
  final double contentWidth;

  const _HorizontalScrollTrack({
    required this.metrics,
    required this.viewportWidth,
    required this.contentWidth,
  });

  static const double _trackHeight = 4;

  @override
  Widget build(BuildContext context) {
    final maxExtent = metrics?.maxScrollExtent ??
        (contentWidth - viewportWidth).clamp(0.0, double.infinity).toDouble();
    if (maxExtent <= 0) return const SizedBox.shrink();

    final viewport = metrics?.viewportDimension ?? viewportWidth;
    final pixels = metrics?.pixels ?? 0.0;
    final total = viewport + maxExtent;
    final thumbFraction = (viewport / total).clamp(0.12, 1.0).toDouble();
    final thumbWidth = viewportWidth * thumbFraction;
    final maxThumbTravel = viewportWidth - thumbWidth;
    final thumbLeft =
        maxExtent > 0 ? maxThumbTravel * (pixels / maxExtent) : 0.0;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        height: _trackHeight,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.grey200,
                  borderRadius: BorderRadius.circular(_trackHeight),
                ),
              ),
            ),
            Positioned(
              left: thumbLeft,
              width: thumbWidth,
              height: _trackHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.grey400,
                  borderRadius: BorderRadius.circular(_trackHeight),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
