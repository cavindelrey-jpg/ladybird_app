// lib/features/laboratory/engines/lab_report_evaluator.dart
// Pure-Dart subject-specific rubric evaluator for Student Laboratory Reports
// (Part 18 Stage 15 for Physics; Part 20 subject-specific rubrics for Chemistry,
// Biology, and Computer Science). Never rewards blank or generic filler copy.

import '../data/physics_methodology_data.dart';
import '../models/lab_models.dart';

class LabRubricCriterion {
  final String name;
  final int score;
  final int maxScore;
  final String feedback;

  const LabRubricCriterion({
    required this.name,
    required this.score,
    required this.maxScore,
    required this.feedback,
  });

  bool get passed => score >= (maxScore * 0.7).ceil();
}

class LabReportEvaluation {
  final int totalScore;
  final int maxScore;
  final String grade;
  final List<LabRubricCriterion> criteria;
  final String summary;

  const LabReportEvaluation({
    required this.totalScore,
    required this.maxScore,
    required this.grade,
    required this.criteria,
    required this.summary,
  });

  double get percent => maxScore == 0 ? 0 : (totalScore / maxScore) * 100.0;
}

class LabReportEvaluator {
  LabReportEvaluator._();

  static LabReportEvaluation evaluate({
    required LabExperimentSpec spec,
    required Map<String, String> sections,
    required List<LabTrialRow> trials,
    required LabRegressionResult? regression,
    required int quizScore,
    required int quizTotal,
  }) {
    switch (spec.discipline) {
      case LabDiscipline.physics:
        return _evaluatePhysics(spec, sections, trials, regression, quizScore, quizTotal);
      case LabDiscipline.chemistry:
        return _evaluateChemistry(spec, sections, trials, quizScore, quizTotal);
      case LabDiscipline.biology:
        return _evaluateBiology(spec, sections, trials, quizScore, quizTotal);
      case LabDiscipline.computerScience:
        return _evaluateCs(spec, sections, trials, quizScore, quizTotal);
    }
  }

  static bool _isGenericFiller(String text) {
    final clean = text.trim().toLowerCase();
    if (clean.length < 18) return true;
    const fillerPhrases = [
      'avoid errors',
      'experiment worked',
      'it was good',
      'i learned a lot',
      'done successfully',
      'no errors',
    ];
    return fillerPhrases.any((p) => clean == p || (clean.length < 30 && clean.contains(p)));
  }

  static LabReportEvaluation _evaluatePhysics(
    LabExperimentSpec spec,
    Map<String, String> s,
    List<LabTrialRow> trials,
    LabRegressionResult? reg,
    int quizScore,
    int quizTotal,
  ) {
    final meta = PhysicsMethodologyData.forExperiment(spec.id);
    final criteria = <LabRubricCriterion>[];

    // 1. Principle, Formula & Symbols (15 pts)
    final principleText = '${s['principle'] ?? ''} ${s['formula'] ?? ''}'.trim();
    final hasEqChars = principleText.contains('=') || principleText.contains('∝');
    final hasUnitMention = RegExp(r'\b(m|s|kg|n|v|a|cm|kpa|°)\b', caseSensitive: false)
        .hasMatch(principleText);
    final pScore = principleText.length < 20
        ? 3
        : (hasEqChars && hasUnitMention ? 15 : (hasEqChars ? 11 : 7));
    criteria.add(LabRubricCriterion(
      name: 'Principle, Formula & SI Units',
      score: pScore,
      maxScore: 15,
      feedback: pScore >= 14
          ? 'Strong: equation, physical principle, and SI units clearly stated.'
          : 'Include the governing equation (${spec.equation}), define every symbol, and state its SI unit.',
    ));

    // 2. Quantities, Variables & Instruments (15 pts)
    final qText = '${s['variables'] ?? ''} ${s['instruments'] ?? ''}'.toLowerCase();
    final mentionsVar = qText.contains('independent') || qText.contains('dependent') || qText.contains('control');
    final mentionsInstr = meta.instruments.any(
      (i) => qText.contains(i.instrument.toLowerCase().split(' ').first),
    );
    final qScore = qText.length < 18
        ? 3
        : (mentionsVar && mentionsInstr ? 15 : (mentionsVar || mentionsInstr ? 10 : 6));
    criteria.add(LabRubricCriterion(
      name: 'Quantities & Measuring Instruments',
      score: qScore,
      maxScore: 15,
      feedback: qScore >= 14
          ? 'Correctly identifies variables and appropriate measuring instruments.'
          : 'Explicitly classify Independent/Dependent/Controlled variables and name measuring instruments with least count.',
    ));

    // 3. Specific Precautions (15 pts)
    final prec = s['precautions'] ?? '';
    final precScore = _isGenericFiller(prec)
        ? 3
        : (prec.length >= 60 ? 15 : 10);
    criteria.add(LabRubricCriterion(
      name: 'Experiment-Specific Precautions',
      score: precScore,
      maxScore: 15,
      feedback: precScore >= 14
          ? 'Specific, actionable precautions (avoiding generic filler).'
          : 'Avoid generic statements like "avoid errors". Specify parallax, zero error, repeat timing, or controlled variables.',
    ));

    // 4. Data Tabulation & Measurements (20 pts)
    final tScore = trials.length >= spec.recommendedTrials
        ? 20
        : (trials.length >= 3 ? 14 : (trials.isNotEmpty ? 7 : 0));
    criteria.add(LabRubricCriterion(
      name: 'Observation Table & Measurements',
      score: tScore,
      maxScore: 20,
      feedback: tScore >= 18
          ? 'Complete dataset (${trials.length} trials) with proper SI column headers.'
          : 'Record at least ${spec.recommendedTrials} spread-out trials in the Digital Lab Notebook.',
    ));

    // 5. Mathematical Linearisation, Graph & Constant (20 pts)
    final calcText = s['calculations'] ?? '';
    final hasNumbers = RegExp(r'\d+(\.\d+)?').hasMatch(calcText);
    int gScore = 0;
    if (reg != null && reg.sampleCount >= 3) gScore += 10;
    if (hasNumbers && calcText.length >= 25) gScore += 10;
    criteria.add(LabRubricCriterion(
      name: 'Linearisation, Graph & Derived Constant',
      score: gScore,
      maxScore: 20,
      feedback: gScore >= 18
          ? 'Graphical analysis and gradient/constant derivation verified.'
          : 'Plot at least 3 points, inspect the gradient/intercept, and show your own calculation with SI units in Calculations.',
    ));

    // 6. Error Evaluation & Evidence-Based Conclusion (15 pts)
    final errText = s['errors'] ?? '';
    final concText = s['conclusion'] ?? '';
    final lowerConc = concText.toLowerCase();
    final hitsKeyword = meta.keyReportKeywords.any((k) => lowerConc.contains(k));
    int cScore = 0;
    if (!_isGenericFiller(errText) && errText.length >= 30) cScore += 7;
    if (!_isGenericFiller(concText) && hitsKeyword) {
      cScore += 8;
    } else if (!_isGenericFiller(concText)) {
      cScore += 4;
    }
    criteria.add(LabRubricCriterion(
      name: 'Error Analysis & Conclusion',
      score: cScore,
      maxScore: 15,
      feedback: cScore >= 13
          ? 'Evidence-backed conclusion linking your results directly to the experimental aim.'
          : 'Distinguish systematic vs random errors, suggest concrete improvements, and cite your experimental result in the conclusion.',
    ));

    return _buildSummary(criteria);
  }

  static LabReportEvaluation _evaluateChemistry(
    LabExperimentSpec spec,
    Map<String, String> s,
    List<LabTrialRow> trials,
    int quizScore,
    int quizTotal,
  ) {
    final criteria = <LabRubricCriterion>[];
    final reagents = s['reagents'] ?? '';
    criteria.add(LabRubricCriterion(
      name: 'Apparatus, Reagents & Chemical Principle',
      score: _isGenericFiller(reagents) ? 5 : 20,
      maxScore: 20,
      feedback: _isGenericFiller(reagents)
          ? 'List key reagents, indicators/electrodes, and state the chemical principle.'
          : 'Reagents and chemical principle clearly identified.',
    ));

    final eqText = s['equations'] ?? '';
    final hasArrow = eqText.contains('->') || eqText.contains('→') || eqText.contains('=');
    criteria.add(LabRubricCriterion(
      name: 'Balanced Chemical Equations',
      score: eqText.length < 10 ? 0 : (hasArrow ? 20 : 12),
      maxScore: 20,
      feedback: hasArrow
          ? 'Chemical equation representation included.'
          : 'Write the balanced reaction equation (e.g. ${spec.equation}).',
    ));

    final obs = s['observations'] ?? '';
    criteria.add(LabRubricCriterion(
      name: 'Chemical Observations & Data (${trials.length} trials)',
      score: (_isGenericFiller(obs) ? 4 : 15) + (trials.length >= 3 ? 10 : trials.length * 3),
      maxScore: 25,
      feedback: trials.length >= 3 && !_isGenericFiller(obs)
          ? 'Detailed observations (colour/gas/temperature) backed by logged trials.'
          : 'Describe observable changes (colour, effervescence, endpoint, ΔT) and log at least 3 measurements.',
    ));

    final inf = s['inferences'] ?? '';
    criteria.add(LabRubricCriterion(
      name: 'Inferences & Substance Identification',
      score: _isGenericFiller(inf) ? 4 : 15,
      maxScore: 15,
      feedback: _isGenericFiller(inf)
          ? 'State what your observations prove chemically (e.g. endpoint equivalence, cation identity, ion migration).'
          : 'Sound chemical inferences drawn from experimental evidence.',
    ));

    final conc = s['conclusion'] ?? '';
    criteria.add(LabRubricCriterion(
      name: 'Calculations & Conclusion',
      score: _isGenericFiller(conc) ? 5 : 20,
      maxScore: 20,
      feedback: _isGenericFiller(conc)
          ? 'Conclude by answering the experimental aim with your quantitative or qualitative result.'
          : 'Clear chemistry conclusion aligned with the experimental aim.',
    ));

    return _buildSummary(criteria);
  }

  static LabReportEvaluation _evaluateBiology(
    LabExperimentSpec spec,
    Map<String, String> s,
    List<LabTrialRow> trials,
    int quizScore,
    int quizTotal,
  ) {
    final criteria = <LabRubricCriterion>[];
    final mats = s['specimens'] ?? '';
    criteria.add(LabRubricCriterion(
      name: 'Biological Materials & Specimens',
      score: _isGenericFiller(mats) ? 5 : 20,
      maxScore: 20,
      feedback: _isGenericFiller(mats)
          ? 'Identify the biological specimens, solutions, and apparatus used.'
          : 'Biological specimens and materials clearly recorded.',
    ));

    final features = s['features'] ?? '';
    criteria.add(LabRubricCriterion(
      name: 'Biological Features, Drawings & Labels',
      score: _isGenericFiller(features) ? 5 : 25,
      maxScore: 25,
      feedback: _isGenericFiller(features)
          ? 'Describe observable biological structures (cell wall, vacuole, chloroplasts, nuclei, phenotype counts) and key labels.'
          : 'Clear structural/physiological biological features documented.',
    ));

    criteria.add(LabRubricCriterion(
      name: 'Quantitative Measurements (${trials.length} trials)',
      score: trials.length >= 3 ? 20 : trials.length * 6,
      maxScore: 20,
      feedback: trials.length >= 3
          ? 'Reliable biological dataset recorded across conditions.'
          : 'Record at least 3 biological measurements (magnification/FOV, % mass change, O₂ bubbles, enzyme rate, or offspring ratio).',
    ));

    final interp = s['interpretation'] ?? '';
    criteria.add(LabRubricCriterion(
      name: 'Biological Interpretation & Explanation',
      score: _isGenericFiller(interp) ? 4 : 20,
      maxScore: 20,
      feedback: _isGenericFiller(interp)
          ? 'Explain the underlying biological mechanism (osmosis/water potential, limiting factors, denaturation, or segregation).'
          : 'Strong biological explanation connecting structure/mechanism to data.',
    ));

    final conc = s['conclusion'] ?? '';
    criteria.add(LabRubricCriterion(
      name: 'Conclusion',
      score: _isGenericFiller(conc) ? 4 : 15,
      maxScore: 15,
      feedback: _isGenericFiller(conc)
          ? 'Formulate a concise conclusion addressing the biological aim.'
          : 'Evidence-based biological conclusion.',
    ));

    return _buildSummary(criteria);
  }

  static LabReportEvaluation _evaluateCs(
    LabExperimentSpec spec,
    Map<String, String> s,
    List<LabTrialRow> trials,
    int quizScore,
    int quizTotal,
  ) {
    final criteria = <LabRubricCriterion>[];
    final principle = s['principle'] ?? '';
    criteria.add(LabRubricCriterion(
      name: 'Boolean / Algorithmic Specification',
      score: _isGenericFiller(principle) ? 6 : 25,
      maxScore: 25,
      feedback: _isGenericFiller(principle)
          ? 'State the Boolean expression, algorithm complexity, or CPU register flow.'
          : 'Accurate formal computer science specification.',
    ));
    criteria.add(LabRubricCriterion(
      name: 'Truth Table / Empirical Runs (${trials.length} trials)',
      score: trials.length >= 3 ? 35 : trials.length * 10,
      maxScore: 35,
      feedback: trials.length >= 3
          ? 'Complete set of input states / empirical runs logged.'
          : 'Log at least 3–4 input combinations or array sizes in the data table.',
    ));
    final obs = s['observations'] ?? '';
    final conc = s['conclusion'] ?? '';
    criteria.add(LabRubricCriterion(
      name: 'Trace Analysis & Conclusion',
      score: (_isGenericFiller(obs) ? 5 : 20) + (_isGenericFiller(conc) ? 5 : 20),
      maxScore: 40,
      feedback: !_isGenericFiller(obs) && !_isGenericFiller(conc)
          ? 'Clear computational reasoning and verified conclusion.'
          : 'Explain observed outputs/operation growth and conclude against the theoretical prediction.',
    ));
    return _buildSummary(criteria);
  }

  static LabReportEvaluation _buildSummary(List<LabRubricCriterion> criteria) {
    final total = criteria.fold<int>(0, (sum, c) => sum + c.score);
    final max = criteria.fold<int>(0, (sum, c) => sum + c.maxScore);
    final pct = max == 0 ? 0.0 : (total / max) * 100.0;
    final grade = pct >= 85
        ? 'A (Distinction)'
        : (pct >= 70
            ? 'B (Merit)'
            : (pct >= 55 ? 'C (Pass)' : 'Needs Revision'));
    final weak = criteria.where((c) => !c.passed).map((c) => c.name).toList();
    final summary = weak.isEmpty
        ? 'Outstanding scientific report! Every rubric criterion meets experimental standards.'
        : 'Good progress. Strengthen: ${weak.join(', ')}.';
    return LabReportEvaluation(
      totalScore: total,
      maxScore: max,
      grade: grade,
      criteria: criteria,
      summary: summary,
    );
  }
}
