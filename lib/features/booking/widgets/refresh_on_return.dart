import 'package:flutter/widgets.dart';

/// Runs [onReturn] each time the app comes back to the front.
///
/// The Start OTP turns into the End OTP on the server while the customer's
/// phone is in a pocket. Without this the screen they left open would still
/// show the Start OTP, and that is the code they would read out.
class RefreshOnReturn extends StatefulWidget {
  const RefreshOnReturn({
    super.key,
    required this.onReturn,
    required this.child,
  });

  final VoidCallback onReturn;
  final Widget child;

  @override
  State<RefreshOnReturn> createState() => _RefreshOnReturnState();
}

class _RefreshOnReturnState extends State<RefreshOnReturn> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onRestart: () => widget.onReturn());
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
