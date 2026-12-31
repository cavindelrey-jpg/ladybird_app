// lib/features/laboratory/ui/laboratory_hub_page.dart
// Redesigned Academia Laboratory Home — simple, calm, restrained scientific
// software entry screen:
//   1. Academia Laboratory title
//   2. One restrained technical laboratory illustration
//   3. Balanced 2 x 2 grid of the four subject laboratories:
//      Physics, Chemistry, Biology, Computer Science
//   4. Minimal access to saved local experiments and lab reports

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/app_user.dart';
import '../../../theme/app_theme.dart';
import '../data/lab_catalog.dart';
import '../models/lab_models.dart';
import '../models/lab_scene_model.dart';
import '../storage/lab_local_storage.dart';
import 'lab_illustrations.dart';
import 'open_laboratory_page.dart';
import 'subject_laboratory_page.dart';

class LaboratoryHubPage extends StatefulWidget {
  final AppUser user;

  const LaboratoryHubPage({super.key, required this.user});

  @override
  State<LaboratoryHubPage> createState() => _LaboratoryHubPageState();
}

class _LaboratoryHubPageState extends State<LaboratoryHubPage> {
  List<LabReportRecord> _savedReports = const [];
  List<SavedOpenLabExperiment> _savedOpenLabs = const [];

  @override
  void initState() {
    super.initState();
    _loadLocalSummary();
  }

  Future<void> _loadLocalSummary() async {
    final reports = await LabLocalStorage.instance.loadReports();
    final openLabs = await LabLocalStorage.instance.loadSavedOpenLabs();
    if (!mounted) return;
    setState(() {
      _savedReports = reports;
      _savedOpenLabs = openLabs;
    });
  }

  Color _accentFor(AppColors ac, LabDiscipline d) => switch (d) {
        LabDiscipline.physics => ac.primary,
        LabDiscipline.chemistry => ac.org,
        LabDiscipline.biology => ac.grn,
        LabDiscipline.computerScience => ac.pur,
      };

  String _subtitleFor(BuildContext context, LabDiscipline d) => switch (d) {
        LabDiscipline.physics =>
          context.tr('Mechanics, optics & circuits', 'Mécanique, optique et circuits'),
        LabDiscipline.chemistry =>
          context.tr('Titrations, reactions & heat', 'Titrages, réactions et chaleur'),
        LabDiscipline.biology =>
          context.tr('Microscopy, cells & physiology', 'Microscopie, cellules et physiologie'),
        LabDiscipline.computerScience =>
          context.tr('Logic, code, sheets & SQL', 'Logique, code, tableurs et SQL'),
      };

  void _openSubject(LabDiscipline discipline) {
    HapticFeedback.selectionClick();
    Navigator.of(context)
        .push(MaterialPageRoute(
          builder: (_) => SubjectLaboratoryPage(
            discipline: discipline,
            user: widget.user,
          ),
        ))
        .then((_) => _loadLocalSummary());
  }

  void _openSavedWorkSheet() {
    final ac = AppColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ac.surf,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.90,
        builder: (_, scrollCtrl) => DefaultTabController(
          length: 2,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('Saved Laboratory Work', 'Travaux enregistrés'),
                        style: GoogleFonts.sora(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: ac.txt,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: ac.txt2),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              TabBar(
                labelColor: ac.primary,
                unselectedLabelColor: ac.txt2,
                indicatorColor: ac.primary,
                labelStyle: GoogleFonts.inter(
                    fontSize: 13, fontWeight: FontWeight.w600),
                tabs: [
                  Tab(text: 'Open Lab (${_savedOpenLabs.length})'),
                  Tab(text: 'Reports (${_savedReports.length})'),
                ],
              ),
              Divider(height: 1, color: ac.bdr2),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildSavedOpenLabsList(ctx, scrollCtrl),
                    _buildSavedReportsList(ctx, scrollCtrl),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSavedOpenLabsList(
      BuildContext sheetCtx, ScrollController scrollCtrl) {
    final ac = AppColors.of(context);
    if (_savedOpenLabs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            'No saved Open Laboratory setups yet. Open any subject and build an experimental setup to save it locally.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 13, color: ac.txt2, height: 1.5),
          ),
        ),
      );
    }
    return ListView.separated(
      controller: scrollCtrl,
      padding: const EdgeInsets.all(16),
      itemCount: _savedOpenLabs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final exp = _savedOpenLabs[i];
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.pop(sheetCtx);
            Navigator.of(context)
                .push(MaterialPageRoute(
                  builder: (_) => OpenLaboratoryPage(
                    discipline: exp.discipline,
                    user: widget.user,
                    initialExperiment: exp,
                  ),
                ))
                .then((_) => _loadLocalSummary());
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ac.surf2,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ac.bdr),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exp.name,
                        style: GoogleFonts.sora(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: ac.txt,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${exp.discipline.label} • ${exp.nodes.length} apparatus • ${exp.observations.length} observations',
                        style: GoogleFonts.inter(fontSize: 11.5, color: ac.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: Icon(Icons.delete_outline_rounded,
                      size: 18, color: ac.red),
                  onPressed: () async {
                    await LabLocalStorage.instance.deleteOpenLab(exp.id);
                    await _loadLocalSummary();
                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSavedReportsList(
      BuildContext sheetCtx, ScrollController scrollCtrl) {
    final ac = AppColors.of(context);
    if (_savedReports.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            'No laboratory reports saved yet. Complete a prepared practical and save your written report offline.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 13, color: ac.txt2, height: 1.5),
          ),
        ),
      );
    }
    return ListView.separated(
      controller: scrollCtrl,
      padding: const EdgeInsets.all(16),
      itemCount: _savedReports.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final rep = _savedReports[i];
        final spec = LabCatalog.byId(rep.experimentId);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ac.surf2,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ac.bdr),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      rep.experimentTitle,
                      style: GoogleFonts.sora(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: ac.txt,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Export report',
                    icon: Icon(Icons.ios_share_rounded,
                        size: 18, color: ac.primary),
                    onPressed: () => Share.share(
                      rep.toFormattedPlainText(spec),
                      subject: 'Lab Report — ${rep.experimentTitle}',
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete report',
                    icon: Icon(Icons.delete_outline_rounded,
                        size: 18, color: ac.red),
                    onPressed: () async {
                      await LabLocalStorage.instance.deleteReport(rep.id);
                      await _loadLocalSummary();
                      if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                    },
                  ),
                ],
              ),
              Text(
                '${rep.discipline.label} • ${rep.trials.length} trials • ${rep.savedAt.toLocal().toString().split(' ').first}',
                style: GoogleFonts.inter(fontSize: 11.5, color: ac.muted),
              ),
              if (rep.conclusion.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  rep.conclusion,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(fontSize: 12, color: ac.txt2),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final totalSaved = _savedOpenLabs.length + _savedReports.length;

    return Scaffold(
      backgroundColor: ac.bg,
      appBar: AppBar(
        backgroundColor: ac.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          context.tr('Academia Laboratory', 'Laboratoire Academia'),
          style: GoogleFonts.sora(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: ac.txt,
          ),
        ),
        actions: [
          if (totalSaved > 0)
            IconButton(
              tooltip: context.tr('Saved Work', 'Travaux enregistrés'),
              onPressed: _openSavedWorkSheet,
              icon: Icon(Icons.folder_outlined, color: ac.txt2, size: 22),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Restrained technical laboratory illustration
              const LabHeroIllustration(height: 152),
              const SizedBox(height: 24),

              // 2. Clean section label
              Text(
                context.tr('Select a Laboratory', 'Choisir un laboratoire'),
                style: GoogleFonts.sora(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ac.txt2,
                  letterSpacing: 0.1,
                ),
              ),
              const SizedBox(height: 12),

              // 3. Balanced 2 x 2 grid of the four subject laboratories
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.05,
                children: [
                  _SubjectCard(
                    discipline: LabDiscipline.physics,
                    title: context.tr('Physics', 'Physique'),
                    subtitle: _subtitleFor(context, LabDiscipline.physics),
                    accent: _accentFor(ac, LabDiscipline.physics),
                    onTap: () => _openSubject(LabDiscipline.physics),
                  ),
                  _SubjectCard(
                    discipline: LabDiscipline.chemistry,
                    title: context.tr('Chemistry', 'Chimie'),
                    subtitle: _subtitleFor(context, LabDiscipline.chemistry),
                    accent: _accentFor(ac, LabDiscipline.chemistry),
                    onTap: () => _openSubject(LabDiscipline.chemistry),
                  ),
                  _SubjectCard(
                    discipline: LabDiscipline.biology,
                    title: context.tr('Biology', 'Biologie'),
                    subtitle: _subtitleFor(context, LabDiscipline.biology),
                    accent: _accentFor(ac, LabDiscipline.biology),
                    onTap: () => _openSubject(LabDiscipline.biology),
                  ),
                  _SubjectCard(
                    discipline: LabDiscipline.computerScience,
                    title: context.tr('Computer Science', 'Informatique'),
                    subtitle:
                        _subtitleFor(context, LabDiscipline.computerScience),
                    accent: _accentFor(ac, LabDiscipline.computerScience),
                    onTap: () => _openSubject(LabDiscipline.computerScience),
                  ),
                ],
              ),

              if (totalSaved > 0) ...[
                const SizedBox(height: 22),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _openSavedWorkSheet,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: ac.surf,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ac.bdr),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.inventory_2_outlined,
                            size: 20, color: ac.txt2),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('Saved Laboratory Work',
                                    'Travaux enregistrés'),
                                style: GoogleFonts.sora(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: ac.txt,
                                ),
                              ),
                              Text(
                                '${_savedOpenLabs.length} open lab setup(s) • ${_savedReports.length} practical report(s)',
                                style: GoogleFonts.inter(
                                    fontSize: 12, color: ac.muted),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: 20, color: ac.muted),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final LabDiscipline discipline;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  const _SubjectCard({
    required this.discipline,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    return Material(
      color: ac.surf,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ac.bdr),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SubjectEmblemIllustration(
                discipline: discipline,
                accentColor: accent,
                size: 46,
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.sora(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: ac.txt,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  height: 1.35,
                  color: ac.txt2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
