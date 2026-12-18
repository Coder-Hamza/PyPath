import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/widgets/glass.dart';
import 'presentation/widgets/motion.dart';
import 'presentation/widgets/offline_banner.dart';
import 'services/backup_service.dart';
import 'services/certificate_service.dart';
import 'services/chat_service.dart';
import 'services/connectivity_service.dart';
import 'services/daily_challenge_service.dart';
import 'services/glossary_service.dart';
import 'services/notes_service.dart';
import 'services/notification_service.dart';
import 'services/progress_service.dart';
import 'services/report_service.dart';
import 'services/revision_service.dart';
import 'services/snippet_service.dart';
import 'services/user_prefs_service.dart';
import 'services/xp_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // In release builds a crashing widget shows a friendly page instead of
  // a grey box.
  if (kReleaseMode) {
    ErrorWidget.builder = (details) => const Material(
      child: ErrorView(
        title: 'This screen hit a snag',
        message:
            "Your progress is safe. Go back and try again — if it keeps "
            "happening, please report it from Settings.",
      ),
    );
  }

  // Fonts are bundled (google_fonts/), so text looks right offline too;
  // list their OFL licences on the About → licenses page.
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Poppins', 'JetBrainsMono']) {
      final text = await rootBundle.loadString('google_fonts/OFL-$font.txt');
      yield LicenseEntryWithLineBreaks(['google_fonts ($font)'], text);
    }
  });

  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Services are created here and loaded by the animated splash screen
  // (progress, settings, notes, glossary, reminders, connectivity). The chat loads its API
  // key and history lazily when the chat or settings screen opens.
  // Gamification services build on progress, so they share one instance.
  final progress = ProgressService();
  final prefs = UserPrefsService();
  final challenges = DailyChallengeService(progress: progress);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ProgressService>.value(value: progress),
        ChangeNotifierProvider<UserPrefsService>.value(value: prefs),
        ChangeNotifierProvider<DailyChallengeService>.value(value: challenges),
        ChangeNotifierProvider<XpService>(
          create: (_) => XpService(progress: progress, challenges: challenges),
        ),
        ChangeNotifierProvider<RevisionService>(
          create: (_) => RevisionService(progress: progress),
        ),
        ChangeNotifierProvider<CertificateService>(
          create: (_) => CertificateService(progress: progress, prefs: prefs),
        ),
        ChangeNotifierProvider<SnippetService>(create: (_) => SnippetService()),
        ChangeNotifierProvider<ReportService>(create: (_) => ReportService()),
        ChangeNotifierProvider<NotesService>(create: (_) => NotesService()),
        ChangeNotifierProvider<NotificationService>(
          create: (_) => NotificationService(),
        ),
        ChangeNotifierProvider<ChatService>(create: (_) => ChatService()),
        ChangeNotifierProvider<GlossaryService>(
          create: (_) => GlossaryService(),
        ),
        ChangeNotifierProvider<ConnectivityService>(
          create: (_) => ConnectivityService(),
        ),
        Provider<BackupService>(create: (_) => BackupService()),
      ],
      child: const PyPathApp(),
    ),
  );
}

class PyPathApp extends StatefulWidget {
  const PyPathApp({super.key});

  @override
  State<PyPathApp> createState() => _PyPathAppState();
}

class _PyPathAppState extends State<PyPathApp> {
  AppThemeVariant? _shownVariant;

  /// Palette colours are read straight from [AppTheme] in many widgets, so
  /// after a theme change every element is rebuilt (state is kept).
  void _rebuildEverything() {
    void mark(Element el) {
      el.markNeedsBuild();
      el.visitChildren(mark);
    }

    (context as Element).visitChildren(mark);
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppTheme.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final variant = context.select<UserPrefsService, AppThemeVariant>(
      (p) => p.themeVariant,
    );
    AppTheme.applyVariant(variant);
    if (_shownVariant != null && _shownVariant != variant) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _rebuildEverything();
      });
    }
    _shownVariant = variant;

    return MaterialApp(
      title: 'PyPath — Zero to AI Engineer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      // "Offline Mode" banner above every screen.
      builder: (context, child) => GlassBackground(
        child: OfflineBanner(child: child ?? const SizedBox()),
      ),
      home: const SplashScreen(),
    );
  }
}
