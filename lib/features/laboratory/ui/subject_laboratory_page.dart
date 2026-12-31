// lib/features/laboratory/ui/subject_laboratory_page.dart
// Individual Subject Laboratory (Physics, Chemistry, Biology, or Computer Science)
// organised into three clear, non-cluttered sections:
//   A. Equipment Library     — searchable catalogue with purpose, usage & experiments
//   B. Prepared Experiments  — genuinely implemented syllabus practicals & enrichments
//   C. Open Laboratory       — Tinkercad-style free construction bench & saved setups

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/app_user.dart';
import '../../../theme/app_theme.dart';
import '../data/lab_catalog.dart';
import '../data/lab_equipment_catalog.dart';
import '../models/lab_equipment_model.dart';
import '../models/lab_models.dart';
import '../models/lab_scene_model.dart';
import '../storage/lab_local_storage.dart';
import 'experiment_runner_page.dart';
import 'lab_illustrations.dart';
import 'open_laboratory_page.dart';
import 'physics_reconstruction_challenges_page.dart';

class SubjectLaboratoryPage extends StatefulWidget {
  final LabDiscipline discipline;
  final AppUser user;
  final int initialSectionIndex;

  const SubjectLaboratoryPage({
    super.key,
    required this.discipline,
    required this.user,
    this.initialSectionIndex = 1, // Default to Prepared Experiments or 0 for Equipment
  });

  @override
  State<SubjectLaboratoryPage> createState() => _SubjectLaboratoryPageState();
}

class _SubjectLaboratoryPageState extends State<SubjectLaboratoryPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _eqSearchCtrl = TextEditingController();
  String _eqQuery = '';
  String? _eqCategory;
  Set<String> _completedIds = const {};
  List<SavedOpenLabExperiment> _savedOpenLabs = const [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialSectionIndex.clamp(0, 2),
    );
    _refreshLocalData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _eqSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshLocalData() async {
    final completed = await LabLocalStorage.instance.loadCompletedIds();
    final saved = await LabLocalStorage.instance
        .loadSavedOpenLabs(discipline: widget.discipline);
    if (!mounted) return;
    setState(() {
      _completedIds = completed;
      _savedOpenLabs = saved;
    });
  }

  Color _accent(AppColors ac) => switch (widget.discipline) {
        LabDiscipline.physics => ac.primary,
        LabDiscipline.chemistry => ac.org,
        LabDiscipline.biology => ac.grn,
        LabDiscipline.computerScience => ac.pur,
      };

  void _openPreparedExperiment(LabExperimentSpec spec) {
    HapticFeedback.selectionClick();
    Navigator.of(context)
        .push(MaterialPageRoute(
          builder: (_) => ExperimentRunnerPage(
            spec: spec,
            user: widget.user,
            onCompleted: _refreshLocalData,
          ),
        ))
        .then((_) => _refreshLocalData());
  }

  void _openOpenLaboratory({
    SavedOpenLabExperiment? saved,
    String? preloadedEquipmentId,
    String? starterTemplateId,
  }) {
    HapticFeedback.selectionClick();
    Navigator.of(context)
        .push(MaterialPageRoute(
          builder: (_) => OpenLaboratoryPage(
            discipline: widget.discipline,
            user: widget.user,
            initialExperiment: saved,
            preloadedEquipmentId: preloadedEquipmentId,
            starterTemplateId: starterTemplateId,
          ),
        ))
        .then((_) => _refreshLocalData());
  }

  void _showEquipmentDetailSheet(LabEquipmentItem item) {
    final ac = AppColors.of(context);
    final accent = _accent(ac);
    final linkedExperiments = item.experimentIds
        .map(LabCatalog.byId)
        .whereType<LabExperimentSpec>()
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ac.surf,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: ac.bdr,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: ac.surf2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ac.bdr),
                  ),
                  alignment: Alignment.center,
                  child: EquipmentIllustration(
                    illustrationId: item.illustrationId,
                    accentColor: accent,
                    size: 54,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.category,
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.name,
                        style: GoogleFonts.sora(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: ac.txt,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.specification,
                        style: GoogleFonts.inter(fontSize: 12, color: ac.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _detailSection(ac, 'Purpose', item.purpose),
            const SizedBox(height: 14),
            _detailSection(ac, 'How It Is Used', item.howToUse),
            if (linkedExperiments.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'Appears in Prepared Experiments',
                style: GoogleFonts.sora(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: ac.txt,
                ),
              ),
              const SizedBox(height: 8),
              ...linkedExperiments.map((exp) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        Navigator.pop(ctx);
                        _openPreparedExperiment(exp);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: ac.surf2,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ac.bdr),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    exp.title,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: ac.txt,
                                    ),
                                  ),
                                  Text(
                                    exp.syllabusClassification,
                                    style: GoogleFonts.inter(
                                        fontSize: 11.5, color: ac.muted),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded,
                                size: 18, color: ac.muted),
                          ],
                        ),
                      ),
                    ),
                  )),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  _openOpenLaboratory(preloadedEquipmentId: item.id);
                },
                icon: const Icon(Icons.add_box_outlined, size: 18),
                label: Text(
                  'Place in Open Laboratory',
                  style: GoogleFonts.inter(
                      fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailSection(AppColors ac, String title, String body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.sora(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: ac.txt,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          body,
          style: GoogleFonts.inter(fontSize: 13, color: ac.txt2, height: 1.5),
        ),
      ],
    );
  }

  // ===========================================================================
  // SECTION A: EQUIPMENT LIBRARY
  // ===========================================================================
  Widget _buildEquipmentLibrary() {
    final ac = AppColors.of(context);
    final accent = _accent(ac);
    final categories = LabEquipmentCatalog.categoriesFor(widget.discipline);
    final allItems = LabEquipmentCatalog.byDiscipline(widget.discipline);
    final q = _eqQuery.trim().toLowerCase();

    final items = allItems.where((item) {
      if (_eqCategory != null && item.category != _eqCategory) return false;
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.purpose.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: TextField(
            controller: _eqSearchCtrl,
            onChanged: (v) => setState(() => _eqQuery = v),
            style: GoogleFonts.inter(fontSize: 13.5, color: ac.txt),
            decoration: InputDecoration(
              hintText: 'Search ${widget.discipline.label.toLowerCase()} equipment...',
              hintStyle: GoogleFonts.inter(fontSize: 13, color: ac.muted),
              prefixIcon: Icon(Icons.search_rounded, size: 20, color: ac.muted),
              suffixIcon: _eqQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.close_rounded, size: 18, color: ac.muted),
                      onPressed: () {
                        _eqSearchCtrl.clear();
                        setState(() => _eqQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: ac.surf,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: ac.bdr),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: ac.bdr),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _categoryChip(ac, accent, 'All', _eqCategory == null,
                  () => setState(() => _eqCategory = null)),
              ...categories.map((cat) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _categoryChip(ac, accent, cat, _eqCategory == cat,
                        () => setState(() => _eqCategory = cat)),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    'No matching equipment found.',
                    style: GoogleFonts.inter(fontSize: 13, color: ac.muted),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final item = items[i];
                    return Material(
                      color: ac.surf,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _showEquipmentDetailSheet(item),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ac.bdr),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: ac.surf2,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: ac.bdr2),
                                ),
                                alignment: Alignment.center,
                                child: EquipmentIllustration(
                                  illustrationId: item.illustrationId,
                                  accentColor: accent,
                                  size: 42,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: GoogleFonts.sora(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: ac.txt,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.purpose,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: ac.txt2,
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${item.category} • ${item.experimentIds.length} experiment(s)',
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        color: ac.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded,
                                  size: 18, color: ac.muted),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _categoryChip(
    AppColors ac,
    Color accent,
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? accent : ac.surf,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? accent : ac.bdr),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : ac.txt2,
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // SECTION B: PREPARED EXPERIMENTS
  // ===========================================================================
  Widget _buildPreparedExperiments() {
    final ac = AppColors.of(context);
    final accent = _accent(ac);
    final experiments = LabCatalog.byDiscipline(widget.discipline);
    final syllabusItems =
        experiments.where((e) => e.isSyllabusPrescribed).toList();
    final enrichmentItems =
        experiments.where((e) => !e.isSyllabusPrescribed).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        if (widget.discipline == LabDiscipline.physics) ...[
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              HapticFeedback.selectionClick();
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const PhysicsReconstructionChallengesPage(),
              ));
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ac.surf,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ac.bdr),
              ),
              child: Row(
                children: [
                  Icon(Icons.account_tree_outlined, color: accent, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Experimental Reconstruction Drills',
                          style: GoogleFonts.sora(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: ac.txt,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Reconstruct formula, instruments, precautions & linearisation from aim.',
                          style: GoogleFonts.inter(
                              fontSize: 12, color: ac.txt2, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 20, color: ac.muted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],

        Text(
          'GCE Syllabus Practicals (${syllabusItems.length})',
          style: GoogleFonts.sora(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: ac.txt2,
          ),
        ),
        const SizedBox(height: 10),
        ...syllabusItems.map((spec) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildExperimentCard(ac, accent, spec),
            )),

        if (enrichmentItems.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            'Enrichment Activities (${enrichmentItems.length})',
            style: GoogleFonts.sora(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: ac.txt2,
            ),
          ),
          const SizedBox(height: 10),
          ...enrichmentItems.map((spec) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildExperimentCard(ac, accent, spec),
              )),
        ],
      ],
    );
  }

  Widget _buildExperimentCard(
    AppColors ac,
    Color accent,
    LabExperimentSpec spec,
  ) {
    final done = _completedIds.contains(spec.id);
    return Material(
      color: ac.surf,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openPreparedExperiment(spec),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ac.bdr),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          spec.syllabusClassification,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: accent,
                          ),
                        ),
                        if (done) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.check_circle_rounded,
                              size: 14, color: ac.grn),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      spec.title,
                      style: GoogleFonts.sora(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: ac.txt,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      spec.subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        color: ac.txt2,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      spec.equation,
                      style: TextStyle(fontFamily: 'monospace', 
                        fontSize: 11,
                        color: ac.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Icon(Icons.chevron_right_rounded,
                    size: 20, color: ac.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // SECTION C: OPEN LABORATORY
  // ===========================================================================
  Widget _buildOpenLaboratoryTab() {
    final ac = AppColors.of(context);
    final accent = _accent(ac);
    final templates = _starterTemplatesFor(widget.discipline);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ac.bdr),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.discipline.label} Open Laboratory',
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ac.txt,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Assemble your own apparatus on an interactive bench, connect instruments, adjust variables, take measurements with the built-in stopwatch and save your setup locally.',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  color: ac.txt2,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _openOpenLaboratory(),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(
                    'New Blank Workbench',
                    style: GoogleFonts.inter(
                        fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        Text(
          'Starter Apparatus Rigs',
          style: GoogleFonts.sora(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: ac.txt2,
          ),
        ),
        const SizedBox(height: 10),
        ...templates.map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _openOpenLaboratory(starterTemplateId: t.id),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ac.surf,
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
                              t.title,
                              style: GoogleFonts.sora(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: ac.txt,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              t.summary,
                              style: GoogleFonts.inter(
                                  fontSize: 12, color: ac.txt2),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_rounded,
                          size: 18, color: accent),
                    ],
                  ),
                ),
              ),
            )),

        const SizedBox(height: 16),
        Text(
          'Your Saved Experiments (${_savedOpenLabs.length})',
          style: GoogleFonts.sora(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: ac.txt2,
          ),
        ),
        const SizedBox(height: 10),
        if (_savedOpenLabs.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: ac.surf,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ac.bdr),
            ),
            child: Text(
              'Experiments you save from the Open Laboratory will appear here and remain available offline after restarting Academia.',
              style: GoogleFonts.inter(
                  fontSize: 12.5, color: ac.muted, height: 1.45),
            ),
          )
        else
          ..._savedOpenLabs.map((exp) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _openOpenLaboratory(saved: exp),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ac.surf,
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
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: ac.txt,
                                ),
                              ),
                              if (exp.description.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  exp.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                      fontSize: 12, color: ac.txt2),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                '${exp.nodes.length} apparatus • ${exp.observations.length} readings • Updated ${exp.updatedAt.toLocal().toString().split(' ').first}',
                                style: GoogleFonts.inter(
                                    fontSize: 11, color: ac.muted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete saved experiment',
                          icon: Icon(Icons.delete_outline_rounded,
                              size: 18, color: ac.red),
                          onPressed: () async {
                            await LabLocalStorage.instance
                                .deleteOpenLab(exp.id);
                            await _refreshLocalData();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              )),
      ],
    );
  }

  List<_StarterTemplate> _starterTemplatesFor(LabDiscipline d) => switch (d) {
        LabDiscipline.physics => const [
            _StarterTemplate(
              id: 'phys_ohm_rig',
              title: "Ohm's Law Circuit Rig",
              summary: 'DC Power Supply, Resistor, Ammeter & Voltmeter wired for live V = IR.',
            ),
            _StarterTemplate(
              id: 'phys_spring_rig',
              title: "Hooke's Law Spring Rig",
              summary: 'Retort stand, helical spring, slotted masses & metre rule.',
            ),
          ],
        LabDiscipline.chemistry => const [
            _StarterTemplate(
              id: 'chem_titration_rig',
              title: 'Acid-Base Titration Rig',
              summary: 'Burette, Conical Flask, HCl, NaOH, Indicator & Digital pH Meter.',
            ),
            _StarterTemplate(
              id: 'chem_precip_filter_rig',
              title: 'Precipitation & Filtration Rig',
              summary: 'CuSO₄(aq), NaOH(aq), Beaker & Filter Funnel to form and filter Cu(OH)₂.',
            ),
          ],
        LabDiscipline.biology => const [
            _StarterTemplate(
              id: 'bio_microscopy_rig',
              title: 'Compound Microscopy Bench',
              summary: 'Microscope, Onion Epidermis Slide & Iodine Stain ready to focus.',
            ),
            _StarterTemplate(
              id: 'bio_respiration_rig',
              title: 'Respirometer & Water Bath',
              summary: 'Thermostatic water bath & respirometer for O₂ uptake measurements.',
            ),
          ],
        LabDiscipline.computerScience => const [
            _StarterTemplate(
              id: 'cs_half_adder_rig',
              title: 'Binary Half-Adder Circuit',
              summary: 'Two binary switches wired to XOR (Sum) and AND (Carry) gates with LED probes.',
            ),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final accent = _accent(ac);

    return Scaffold(
      backgroundColor: ac.bg,
      appBar: AppBar(
        backgroundColor: ac.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          '${widget.discipline.label} ${context.tr("Laboratory", "Laboratoire")}',
          style: GoogleFonts.sora(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: ac.txt,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: ac.bdr2)),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: accent,
              unselectedLabelColor: ac.txt2,
              indicatorColor: accent,
              indicatorWeight: 2.2,
              labelStyle: GoogleFonts.inter(
                  fontSize: 12.5, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: context.tr('Equipment', 'Équipement')),
                Tab(text: context.tr('Experiments', 'Expériences')),
                Tab(text: context.tr('Open Lab', 'Labo libre')),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildEquipmentLibrary(),
          _buildPreparedExperiments(),
          _buildOpenLaboratoryTab(),
        ],
      ),
    );
  }
}

class _StarterTemplate {
  final String id;
  final String title;
  final String summary;

  const _StarterTemplate({
    required this.id,
    required this.title,
    required this.summary,
  });
}
