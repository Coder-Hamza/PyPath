import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../services/progress_service.dart';

/// Mixin for screens where the learner is studying (lessons, quizzes).
///
/// Measures time while the screen is visible and the app is in the
/// foreground, then adds it to [ProgressService] when the screen closes.
/// Also marks today as a study day (for the streak).
///
/// Usage: `class _S extends State<W> with WidgetsBindingObserver, StudyTimeTracker<W>`
mixin StudyTimeTracker<T extends StatefulWidget>
    on State<T>, WidgetsBindingObserver {
  final Stopwatch _studyStopwatch = Stopwatch();
  late final ProgressService _studyProgress;

  @override
  void initState() {
    super.initState();
    _studyProgress = context.read<ProgressService>();
    WidgetsBinding.instance.addObserver(this);
    _studyStopwatch.start();
    _studyProgress.recordStudyActivity();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _studyStopwatch.start();
    } else {
      _studyStopwatch.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _studyStopwatch.stop();
    _studyProgress.addStudyTime(_studyStopwatch.elapsed);
    super.dispose();
  }
}
