import 'package:material_ui/material_ui.dart';
import 'package:tonica/ui/widgets/stage_background.dart';

/// Every screen's frame: the animated stage, a transparent app bar with
/// the back button when there is somewhere to go back to, and safe areas.
class TonicaScaffold extends StatelessWidget {
  const TonicaScaffold({
    required this.body,
    this.title,
    this.actions = const [],
    super.key,
  });

  final String? title;
  final Widget body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final hasAppBar = title != null || Navigator.of(context).canPop();
    return StageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: hasAppBar
            ? AppBar(
                title: title == null ? null : Text(title!),
                actions: actions,
              )
            : null,
        body: SafeArea(top: !hasAppBar, child: body),
      ),
    );
  }
}
