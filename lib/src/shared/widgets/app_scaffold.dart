import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:material_ui/material_ui.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    this.header,
    this.bottomNavigationBar,
    super.key,
  });

  final Widget body;
  final Widget? header;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        bottom: bottomNavigationBar == null,
        child: Column(
          children: [
            ?header,
            Expanded(child: body),
          ],
        ),
      ),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
