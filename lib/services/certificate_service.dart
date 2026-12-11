import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/certificate_model.dart';
import 'progress_service.dart';
import 'user_prefs_service.dart';

/// Issues a certificate whenever a phase is completed and keeps them all
/// (certificates are kept even if progress is reset).
class CertificateService extends ChangeNotifier {
  static const String _key = 'pypath_certificates';

  final ProgressService progress;
  final UserPrefsService? prefs;
  final DateTime Function() _now;

  CertificateService({
    required this.progress,
    this.prefs,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  SharedPreferences? _store;
  final Map<int, Certificate> _certs = {};
  final List<Certificate> _fresh = [];
  bool _listening = false;
  bool _loaded = false;

  Future<void> init() async {
    _store = await SharedPreferences.getInstance();
    _load();
    if (!_listening) {
      progress.addListener(_onProgress);
      _listening = true;
    }
  }

  Future<void> reload() async {
    final s = _store ??= await SharedPreferences.getInstance();
    await s.reload();
    _load();
  }

  void _load() {
    _certs.clear();
    final raw = _store!.getString(_key);
    if (raw != null) {
      try {
        for (final item in jsonDecode(raw) as List) {
          final c = Certificate.fromJson(item);
          if (c != null) _certs[c.phaseId] = c;
        }
      } catch (_) {
        /* corrupt data */
      }
    }
    _loaded = true;
    // Phases finished before certificates existed get one quietly.
    _issueMissing(announce: false);
    notifyListeners();
  }

  void _onProgress() => _issueMissing(announce: true);

  void _issueMissing({required bool announce}) {
    if (!_loaded || !progress.isInitialized) return;
    var changed = false;
    for (final phase in progress.phases) {
      if (!phase.isCompleted || _certs.containsKey(phase.id)) continue;
      var best = 0;
      for (final t in phase.topics) {
        final s = progress.quizScore(t.id) ?? 0;
        if (s > best) best = s;
      }
      final cert = Certificate(
        phaseId: phase.id,
        phaseTitle: phase.title,
        name: prefs?.displayName ?? UserPrefsService.defaultDisplayName,
        date: _now(),
        topicsMastered: phase.completedTopics,
        bestScore: best,
      );
      _certs[phase.id] = cert;
      if (announce) _fresh.add(cert);
      changed = true;
    }
    if (changed) {
      unawaited(_save());
      notifyListeners();
    }
  }

  /// All certificates, by phase.
  List<Certificate> get certificates =>
      _certs.values.toList()..sort((a, b) => a.phaseId.compareTo(b.phaseId));

  int get count => _certs.length;

  Certificate? forPhase(int phaseId) => _certs[phaseId];

  /// Certificates earned during this session that haven't been announced.
  bool get hasFresh => _fresh.isNotEmpty;

  /// Returns and clears the not-yet-announced certificates.
  List<Certificate> takeFresh() {
    final list = List.of(_fresh);
    _fresh.clear();
    return list;
  }

  /// Name to print: the one at issue time, or today's name if the learner
  /// hadn't set one back then.
  String nameFor(Certificate c) =>
      c.name == UserPrefsService.defaultDisplayName && prefs != null
      ? prefs!.displayName
      : c.name;

  Future<void> _save() async {
    final s = _store ??= await SharedPreferences.getInstance();
    await s.setString(
      _key,
      jsonEncode(certificates.map((c) => c.toJson()).toList()),
    );
  }

  @override
  void dispose() {
    if (_listening) progress.removeListener(_onProgress);
    super.dispose();
  }
}
