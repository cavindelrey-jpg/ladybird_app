// lib/features/laboratory/ui/lab_report_view.dart
// Compulsory Subject-Specific Student Laboratory Report Editor & Assessment
// (Part 18 Stages 14–15 for Physics; Part 20 dedicated templates for Chemistry,
// Biology, and Computer Science). Students author their own reports offline,
// save drafts across restarts, export/share, and get detailed rubric feedback.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../../../theme/app_theme.dart';
import '../engines/lab_math_analysis.dart';
import '../engines/lab_report_evaluator.dart';
import '../models/lab_models.dart';
import '../storage/lab_local_storage.dart';

class LabReportView extends StatefulWidget {
  final LabExperimentSpec spec;
  final String studentName;
  final List<LabTrialRow> trials;
  final VoidCallback? onReportSaved;

  const LabReportView({
    super.key,
    required this.spec,
    required this.studentName,
    required this.trials,
    this.onReportSaved,
  });

  @override
  State<LabReportView> createState() => _LabReportViewState();
}

class _LabReportViewState extends State<LabReportView> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<int, int> _quizAnswers = {};
  LabReportEvaluation? _evaluation;
  bool _saving = false;

  late final List<(String key, String title, String hint, int lines)> _fields;

  @override
  void initState() {
    super.initState();
    _fields = _fieldsForDiscipline(widget.spec.discipline);
    for (final f in _fields) {
      _controllers[f.$1] = TextEditingController();
    }
  }

  List<(String, String, String, int)> _fieldsForDiscipline(LabDiscipline d) {
    switch (d) {
      case LabDiscipline.physics:
        return const [
          (
            'principle',
            '1. Scientific Principle, Formula & SI Units',
            'State the governing law, write the formula, and define every symbol with its SI unit...',
            3
          ),
          (
            'variables',
            '2. Physical Quantities & Variables',
            'Identify Independent, Dependent, Controlled, and Derived quantities...',
            2
          ),
          (
            'instruments',
            '3. Measuring Instruments & Precision',
            'Name each instrument used, its least count/resolution, and zero-error check...',
            2
          ),
          (
            'precautions',
            '4. Experiment-Specific Precautions',
            'State specific instrument, measurement, data, and experimental precautions (avoid generic filler)...',
            3
          ),
          (
            'calculations',
            '5. Linearisation, Gradient & Constant Calculation',
            'Show how you linearised the equation, calculated gradient m = Δy/Δx, intercept c, and the required constant with SI unit...',
            3
          ),
          (
            'errors',
            '6. Sources of Systematic & Random Error + Improvements',
            'Identify systematic vs random errors and concrete improvements...',
            3
          ),
          (
            'conclusion',
            '7. Evidence-Based Conclusion',
            'Directly answer the aim using your experimental constant, graph linearity, and % error...',
            3
          ),
        ];
      case LabDiscipline.chemistry:
        return const [
          (
            'reagents',
            '1. Apparatus, Reagents & Chemical Principle',
            'List reagents, concentrations, indicators/electrodes, and explain the chemical principle...',
            3
          ),
          (
            'equations',
            '2. Balanced Chemical Equations',
            'Write full balanced molecular and/or ionic equations with state symbols...',
            2
          ),
          (
            'observations',
            '3. Chemical Observations (Colour, Gas, Endpoint, ΔT)',
            'Record exact colour transitions, effervescence, temperature changes, or electrode deposits...',
            3
          ),
          (
            'inferences',
            '4. Inferences & Substance Identification',
            'Explain what each observation proves chemically (e.g. equivalence volume, cation identity)...',
            3
          ),
          (
            'conclusion',
            '5. Calculations & Conclusion',
            'Show any molarity/enthalpy/Faraday calculation and conclude directly against the aim...',
            3
          ),
        ];
      case LabDiscipline.biology:
        return const [
          (
            'specimens',
            '1. Biological Materials, Specimens & Apparatus',
            'State the prepared specimens, plant/animal tissue, stains/solutions, and apparatus used...',
            2
          ),
          (
            'features',
            '2. Observed Biological Features, Drawings & Labels',
            'Describe visible structures (cell wall, nucleus, vacuole, chloroplasts, phenotype counts) and key labels...',
            3
          ),
          (
            'interpretation',
            '3. Biological Interpretation & Mechanism',
            'Explain the biological mechanism (water potential/osmosis, limiting factors, active-site denaturation, Mendelian segregation)...',
            3
          ),
          (
            'conclusion',
            '4. Conclusion',
            'Formulate an evidence-based biological conclusion addressing the experimental aim...',
            3
          ),
        ];
      case LabDiscipline.computerScience:
        return const [
          (
            'principle',
            '1. Boolean / Algorithmic Specification',
            'State the Boolean identity, CPU register flow, or Big-O time complexity tested...',
            2
          ),
          (
            'observations',
            '2. Truth Table / Trace & Empirical Observations',
            'Explain how outputs or comparison counts behaved across inputs or array sizes N...',
            3
          ),
          (
            'conclusion',
            '3. Conclusion',
            'Verify whether empirical runs matched theoretical Boolean/complexity predictions...',
            3
          ),
        ];
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  int get _quizScore {
    int s = 0;
    for (var i = 0; i < widget.spec.quiz.length; i++) {
      if (_quizAnswers[i] == widget.spec.quiz[i].correctIndex) s++;
    }
    return s;
  }

  Map<String, String> _collectSections() => {
        for (final entry in _controllers.entries) entry.key: entry.value.text.trim(),
      };

  void _insertMeasurementsSummary() {
    final reg = widget.spec.graphSpec.showLinearRegression
        ? LabMathAnalysis.linearRegression(
            trials: widget.trials,
            graphSpec: widget.spec.graphSpec,
          )
        : null;
    final targetKey = widget.spec.discipline == LabDiscipline.physics
        ? 'calculations'
        : (widget.spec.discipline == LabDiscipline.biology
            ? 'interpretation'
            : 'observations');
    final ctrl = _controllers[targetKey];
    if (ctrl == null) return;
    final buf = StringBuffer();
    if (ctrl.text.trim().isNotEmpty) buf.writeln(ctrl.text.trim());
    buf.write('Recorded ${widget.trials.length} trials. ');
    if (reg != null) {
      buf.write(
          'Graph slope = ${reg.slope.toStringAsFixed(4)}, intercept = ${reg.intercept.toStringAsFixed(4)}, R² = ${reg.rSquared.toStringAsFixed(4)}. ');
      if (reg.derivedConstant != null &&
          widget.spec.graphSpec.derivedConstantName != null) {
        buf.write(
            '${widget.spec.graphSpec.derivedConstantName} = ${reg.derivedConstant!.toStringAsFixed(3)} ${widget.spec.graphSpec.derivedConstantUnit ?? ''}');
      }
    }
    ctrl.text = buf.toString().trim();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Inserted your measured summary into the report.')),
    );
  }

  Future<void> _assessAndSave({bool share = false}) async {
    setState(() => _saving = true);
    final sections = _collectSections();
    final reg = widget.spec.graphSpec.showLinearRegression
        ? LabMathAnalysis.linearRegression(
            trials: widget.trials,
            graphSpec: widget.spec.graphSpec,
          )
        : null;

    final eval = LabReportEvaluator.evaluate(
      spec: widget.spec,
      sections: sections,
      trials: widget.trials,
      regression: reg,
      quizScore: _quizScore,
      quizTotal: widget.spec.quiz.length,
    );

    final combinedObs = _fields
        .where((f) => f.$1 != 'conclusion')
        .map((f) => '${f.$2}\n${sections[f.$1] ?? ''}')
        .join('\n\n');

    final record = LabReportRecord(
      id: '${widget.spec.id}_${DateTime.now().millisecondsSinceEpoch}',
      experimentId: widget.spec.id,
      experimentTitle: widget.spec.title,
      discipline: widget.spec.discipline,
      studentName: widget.studentName,
      hypothesis: sections['principle'] ?? sections['reagents'] ?? sections['specimens'] ?? '',
      observations: combinedObs,
      conclusion: sections['conclusion'] ?? '',
      trials: widget.trials,
      slope: reg?.slope,
      rSquared: reg?.rSquared,
      derivedConstant: reg?.derivedConstant,
      percentError: reg?.percentError,
      quizScore: _quizScore,
      quizTotal: widget.spec.quiz.length,
      savedAt: DateTime.now(),
    );

    await LabLocalStorage.instance.saveReport(record);
    if (!mounted) return;
    setState(() {
      _evaluation = eval;
      _saving = false;
    });
    widget.onReportSaved?.call();

    if (share) {
      await Share.share(
        record.toFormattedPlainText(widget.spec),
        subject: 'Academia Lab Report — ${widget.spec.title}',
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Report saved offline • Rubric Score: ${eval.totalScore}/${eval.maxScore} (${eval.grade})',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      children: [
        // Header banner explaining authentic student-written reporting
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
                  Icon(Icons.edit_document, color: ac.primary, size: 19),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${widget.spec.discipline.label} Laboratory Report',
                      style: GoogleFonts.sora(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: ac.txt,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _insertMeasurementsSummary,
                    icon: const Icon(Icons.add_chart_rounded, size: 16),
                    label: const Text('Insert Data'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Aim: ${widget.spec.aim}',
                style: GoogleFonts.inter(fontSize: 12, color: ac.txt2, height: 1.4),
              ),
              const SizedBox(height: 4),
              Text(
                'Write your own scientific reasoning below — saved 100% offline on this device and assessed by the ${widget.spec.discipline.label} rubric.',
                style: GoogleFonts.inter(fontSize: 11.5, color: ac.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Structured Editable Report Sections
        ..._fields.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ac.surf,
                  borderRadius: BorderRadius.circular(Rad.md),
                  border: Border.all(color: ac.bdr),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.$2,
                      style: GoogleFonts.sora(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: ac.txt,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controllers[f.$1],
                      maxLines: f.$4,
                      style: GoogleFonts.inter(fontSize: 13, color: ac.txt),
                      decoration: InputDecoration(
                        hintText: f.$3,
                        hintStyle: GoogleFonts.inter(fontSize: 12, color: ac.muted),
                        filled: true,
                        fillColor: ac.surf2,
                        contentPadding: const EdgeInsets.all(10),
                      ),
                    ),
                  ],
                ),
              ),
            )),

        // Practical Mastery Quiz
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
                  Icon(Icons.quiz_outlined, color: ac.gold, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Practical Mastery Check ($_quizScore/${widget.spec.quiz.length})',
                    style: GoogleFonts.sora(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: ac.txt,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...List.generate(widget.spec.quiz.length, (qIdx) {
                final q = widget.spec.quiz[qIdx];
                final picked = _quizAnswers[qIdx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Q${qIdx + 1}. ${q.question}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: ac.txt,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(q.options.length, (oIdx) {
                        final isSelected = picked == oIdx;
                        final isCorrect = oIdx == q.correctIndex;
                        Color bg = ac.surf2;
                        Color border = ac.bdr;
                        if (picked != null) {
                          if (isCorrect) {
                            bg = ac.grnBg;
                            border = ac.grn;
                          } else if (isSelected) {
                            bg = ac.redBg;
                            border = ac.red;
                          }
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _quizAnswers[qIdx] = oIdx);
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 9),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: border),
                              ),
                              child: Text(
                                q.options[oIdx],
                                style: GoogleFonts.inter(fontSize: 12.5, color: ac.txt),
                              ),
                            ),
                          ),
                        );
                      }),
                      if (picked != null)
                        Text(
                          q.explanation,
                          style: GoogleFonts.inter(
                              fontSize: 11.5, color: ac.txt2, height: 1.35),
                        ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Action Buttons: Assess & Save Offline + Export/Share
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _saving ? null : () => _assessAndSave(share: false),
                icon: const Icon(Icons.fact_check_rounded, size: 18),
                label: Text(_saving ? 'Saving...' : 'Submit & Assess Report'),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: _saving ? null : () => _assessAndSave(share: true),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              icon: const Icon(Icons.share_rounded, size: 18),
              label: const Text('Export'),
            ),
          ],
        ),

        // Detailed Rubric Assessment Feedback Card (Stage 15)
        if (_evaluation != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ac.surf,
              borderRadius: BorderRadius.circular(Rad.md),
              border: Border.all(color: ac.primary.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.workspace_premium_rounded, color: ac.gold, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Report Assessment: ${_evaluation!.totalScore}/${_evaluation!.maxScore} • ${_evaluation!.grade}',
                        style: GoogleFonts.sora(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: ac.txt,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _evaluation!.summary,
                  style: GoogleFonts.inter(fontSize: 12.5, color: ac.txt2),
                ),
                const SizedBox(height: 10),
                ..._evaluation!.criteria.map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            c.passed
                                ? Icons.check_circle_rounded
                                : Icons.info_outline_rounded,
                            size: 17,
                            color: c.passed ? ac.grn : ac.org,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${c.name} (${c.score}/${c.maxScore})',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: ac.txt,
                                  ),
                                ),
                                Text(
                                  c.feedback,
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    color: ac.txt2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
