import '../../domain/models/phase_model.dart';
import 'phase_01_foundations.dart';
import 'phase_02_intermediate.dart';
import 'phase_03_sql.dart';
import 'phase_04_data_science.dart';
import 'phase_05_openai.dart';
import 'phase_06_langchain.dart';
import 'phase_07_rag.dart';
import 'phase_08_agents.dart';
import 'phase_09_cloud.dart';
import 'phase_10_job_ready.dart';

/// Single source of truth for all PyPath course content.
///
/// Each phase lives in its own file (phase_01_… to phase_10_…). Every topic
/// has: concept, analogy, why it matters, 2+ commented code examples,
/// 3 common mistakes, a quick summary and a 4+ question quiz with hints.
///
/// These are templates: lock/completion state is applied by ProgressService.
class PhasesData {
  PhasesData._();

  static const List<PhaseModel> phases = [
    phase1,
    phase2,
    phase3,
    phase4,
    phase5,
    phase6,
    phase7,
    phase8,
    phase9,
    phase10,
  ];

  static const List<String> motivationalQuotes = [
    'The expert in anything was once a beginner.',
    'Code a little every day. Small steps build big engineers.',
    'Every bug you fix makes you a better developer.',
    "Don't watch the clock; do what it does. Keep going.",
    'First, solve the problem. Then, write the code. — John Johnson',
    'The best way to predict the future is to build it.',
    'Consistency beats intensity. Show up today.',
    'You are one project away from your first AI job.',
    'Learning to code is learning to create. Keep creating.',
    'Simplicity is the soul of efficiency. — Austin Freeman',
  ];
}
