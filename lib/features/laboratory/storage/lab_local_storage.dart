// lib/features/laboratory/storage/lab_local_storage.dart
// 100% offline durable storage for Academia Laboratory reports, trial drafts,
// and completion badges via SharedPreferences (survives restarts & airplane mode).

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lab_models.dart';
import '../models/lab_scene_model.dart';

class LabLocalStorage {
  LabLocalStorage._();
  static final LabLocalStorage instance = LabLocalStorage._();

  static const _reportsKey = 'academia_lab_reports_v1';
  static const _completedKey = 'academia_lab_completed_ids_v1';
  static const _draftTrialsPrefix = 'academia_lab_draft_trials_v1_';
  static const _openLabsKey = 'academia_open_lab_experiments_v1';
  static const _bioDrawingPrefix = 'academia_lab_bio_drawing_v1_';
  static const _lastActivityKey = 'academia_lab_last_activity_v1';

  Future<List<LabReportRecord>> loadReports() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_reportsKey);
    if (raw == null || raw.isEmpty) return const [];
    final list = LabReportRecord.decodeList(raw);
    list.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return list;
  }

  Future<void> saveReport(LabReportRecord report) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await loadReports();
    final updated = [
      report,
      ...existing.where((r) => r.id != report.id),
    ].take(80).toList();
    await prefs.setString(_reportsKey, LabReportRecord.encodeList(updated));
    await markCompleted(report.experimentId);
  }

  Future<void> deleteReport(String reportId) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await loadReports();
    final updated = existing.where((r) => r.id != reportId).toList();
    await prefs.setString(_reportsKey, LabReportRecord.encodeList(updated));
  }

  Future<Set<String>> loadCompletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_completedKey) ?? const <String>[];
    return list.toSet();
  }

  Future<void> markCompleted(String experimentId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await loadCompletedIds();
    ids.add(experimentId);
    await prefs.setStringList(_completedKey, ids.toList());
  }

  Future<List<LabTrialRow>> loadDraftTrials(String experimentId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_draftTrialsPrefix$experimentId');
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((m) => LabTrialRow.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveDraftTrials(
    String experimentId,
    List<LabTrialRow> trials,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(trials.map((t) => t.toJson()).toList());
    await prefs.setString('$_draftTrialsPrefix$experimentId', encoded);
  }

  Future<void> clearDraftTrials(String experimentId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_draftTrialsPrefix$experimentId');
  }

  // ===========================================================================
  // OPEN LABORATORY — Locally persisted custom student-built experiments
  // ===========================================================================

  Future<List<SavedOpenLabExperiment>> loadSavedOpenLabs({
    LabDiscipline? discipline,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_openLabsKey);
    if (raw == null || raw.isEmpty) return const [];
    final all = SavedOpenLabExperiment.decodeList(raw);
    final filtered = discipline == null
        ? all
        : all.where((e) => e.discipline == discipline).toList();
    filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return filtered;
  }

  Future<void> saveOpenLab(SavedOpenLabExperiment experiment) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await loadSavedOpenLabs();
    final updated = [
      experiment,
      ...existing.where((e) => e.id != experiment.id),
    ].take(100).toList();
    await prefs.setString(
      _openLabsKey,
      SavedOpenLabExperiment.encodeList(updated),
    );
  }

  Future<void> deleteOpenLab(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await loadSavedOpenLabs();
    final updated = existing.where((e) => e.id != id).toList();
    await prefs.setString(
      _openLabsKey,
      SavedOpenLabExperiment.encodeList(updated),
    );
  }

  // ===========================================================================
  // BIOLOGY DRAWING & LABELLING — Offline persistence
  // ===========================================================================

  Future<Map<String, dynamic>?> loadBioDrawing(String experimentId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_bioDrawingPrefix$experimentId');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBioDrawing(
    String experimentId,
    Map<String, dynamic> payload,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_bioDrawingPrefix$experimentId', jsonEncode(payload));
  }

  /// Records the most recent experiment or Open Lab opened by the student so
  /// the homepage Laboratory preview card shows live continuation context.
  Future<void> recordLastActivity({
    required String title,
    required String subtitle,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _lastActivityKey,
        jsonEncode({
          'title': title,
          'subtitle': subtitle,
          'at': DateTime.now().toIso8601String(),
        }),
      );
    } catch (_) {}
  }

  Future<({String title, String subtitle})?> loadLastActivity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_lastActivityKey);
      if (raw != null && raw.isNotEmpty) {
        final m = jsonDecode(raw);
        if (m is Map && (m['title']?.toString().isNotEmpty ?? false)) {
          return (
            title: m['title'].toString(),
            subtitle: m['subtitle']?.toString() ?? 'Continue lab',
          );
        }
      }
      final openLabs = await loadSavedOpenLabs();
      if (openLabs.isNotEmpty) {
        final latest = openLabs.first;
        return (
          title: latest.name,
          subtitle: '${latest.discipline.label} · ${latest.nodes.length} apparatus',
        );
      }
      final reports = await loadReports();
      if (reports.isNotEmpty) {
        final latest = reports.first;
        return (
          title: latest.experimentTitle,
          subtitle: '${latest.discipline.label} · ${latest.trials.length} trials',
        );
      }
    } catch (_) {}
    return null;
  }
}
