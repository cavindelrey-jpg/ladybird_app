// lib/features/laboratory/ui/physics_reconstruction_challenges_page.dart
// Part 19: Compulsory Physics Experiment Reconstruction Exercises (All 8
// progressive challenges from Identify Experiment to Design Your Own Experiment).
// 100% offline with local completion persistence.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../data/physics_methodology_data.dart';
import '../storage/lab_local_storage.dart';

class PhysicsReconstructionChallengesPage extends StatefulWidget {
  const PhysicsReconstructionChallengesPage({super.key});

  @override
  State<PhysicsReconstructionChallengesPage> createState() =>
      _PhysicsReconstructionChallengesPageState();
}

class _PhysicsReconstructionChallengesPageState
    extends State<PhysicsReconstructionChallengesPage> {
  Set<String> _completed = {};
  int _activeIndex = 0;

  // Interactive response state per challenge
  final Map<String, int> _mcqChoice = {};
  final Map<String, Set<int>> _multiChoices = {};
  final Map<String, TextEditingController> _textCtrls = {};
  final Map<String, (bool passed, String feedback)> _results = {};

  @override
  void initState() {
    super.initState();
    for (final c in PhysicsMethodologyData.challenges) {
      _textCtrls[c.id] = TextEditingController();
      _multiChoices[c.id] = <int>{};
    }
    _loadCompleted();
  }

  @override
  void dispose() {
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCompleted() async {
    final ids = await LabLocalStorage.instance.loadCompletedIds();
    if (!mounted) return;
    setState(() => _completed = ids);
  }

  Future<void> _evaluateCurrent(PhysicsReconstructionChallenge ch) async {
    bool passed = false;
    String feedback = '';

    if (ch.options != null && ch.correctOptionIndex != null) {
      final pick = _mcqChoice[ch.id];
      if (pick == null) {
        feedback = 'Select one option before submitting.';
      } else if (pick == ch.correctOptionIndex) {
        passed = true;
        feedback = 'Correct! ${ch.modelExplanation}';
      } else {
        feedback = 'Not quite. ${ch.modelExplanation}';
      }
    } else if (ch.multiSelectItems != null && ch.correctMultiIndices != null) {
      final picked = _multiChoices[ch.id] ?? const <int>{};
      final expected = ch.correctMultiIndices!;
      if (picked.length == expected.length && picked.containsAll(expected)) {
        passed = true;
        feedback = 'Exact apparatus reconstruction! ${ch.modelExplanation}';
      } else {
        feedback =
            'Check your selection — include every required instrument and exclude distractors. ${ch.modelExplanation}';
      }
    } else if (ch.expectedNumericAnswer != null) {
      final raw = _textCtrls[ch.id]?.text.trim().replaceAll(',', '.') ?? '';
      final parsed = double.tryParse(raw);
      if (parsed == null) {
        feedback = 'Enter a numeric value (${ch.numericUnit ?? ''}).';
      } else if ((parsed - ch.expectedNumericAnswer!).abs() <=
          (ch.numericTolerance ?? 0.1)) {
        passed = true;
        feedback =
            'Accurate calculation ($parsed ${ch.numericUnit ?? ''})! ${ch.modelExplanation}';
      } else {
        feedback =
            'Expected ≈ ${ch.expectedNumericAnswer} ${ch.numericUnit ?? ''}. ${ch.modelExplanation}';
      }
    } else {
      // Written reasoning / Challenge 7 & Challenge 8 (Design Your Own Experiment)
      final text = (_textCtrls[ch.id]?.text ?? '').trim().toLowerCase();
      final hits = ch.rubricKeywords.where((k) => text.contains(k.toLowerCase())).length;
      if (text.length < 40) {
        feedback =
            'Write a fuller scientific explanation addressing variables, instruments, and analysis (at least 2 sentences).';
      } else if (hits >= 3) {
        passed = true;
        feedback =
            'Strong independent reconstruction ($hits/${ch.rubricKeywords.length} key concepts matched)! Model reference: ${ch.modelExplanation}';
      } else {
        feedback =
            'Good start ($hits/${ch.rubricKeywords.length} key concepts). Compare with model reasoning: ${ch.modelExplanation}';
      }
    }

    if (passed) {
      await LabLocalStorage.instance.markCompleted(ch.id);
      _completed.add(ch.id);
    }
    if (!mounted) return;
    setState(() {
      _results[ch.id] = (passed, feedback);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final challenges = PhysicsMethodologyData.challenges;
    final ch = challenges[_activeIndex];
    final res = _results[ch.id];

    return Scaffold(
      backgroundColor: ac.bg,
      appBar: AppBar(
        backgroundColor: ac.surf,
        foregroundColor: ac.txt,
        elevation: 0,
        title: Text(
          'Physics Reconstruction Challenges',
          style: GoogleFonts.sora(fontSize: 15.5, fontWeight: FontWeight.w700, color: ac.txt),
        ),
      ),
      body: Column(
        children: [
          // Horizontal challenge selector chips (1..8)
          Container(
            color: ac.surf,
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: challenges.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final item = challenges[i];
                  final active = i == _activeIndex;
                  final done = _completed.contains(item.id);
                  return ChoiceChip(
                    selected: active,
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (done) ...[
                          Icon(Icons.check_circle_rounded, size: 14, color: ac.grn),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          'Ch. ${item.number}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: active ? ac.primary : ac.txt,
                          ),
                        ),
                      ],
                    ),
                    selectedColor: ac.primaryBg,
                    onSelected: (_) => setState(() => _activeIndex = i),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ac.surf,
                    borderRadius: BorderRadius.circular(Rad.md),
                    border: Border.all(color: ac.bdr),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ch.title,
                        style: GoogleFonts.sora(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: ac.txt,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ch.subtitle,
                        style: GoogleFonts.inter(fontSize: 12, color: ac.primary, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: ac.surf2,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ac.bdr2),
                        ),
                        child: Text(
                          ch.scenario,
                          style: GoogleFonts.inter(fontSize: 13, color: ac.txt, height: 1.45),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        ch.prompts.first,
                        style: GoogleFonts.inter(
                            fontSize: 13, fontWeight: FontWeight.w700, color: ac.txt),
                      ),
                      const SizedBox(height: 10),

                      // Option A: Single-choice MCQ
                      if (ch.options != null)
                        ...List.generate(ch.options!.length, (idx) {
                          final selected = _mcqChoice[ch.id] == idx;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _mcqChoice[ch.id] = idx);
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 11),
                                decoration: BoxDecoration(
                                  color: selected ? ac.primaryBg : ac.surf2,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected ? ac.primary : ac.bdr,
                                  ),
                                ),
                                child: Text(
                                  ch.options![idx],
                                  style: GoogleFonts.inter(fontSize: 13, color: ac.txt),
                                ),
                              ),
                            ),
                          );
                        }),

                      // Option B: Multi-select Apparatus Reconstruction
                      if (ch.multiSelectItems != null)
                        ...List.generate(ch.multiSelectItems!.length, (idx) {
                          final set = _multiChoices[ch.id]!;
                          final selected = set.contains(idx);
                          return CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: selected,
                            title: Text(
                              ch.multiSelectItems![idx],
                              style: GoogleFonts.inter(fontSize: 13, color: ac.txt),
                            ),
                            onChanged: (v) => setState(() {
                              if (v == true) {
                                set.add(idx);
                              } else {
                                set.remove(idx);
                              }
                            }),
                          );
                        }),

                      // Option C: Numeric or Open-Ended Scientific Reasoning
                      if (ch.options == null && ch.multiSelectItems == null)
                        TextField(
                          controller: _textCtrls[ch.id],
                          maxLines: ch.expectedNumericAnswer != null ? 1 : 6,
                          keyboardType: ch.expectedNumericAnswer != null
                              ? const TextInputType.numberWithOptions(
                                  decimal: true, signed: true)
                              : TextInputType.multiline,
                          style: GoogleFonts.inter(fontSize: 13.5, color: ac.txt),
                          decoration: InputDecoration(
                            hintText: ch.expectedNumericAnswer != null
                                ? 'Enter value (${ch.numericUnit ?? ''})'
                                : 'Type your full experimental reconstruction...',
                            hintStyle: GoogleFonts.inter(fontSize: 12.5, color: ac.muted),
                            filled: true,
                            fillColor: ac.surf2,
                          ),
                        ),

                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _evaluateCurrent(ch),
                              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                              label: const Text('Submit & Evaluate'),
                            ),
                          ),
                          if (_activeIndex < challenges.length - 1) ...[
                            const SizedBox(width: 10),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 52),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                              ),
                              onPressed: () =>
                                  setState(() => _activeIndex = _activeIndex + 1),
                              child: const Text('Next →'),
                            ),
                          ],
                        ],
                      ),

                      if (res != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: res.$1 ? ac.grnBg : ac.orgBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: res.$1 ? ac.grn : ac.org),
                          ),
                          child: Text(
                            res.$2,
                            style: GoogleFonts.inter(
                              fontSize: 12.5,
                              color: ac.txt,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
