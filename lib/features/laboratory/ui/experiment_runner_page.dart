// lib/features/laboratory/ui/experiment_runner_page.dart
// Unified modular workspace hosting ANY Academia Laboratory experiment.
// Combines the interactive Flame workbench (GameWidget) with ordinary Flutter
// widgets for Digital Lab Notebook data entry, fl_chart graphing, subject-
// specific methodology/guide, and compulsory editable student lab reports.

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/app_user.dart';
import '../../../theme/app_theme.dart';
import '../flame/biology_bench_game.dart';
import '../flame/chemistry_bench_game.dart';
import '../flame/cs_bench_game.dart';
import '../flame/lab_bench_game.dart';
import '../flame/physics_bench_game.dart';
import '../models/lab_models.dart';
import '../storage/lab_local_storage.dart';
import 'bio_drawing_canvas.dart';
import 'cs_workstation_view.dart';
import 'lab_graph_widget.dart';
import 'lab_report_view.dart';
import 'physics_methodology_view.dart';
import 'specialized_practical_views.dart';

class ExperimentRunnerPage extends StatefulWidget {
  final LabExperimentSpec spec;
  final AppUser user;
  final VoidCallback? onCompleted;

  const ExperimentRunnerPage({
    super.key,
    required this.spec,
    required this.user,
    this.onCompleted,
  });

  @override
  State<ExperimentRunnerPage> createState() => _ExperimentRunnerPageState();
}

class _ExperimentRunnerPageState extends State<ExperimentRunnerPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final TabController _tabs;
  LabBenchGame? _game;
  late final Map<String, double> _controlValues;
  final ValueNotifier<LabTelemetry> _telemetry =
      ValueNotifier<LabTelemetry>(const LabTelemetry(metrics: []));
  List<LabTrialRow> _trials = [];
  bool _initializedGame = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabs = TabController(length: 4, vsync: this);
    _tabs.addListener(_handleTabChange);
    _controlValues = {
      for (final c in widget.spec.controls) c.key: c.initial,
    };
    _loadDraftTrials();
    LabLocalStorage.instance.recordLastActivity(
      title: widget.spec.title,
      subtitle: '${widget.spec.discipline.label} · ${widget.spec.syllabusClassification}',
    );
  }

  bool get _usesCustomInteractiveView =>
      widget.spec.id == 'chem_filtration_distillation' ||
      widget.spec.id == 'bio_leaf_dissection' ||
      widget.spec.id == 'bio_respiration' ||
      widget.spec.id == 'cs_spreadsheet_formulas' ||
      widget.spec.id == 'cs_sql_database';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_usesCustomInteractiveView) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!_initializedGame) {
      _initializedGame = true;
      _game = _createGameForSpec(isDark);
      for (final entry in _controlValues.entries) {
        _game!.setParameter(entry.key, entry.value);
      }
      _telemetry.value = _game!.buildTelemetry();
    } else if (_game != null && _game!.isDarkMode != isDark) {
      _game!.isDarkMode = isDark;
    }
  }

  LabBenchGame _createGameForSpec(bool isDark) {
    void handleTelemetry(LabTelemetry t) {
      if (mounted) _telemetry.value = t;
    }

    void handleParamSync(String key, double val) {
      if (!mounted) return;
      if (_controlValues.containsKey(key)) {
        setState(() => _controlValues[key] = val);
      }
    }

    void handleAutoTrial(Map<String, double> measurement, String note) {
      if (!mounted) return;
      _appendTrial(measurement, note: note, silent: false);
    }

    switch (widget.spec.discipline) {
      case LabDiscipline.physics:
        return PhysicsBenchGame(
          experimentId: widget.spec.id,
          isDarkMode: isDark,
          onTelemetry: handleTelemetry,
          onParameterChangedByBench: handleParamSync,
          onAutoTrialCaptured: handleAutoTrial,
        );
      case LabDiscipline.chemistry:
        return ChemistryBenchGame(
          experimentId: widget.spec.id,
          isDarkMode: isDark,
          onTelemetry: handleTelemetry,
          onParameterChangedByBench: handleParamSync,
          onAutoTrialCaptured: handleAutoTrial,
        );
      case LabDiscipline.biology:
        return BiologyBenchGame(
          experimentId: widget.spec.id,
          isDarkMode: isDark,
          onTelemetry: handleTelemetry,
          onParameterChangedByBench: handleParamSync,
          onAutoTrialCaptured: handleAutoTrial,
        );
      case LabDiscipline.computerScience:
        return CsBenchGame(
          experimentId: widget.spec.id,
          isDarkMode: isDark,
          onTelemetry: handleTelemetry,
          onParameterChangedByBench: handleParamSync,
          onAutoTrialCaptured: handleAutoTrial,
        );
    }
  }

  void _handleTabChange() {
    final g = _game;
    if (g == null) return;
    // Pause Flame loop whenever the user is reading Guide, Data, or writing
    // their Report to conserve CPU/battery on ordinary Android devices.
    if (_tabs.index == 0) {
      g.resumeEngine();
    } else {
      g.pauseEngine();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final g = _game;
    if (g == null) return;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      g.pauseEngine();
    } else if (state == AppLifecycleState.resumed && _tabs.index == 0) {
      g.resumeEngine();
    }
  }

  Future<void> _loadDraftTrials() async {
    final saved = await LabLocalStorage.instance.loadDraftTrials(widget.spec.id);
    if (!mounted || saved.isEmpty) return;
    setState(() => _trials = saved);
  }

  Future<void> _persistTrials() async {
    await LabLocalStorage.instance.saveDraftTrials(widget.spec.id, _trials);
  }

  void _appendTrial(
    Map<String, double> values, {
    String note = '',
    bool silent = false,
  }) {
    HapticFeedback.lightImpact();
    setState(() {
      _trials = [
        ..._trials,
        LabTrialRow(
          trialNumber: _trials.length + 1,
          values: values,
          note: note,
          recordedAt: DateTime.now(),
        ),
      ];
    });
    _persistTrials();
    if (!silent && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1400),
          content: Text(
            note.isNotEmpty
                ? 'Trial #${_trials.length} logged: $note'
                : 'Trial #${_trials.length} recorded in Digital Lab Notebook.',
          ),
        ),
      );
    }
  }

  Future<void> _showManualTrialDialog() async {
    final ac = AppColors.of(context);
    final ctrls = {
      for (final col in widget.spec.columns) col.key: TextEditingController(),
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ac.surf,
        title: Text(
          'Enter Reading Manually',
          style: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w700, color: ac.txt),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: widget.spec.columns
                .map((col) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextField(
                        controller: ctrls[col.key],
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true, signed: true),
                        style: GoogleFonts.inter(fontSize: 13.5, color: ac.txt),
                        decoration: InputDecoration(
                          labelText: col.header,
                          isDense: true,
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add Row'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final map = <String, double>{};
      for (final col in widget.spec.columns) {
        final v = double.tryParse(
            ctrls[col.key]!.text.trim().replaceAll(',', '.'));
        if (v != null) map[col.key] = v;
      }
      if (map.isNotEmpty) {
        _appendTrial(map, note: 'Manual notebook entry');
      }
    }
    for (final c in ctrls.values) {
      c.dispose();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabs.removeListener(_handleTabChange);
    _tabs.dispose();
    _telemetry.dispose();
    _game?.pauseEngine();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final isPhysics = widget.spec.discipline == LabDiscipline.physics;
    final isBio = widget.spec.discipline == LabDiscipline.biology;
    final isCs = widget.spec.discipline == LabDiscipline.computerScience;
    final isChem = widget.spec.discipline == LabDiscipline.chemistry;

    final benchTabLabel = isCs
        ? 'Workstation'
        : isBio
            ? 'Specimen'
            : isChem
                ? 'Practical'
                : 'Bench';
    final dataTabLabel = isBio
        ? 'Drawing & Data'
        : isCs
            ? 'Trace (${_trials.length})'
            : 'Data (${_trials.length})';
    final methodTabLabel = isPhysics
        ? 'Method'
        : isChem
            ? 'Reagents'
            : isCs
                ? 'Spec'
                : 'Guide';

    return Scaffold(
      backgroundColor: ac.bg,
      appBar: AppBar(
        backgroundColor: ac.surf,
        foregroundColor: ac.txt,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.spec.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.sora(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ac.txt,
              ),
            ),
            Text(
              '${widget.spec.discipline.label} • ${widget.spec.syllabusClassification}',
              style: GoogleFonts.inter(fontSize: 11, color: ac.muted),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabs,
          labelColor: ac.primary,
          unselectedLabelColor: ac.muted,
          indicatorColor: ac.primary,
          labelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700),
          tabs: [
            Tab(text: benchTabLabel),
            Tab(text: dataTabLabel),
            Tab(text: methodTabLabel),
            Tab(text: isChem ? 'Record' : 'Report'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        physics: const NeverScrollableScrollPhysics(), // Prevents horizontal swipe fighting Flame drag!
        children: [
          _buildBenchTab(ac),
          _buildDataAndGraphTab(ac),
          isPhysics
              ? PhysicsMethodologyView(
                  spec: widget.spec,
                  onProceedToBench: () => _tabs.animateTo(0),
                )
              : _buildSubjectGuideTab(ac),
          LabReportView(
            spec: widget.spec,
            studentName: widget.user.name.isEmpty ? 'Academia Student' : widget.user.name,
            trials: _trials,
            onReportSaved: widget.onCompleted,
          ),
        ],
      ),
    );
  }

  // ── TAB 1: Interactive Practical Workbench ────────────────────────────────
  Widget _buildBenchTab(AppColors ac) {
    switch (widget.spec.id) {
      case 'chem_filtration_distillation':
        return DistillationFiltrationPracticalView(
          onRecordTrial: (vals, note) => _appendTrial(vals, note: note),
        );
      case 'bio_leaf_dissection':
        return LeafDissectionPracticalView(
          onRecordTrial: (vals, note) => _appendTrial(vals, note: note),
        );
      case 'bio_respiration':
        return RespirometerPracticalView(
          onRecordTrial: (vals, note) => _appendTrial(vals, note: note),
        );
      case 'cs_spreadsheet_formulas':
        return CsWorkstationView(
          initialTab: 1,
          onRecordTrial: (vals, note) => _appendTrial(vals, note: note),
        );
      case 'cs_sql_database':
        return CsWorkstationView(
          initialTab: 2,
          onRecordTrial: (vals, note) => _appendTrial(vals, note: note),
        );
    }

    final game = _game;
    if (game == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      children: [
        // Flame Interactive Canvas inside clipped rounded bench container
        Container(
          height: 268,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Rad.md),
            border: Border.all(color: ac.bdr, width: 1.2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Rad.md - 1),
            child: GameWidget(
              game: game,
              autofocus: false,
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Live Telemetry Strip emitted from Flame Engine
        ValueListenableBuilder<LabTelemetry>(
          valueListenable: _telemetry,
          builder: (_, tel, __) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: ac.surf,
                borderRadius: BorderRadius.circular(Rad.sm),
                border: Border.all(color: ac.bdr),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (tel.metrics.isNotEmpty)
                    Row(
                      children: tel.metrics
                          .map((m) => Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.$1,
                                      style: GoogleFonts.inter(
                                          fontSize: 10, color: ac.muted),
                                    ),
                                    Text(
                                      m.$2,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.sora(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: ac.txt,
                                      ),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  if (tel.statusText.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      tel.statusText,
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        color: tel.isRunning ? ac.grn : ac.txt2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 10),

        // Primary Bench Action Row
        ValueListenableBuilder<LabTelemetry>(
          valueListenable: _telemetry,
          builder: (_, __, ___) {
            final secondaryLabel = game.secondaryActionLabel;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    game.triggerPrimaryAction();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: ac.primary,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(game.primaryActionLabel),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    final reading = game.captureMeasurement();
                    _appendTrial(reading);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: ac.grnBg,
                    foregroundColor: ac.grn,
                  ),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                  label: const Text('Record Trial'),
                ),
                if (secondaryLabel != null)
                  OutlinedButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      game.triggerSecondaryAction();
                    },
                    child: Text(secondaryLabel),
                  ),
                IconButton.outlined(
                  tooltip: 'Reset apparatus',
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    game.resetSimulation();
                  },
                  icon: Icon(Icons.refresh_rounded, color: ac.txt2, size: 19),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),

        // Apparatus Controls Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(Rad.md),
            border: Border.all(color: ac.bdr),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.tune_rounded, size: 16, color: ac.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Apparatus Controls',
                    style: GoogleFonts.sora(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ac.txt,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                widget.spec.interactionHint,
                style: GoogleFonts.inter(fontSize: 11.5, color: ac.muted),
              ),
              const SizedBox(height: 8),
              ...widget.spec.controls.map((ctrl) {
                final val = _controlValues[ctrl.key] ?? ctrl.initial;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          ctrl.label,
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: ac.txt,
                          ),
                        ),
                        Text(
                          ctrl.formatValue(val),
                          style: GoogleFonts.sora(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: ac.primary,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: val.clamp(ctrl.min, ctrl.max),
                      min: ctrl.min,
                      max: ctrl.max,
                      divisions: ctrl.divisions,
                      activeColor: ac.primary,
                      onChanged: (next) {
                        setState(() => _controlValues[ctrl.key] = next);
                        game.setParameter(ctrl.key, next);
                      },
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  // ── TAB 2: Digital Lab Notebook Table + Scientific Graph (+ Bio Drawing) ──
  Widget _buildDataAndGraphTab(AppColors ac) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        if (widget.spec.discipline == LabDiscipline.biology) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ac.surf,
              borderRadius: BorderRadius.circular(Rad.md),
              border: Border.all(color: ac.bdr),
            ),
            child: BioDrawingCanvas(
              experimentId: widget.spec.id,
              specimenName: widget.spec.title,
            ),
          ),
          const SizedBox(height: 16),
        ],
        // Observation Table Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(Rad.md),
            border: Border.all(color: ac.bdr),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.table_chart_outlined, color: ac.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Digital Lab Notebook (${_trials.length} trials)',
                      style: GoogleFonts.sora(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: ac.txt,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _showManualTrialDialog,
                    icon: const Icon(Icons.edit_note_rounded, size: 17),
                    label: const Text('Manual'),
                  ),
                  if (_trials.isNotEmpty)
                    IconButton(
                      tooltip: 'Clear all trials',
                      icon: Icon(Icons.delete_outline_rounded,
                          size: 18, color: ac.red),
                      onPressed: () {
                        setState(() => _trials = []);
                        LabLocalStorage.instance.clearDraftTrials(widget.spec.id);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (_trials.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'No trials recorded yet. Collect readings on the Bench tab (aim for ${widget.spec.recommendedTrials}+ spread-out trials) or tap Manual to enter readings yourself.',
                    style: GoogleFonts.inter(fontSize: 12.5, color: ac.txt2, height: 1.4),
                  ),
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowHeight: 36,
                    dataRowMinHeight: 36,
                    dataRowMaxHeight: 42,
                    columnSpacing: 16,
                    columns: [
                      DataColumn(
                        label: Text('#',
                            style: GoogleFonts.sora(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: ac.txt)),
                      ),
                      ...widget.spec.columns.map((c) => DataColumn(
                            label: Text(c.header,
                                style: GoogleFonts.sora(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: ac.txt)),
                          )),
                      const DataColumn(label: SizedBox.shrink()),
                    ],
                    rows: List.generate(_trials.length, (idx) {
                      final row = _trials[idx];
                      return DataRow(cells: [
                        DataCell(Text('${idx + 1}',
                            style: GoogleFonts.inter(fontSize: 12, color: ac.muted))),
                        ...widget.spec.columns.map((c) {
                          final v = row.values[c.key];
                          return DataCell(Text(
                            v == null ? '—' : v.toStringAsFixed(c.decimals),
                            style: GoogleFonts.inter(fontSize: 12, color: ac.txt),
                          ));
                        }),
                        DataCell(IconButton(
                          icon: Icon(Icons.close_rounded, size: 16, color: ac.muted),
                          onPressed: () {
                            setState(() {
                              _trials = [..._trials]..removeAt(idx);
                            });
                            _persistTrials();
                          },
                        )),
                      ]);
                    }),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LabGraphWidget(spec: widget.spec, trials: _trials),
      ],
    );
  }

  // ── TAB 3 (Chemistry / Biology / CS): Subject-Specific Practical Guide ────
  Widget _buildSubjectGuideTab(AppColors ac) {
    final s = widget.spec;
    final materialHeading = switch (s.discipline) {
      LabDiscipline.chemistry => 'Apparatus & Reagents',
      LabDiscipline.biology => 'Biological Materials, Specimens & Apparatus',
      _ => 'Apparatus & System Architecture',
    };
    final theoryHeading = switch (s.discipline) {
      LabDiscipline.chemistry => 'Chemical Principles & Expected Reactions',
      LabDiscipline.biology => 'Biological Principles & Expected Features',
      _ => 'Computational Theory & Complexity',
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        _guideSection(ac, 'Experimental Aim', [s.aim]),
        _guideSection(ac, 'Key Equation / Reaction', [s.equation], highlight: true),
        _guideSection(ac, theoryHeading, [s.theory]),
        _guideSection(ac, materialHeading, s.apparatus, bulleted: true),
        _guideSection(ac, 'Experimental Procedure', s.procedure, numbered: true),
        _guideSection(ac, 'Precautions & Accuracy Notes', s.safetyAndAccuracyNotes,
            bulleted: true),
      ],
    );
  }

  Widget _guideSection(
    AppColors ac,
    String title,
    List<String> lines, {
    bool bulleted = false,
    bool numbered = false,
    bool highlight = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight ? ac.primaryBg : ac.surf,
        borderRadius: BorderRadius.circular(Rad.md),
        border: Border.all(
          color: highlight ? ac.primary.withValues(alpha: 0.35) : ac.bdr,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.sora(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: highlight ? ac.primary : ac.txt,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(lines.length, (i) {
            final prefix = numbered ? '${i + 1}. ' : (bulleted ? '• ' : '');
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                '$prefix${lines[i]}',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w400,
                  color: highlight ? ac.primary : ac.txt2,
                  height: 1.45,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
