import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:material_ui/material_ui.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    this.header,
    this.bottomNavigationBar,
    this.sideNavigation,
    super.key,
  });

  final Widget body;
  final Widget? header;
  final Widget? bottomNavigationBar;

  /// Navigation shown beside the page on wider windows, such as a rail.
  final Widget? sideNavigation;

  @override
  Widget build(BuildContext context) {
    final sideNavigation = this.sideNavigation;
    final page = Column(
      children: [
        ?header,
        Expanded(child: body),
      ],
    );
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        bottom: bottomNavigationBar == null,
        child: sideNavigation == null
            ? page
            : Row(
                children: [
                  sideNavigation,
                  VerticalDivider(width: 1, color: context.colors.outline),
                  Expanded(child: page),
                ],
              ),
      ),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
