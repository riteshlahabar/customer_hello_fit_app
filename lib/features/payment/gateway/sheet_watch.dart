import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Notices a gateway sheet that is gone, or that will never answer.
///
/// On Android the sheet is an activity over the app's own, and its answer is
/// delivered before the app's activity resumes. So an app that is back in
/// front and still has no answer after [grace] will not get one. On iOS the
/// sheet is part of the app and a return from a UPI app resumes both, so
/// there only [limit] counts.
class SheetWatch {
  SheetWatch(this._lost) {
    _limit = Timer(limit, _lost);

    if (defaultTargetPlatform == TargetPlatform.android) {
      _lifecycle = AppLifecycleListener(
        onStateChange: (state) {
          _back?.cancel();
          if (state == AppLifecycleState.resumed) _back = Timer(grace, _lost);
        },
      );
    }
  }

  static const grace = Duration(seconds: 8);

  /// Well past the time a customer needs in the sheet.
  static const limit = Duration(minutes: 20);

  final VoidCallback _lost;
  late final Timer _limit;
  Timer? _back;
  AppLifecycleListener? _lifecycle;

  void stop() {
    _limit.cancel();
    _back?.cancel();
    _lifecycle?.dispose();
    _lifecycle = null;
  }
}
