import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/difficulty.dart';
import 'progress_service.dart';
import 'user_prefs_service.dart';

/// Local JSON backup of everything PyPath stores, plus a shareable text
/// progress report.
///
/// The backup contains every `pypath_*` SharedPreferences value except the
/// chat history.
class BackupService {
  static const String fileName = 'pypath_backup.json';
  static const int formatVersion = 1;
  static const Set<String> _excludedKeys = {'pypath_chat_history'};

  /// Where the backup file lives; injectable for tests.
  final Future<Directory?> Function() _directory;

  BackupService({Future<Directory?> Function()? directory})
    : _directory = directory ?? _defaultDirectory;

  static Future<Directory?> _defaultDirectory() async {
    if (kIsWeb) return null; // No file system on the web.
    try {
      return await getApplicationDocumentsDirectory();
    } catch (_) {
      return null;
    }
  }

  Timer? _debounce;
  DateTime? _lastBackup;
  DateTime? get lastBackup => _lastBackup;

  /// Current data as a JSON-encodable map.
  Future<Map<String, dynamic>> snapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{};
    for (final key in prefs.getKeys()) {
      if (!key.startsWith('pypath_') || _excludedKeys.contains(key)) continue;
      data[key] = prefs.get(key);
    }
    return {
      'app': 'PyPath',
      'version': formatVersion,
      'createdAt': DateTime.now().toIso8601String(),
      'data': data,
    };
  }

  Future<File?> _file() async {
    final dir = await _directory();
    if (dir == null) return null;
    return File('${dir.path}${Platform.pathSeparator}$fileName');
  }

  /// Writes the backup file. Returns the file, or null when unsupported.
  /// Never throws.
  Future<File?> writeBackup() async {
    try {
      final file = await _file();
      if (file == null) return null;
      final json = const JsonEncoder.withIndent('  ').convert(await snapshot());
      await file.writeAsString(json, flush: true);
      _lastBackup = DateTime.now();
      return file;
    } catch (e) {
      debugPrint('Backup failed: $e');
      return null;
    }
  }

  /// Backs up automatically (debounced) whenever any of [sources] change.
  void watch(
    List<Listenable> sources, {
    Duration delay = const Duration(seconds: 3),
  }) {
    for (final s in sources) {
      s.addListener(() {
        _debounce?.cancel();
        _debounce = Timer(delay, writeBackup);
      });
    }
  }

  /// True if a backup file exists.
  Future<bool> hasBackup() async {
    try {
      final file = await _file();
      return file != null && await file.exists();
    } catch (_) {
      return false;
    }
  }

  /// Restores the backup file into SharedPreferences. Returns false if
  /// there is no valid backup. Callers must reload the services afterwards.
  Future<bool> restore() async {
    try {
      final file = await _file();
      if (file == null || !await file.exists()) return false;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map ||
          decoded['app'] != 'PyPath' ||
          decoded['data'] is! Map) {
        return false;
      }
      final prefs = await SharedPreferences.getInstance();
      final data = (decoded['data'] as Map).cast<String, dynamic>();
      for (final entry in data.entries) {
        final key = entry.key;
        final value = entry.value;
        if (!key.startsWith('pypath_') || _excludedKeys.contains(key)) continue;
        if (value is bool) {
          await prefs.setBool(key, value);
        } else if (value is int) {
          await prefs.setInt(key, value);
        } else if (value is double) {
          await prefs.setDouble(key, value);
        } else if (value is String) {
          await prefs.setString(key, value);
        } else if (value is List) {
          await prefs.setStringList(key, value.map((e) => '$e').toList());
        }
      }
      return true;
    } catch (e) {
      debugPrint('Restore failed: $e');
      return false;
    }
  }

  /// Plain-text progress report to share.
  static String progressReport(
    ProgressService p,
    UserPrefsService prefs, {
    DateTime? now,
  }) {
    final date = now ?? DateTime.now();
    final phase = p.currentPhase;
    final b = StringBuffer()
      ..writeln('🐍⚡ PyPath — Progress Report')
      ..writeln('${prefs.displayName} • ${date.day}/${date.month}/${date.year}')
      ..writeln()
      ..writeln(
        'Overall: ${p.overallProgressPercent}% '
        '(${p.completedTopicsCount}/${p.totalTopics} topics, '
        '${p.completedPhasesCount}/${p.phases.length} phases)',
      )
      ..writeln(
        'Current phase: ${phase.id}. ${phase.title} '
        '(${phase.difficulty.emoji} ${phase.difficulty.label})',
      )
      ..writeln('Streak: ${p.currentStreak} days 🔥 (best ${p.bestStreak})')
      ..writeln('Study time: ${p.timeSpentLabel}');
    if (prefs.learningGoal != null) {
      b.writeln(
        'Goal: ${prefs.learningGoal!.emoji} ${prefs.learningGoal!.label} '
        '• ${UserPrefsService.dailyGoalLabel(prefs.dailyGoalMinutes)}/day',
      );
    }
    b
      ..writeln()
      ..writeln('Phases:');
    for (final ph in p.phases) {
      final mark = ph.isCompleted ? '✅' : (ph.isLocked ? '🔒' : '📖');
      b.writeln(
        '$mark ${ph.id}. ${ph.title} — ${ph.completedTopics}/${ph.totalTopics}',
      );
    }
    final top = p.topQuizScores(5);
    if (top.isNotEmpty) {
      b
        ..writeln()
        ..writeln('Best quiz scores:');
      for (final e in top) {
        b.writeln('• ${e.key.title}: ${e.value}%');
      }
    }
    b
      ..writeln()
      ..write('Learning Python → AI Engineer with PyPath 🚀');
    return b.toString();
  }
}
