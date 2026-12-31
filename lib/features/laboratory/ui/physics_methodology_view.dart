// lib/features/laboratory/ui/physics_methodology_view.dart
// Part 18: Exclusive Physics Experimental Reconstruction Methodology view
// (Stages 1–6 & Stage 9 Linearisation). Teaches students how to reconstruct
// a Physics investigation independently from Aim -> Formula -> Quantities ->
// Instruments -> Precautions -> Setup -> Linearisation.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../data/physics_methodology_data.dart';
import '../models/lab_models.dart';

class PhysicsMethodologyView extends StatefulWidget {
  final LabExperimentSpec spec;
  final VoidCallback onProceedToBench;

  const PhysicsMethodologyView({
    super.key,
    required this.spec,
    required this.onProceedToBench,
  });

  @override
  State<PhysicsMethodologyView> createState() => _PhysicsMethodologyViewState();
}

class _PhysicsMethodologyViewState extends State<PhysicsMethodologyView> {
  int? _pickedFormula;
  final Set<String> _pickedInstruments = {};
  bool _checkedInstruments = false;
  int? _pickedLinearisation;

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final meta = PhysicsMethodologyData.forExperiment(widget.spec.id);
    final allInstrumentNames = [
      ...meta.instruments.map((i) => i.instrument),
      ...meta.distractorInstruments,
    ]..sort();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        _stageCard(
          ac,
          stage: 'STAGE 1',
          title: 'Experimental Aim & Scientific Principle',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.spec.aim,
                  style: GoogleFonts.inter(fontSize: 13.5, color: ac.txt, height: 1.45)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ac.primaryBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lightbulb_outline_rounded, size: 17, color: ac.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Principle: ${meta.principle}',
                        style: GoogleFonts.inter(
                            fontSize: 12, fontWeight: FontWeight.w600, color: ac.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // STAGE 2: Interactive Formula Identification
        _stageCard(
          ac,
          stage: 'STAGE 2',
          title: 'Identify the Associated Formula',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select the governing equation that emerges from this principle:',
                style: GoogleFonts.inter(fontSize: 12.5, color: ac.txt2),
              ),
              const SizedBox(height: 10),
              ...List.generate(meta.formulaChoices.length, (i) {
                final chosen = _pickedFormula == i;
                final correct = i == meta.correctFormulaIndex;
                Color borderColor = ac.bdr;
                Color bg = ac.surf2;
                if (_pickedFormula != null) {
                  if (correct) {
                    borderColor = ac.grn;
                    bg = ac.grnBg;
                  } else if (chosen) {
                    borderColor = ac.red;
                    bg = ac.redBg;
                  }
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => _pickedFormula = i),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderColor),
                      ),
                      child: Text(
                        meta.formulaChoices[i],
                        style: GoogleFonts.sora(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: ac.txt,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              if (_pickedFormula != null) ...[
                const SizedBox(height: 4),
                Text(
                  meta.formulaDerivationNote,
                  style: GoogleFonts.inter(fontSize: 12, color: ac.txt2, height: 1.4),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // STAGE 3: Decompose Formula into Physical Quantities
        _stageCard(
          ac,
          stage: 'STAGE 3',
          title: 'Decompose into Physical Quantities',
          child: Column(
            children: meta.quantities
                .map((q) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ac.surf2,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: ac.bdr2),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: ac.primaryBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              q.symbol,
                              style: GoogleFonts.sora(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: ac.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${q.quantity} (${q.siUnit})',
                                        style: GoogleFonts.inter(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: ac.txt,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: ac.goldBg,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        q.role,
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: ac.gold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  q.measurementMethod,
                                  style: GoogleFonts.inter(fontSize: 11.5, color: ac.txt2),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 12),

        // STAGE 4: Instrument Selection Exercise + Precision / Least Count
        _stageCard(
          ac,
          stage: 'STAGE 4',
          title: 'Select Measuring Instruments & Precision',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select the measuring instruments required for this experiment (reject distractors):',
                style: GoogleFonts.inter(fontSize: 12.5, color: ac.txt2),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: allInstrumentNames.map((name) {
                  final selected = _pickedInstruments.contains(name);
                  final isRequired =
                      meta.instruments.any((i) => i.instrument == name);
                  Color? bg;
                  if (_checkedInstruments) {
                    if (isRequired && selected) bg = ac.grnBg;
                    if (!isRequired && selected) bg = ac.redBg;
                  }
                  return FilterChip(
                    label: Text(name,
                        style: GoogleFonts.inter(fontSize: 12, color: ac.txt)),
                    selected: selected,
                    selectedColor: bg ?? ac.primaryBg,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _pickedInstruments.add(name);
                      } else {
                        _pickedInstruments.remove(name);
                      }
                      _checkedInstruments = false;
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => setState(() => _checkedInstruments = true),
                icon: const Icon(Icons.fact_check_outlined, size: 17),
                label: const Text('Verify Instrument Selection'),
              ),
              if (_checkedInstruments) ...[
                const SizedBox(height: 10),
                ...meta.instruments.map((inst) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '• ${inst.instrument} (${inst.quantity}): Range ${inst.range}, Least Count ${inst.leastCount} — ${inst.uncertaintyNote}',
                        style: GoogleFonts.inter(fontSize: 11.5, color: ac.txt2, height: 1.35),
                      ),
                    )),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // STAGE 5: Categorised Experiment-Specific Precautions
        _stageCard(
          ac,
          stage: 'STAGE 5',
          title: 'Experiment-Specific Precautions',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _precautionList(ac, 'Instrument Precautions', meta.precautions.instrument),
              _precautionList(ac, 'Measurement Precautions', meta.precautions.measurement),
              _precautionList(ac, 'Data Precautions', meta.precautions.data),
              _precautionList(ac, 'Experimental Precautions', meta.precautions.experimental),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // STAGE 9: Mathematical Linearisation (y = mx + c)
        _stageCard(
          ac,
          stage: 'STAGE 9',
          title: 'Mathematical Linearisation (y = mx + c)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Original: ${meta.linearisation.originalEquation}\nLinearised: ${meta.linearisation.linearForm}',
                style: GoogleFonts.sora(
                    fontSize: 12.5, fontWeight: FontWeight.w700, color: ac.primary),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose the correct axes to analyse this relationship:',
                style: GoogleFonts.inter(fontSize: 12, color: ac.txt2),
              ),
              const SizedBox(height: 8),
              ...List.generate(meta.linearisation.axisOptions.length, (i) {
                final chosen = _pickedLinearisation == i;
                final correct = i == meta.linearisation.correctAxisOptionIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => _pickedLinearisation = i),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: _pickedLinearisation == null
                            ? ac.surf2
                            : (correct
                                ? ac.grnBg
                                : (chosen ? ac.redBg : ac.surf2)),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _pickedLinearisation == null
                              ? ac.bdr
                              : (correct ? ac.grn : (chosen ? ac.red : ac.bdr)),
                        ),
                      ),
                      child: Text(
                        meta.linearisation.axisOptions[i],
                        style: GoogleFonts.inter(fontSize: 12.5, color: ac.txt),
                      ),
                    ),
                  ),
                );
              }),
              if (_pickedLinearisation != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Gradient: ${meta.linearisation.gradientMeaning}\nIntercept: ${meta.linearisation.interceptMeaning}\n${meta.linearisation.explanation}',
                  style: GoogleFonts.inter(fontSize: 12, color: ac.txt2, height: 1.4),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: widget.onProceedToBench,
          icon: const Icon(Icons.science_rounded),
          label: const Text('Proceed to Stage 6–7: Interactive Bench'),
        ),
      ],
    );
  }

  Widget _stageCard(
    AppColors ac, {
    required String stage,
    required String title,
    required Widget child,
  }) {
    return Container(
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: ac.primaryBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  stage,
                  style: GoogleFonts.sora(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: ac.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.sora(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: ac.txt,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _precautionList(AppColors ac, String heading, List<String> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading,
              style: GoogleFonts.inter(
                  fontSize: 12, fontWeight: FontWeight.w700, color: ac.txt)),
          const SizedBox(height: 3),
          ...items.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text('• $t',
                    style: GoogleFonts.inter(
                        fontSize: 12, color: ac.txt2, height: 1.35)),
              )),
        ],
      ),
    );
  }
}
