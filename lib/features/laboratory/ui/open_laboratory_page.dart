// lib/features/laboratory/ui/open_laboratory_page.dart
// Tinkercad-inspired, flutter_scene-structured Open Laboratory workbench.
// Supports drag-and-drop & tap-to-place equipment, grid snapping, node
// positioning/rotation/duplication/wiring, live coupled scientific evaluation,
// built-in stopwatch & ruler overlay, observation logging, and 100% offline
// local persistence across app restarts.

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/app_user.dart';
import '../../../theme/app_theme.dart';
import '../data/lab_equipment_catalog.dart';
import '../engines/open_lab_engine.dart';
import '../models/lab_equipment_model.dart';
import '../models/lab_models.dart';
import '../models/lab_scene_model.dart';
import '../storage/lab_local_storage.dart';
import 'cs_workstation_view.dart';
import 'lab_illustrations.dart';

class OpenLaboratoryPage extends StatefulWidget {
  final LabDiscipline discipline;
  final AppUser user;
  final SavedOpenLabExperiment? initialExperiment;
  final String? preloadedEquipmentId;
  final String? starterTemplateId;

  const OpenLaboratoryPage({
    super.key,
    required this.discipline,
    required this.user,
    this.initialExperiment,
    this.preloadedEquipmentId,
    this.starterTemplateId,
  });

  @override
  State<OpenLaboratoryPage> createState() => _OpenLaboratoryPageState();
}

class _OpenLaboratoryPageState extends State<OpenLaboratoryPage>
    with SingleTickerProviderStateMixin {
  late String _experimentId;
  late String _name;
  late String _description;
  late DateTime _createdAt;

  List<LabSceneNode> _nodes = [];
  List<LabSceneConnection> _connections = [];
  List<LabObservationEntry> _observations = [];
  final TextEditingController _notesCtrl = TextEditingController();

  LabSceneCamera _camera = const LabSceneCamera();
  String? _selectedNodeId;
  bool _connectMode = false;
  String? _connectSourceId;
  bool _showRuler = false;
  bool _dirty = false;
  int _nodeCounter = 0;

  late final TabController _deckTabs;
  OpenLabSimulationState _sim = const OpenLabSimulationState();

  // Built-in Stopwatch instrument
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _swTimer;
  int _stopwatchMs = 0;

  final GlobalKey _canvasKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _deckTabs = TabController(length: 3, vsync: this);
    final saved = widget.initialExperiment;
    if (saved != null) {
      _experimentId = saved.id;
      _name = saved.name;
      _description = saved.description;
      _createdAt = saved.createdAt;
      _nodes = List<LabSceneNode>.from(saved.nodes);
      _connections = List<LabSceneConnection>.from(saved.connections);
      _observations = List<LabObservationEntry>.from(saved.observations);
      _notesCtrl.text = saved.notes;
      _nodeCounter = _nodes.length + 1;
    } else {
      _experimentId =
          'open_${widget.discipline.id}_${DateTime.now().millisecondsSinceEpoch}';
      _name = 'Untitled ${widget.discipline.label} Setup';
      _description = '';
      _createdAt = DateTime.now();
      if (widget.starterTemplateId != null) {
        _loadStarterTemplate(widget.starterTemplateId!);
      } else if (widget.preloadedEquipmentId != null) {
        final item = LabEquipmentCatalog.byId(widget.preloadedEquipmentId!);
        if (item != null) {
          _addNode(item, x: 160, y: 140, select: true, markDirty: false);
        }
      }
    }
    _recomputeSimulation();
    LabLocalStorage.instance.recordLastActivity(
      title: _name,
      subtitle: '${widget.discipline.label} Open Lab · ${_nodes.length} apparatus',
    );
  }

  @override
  void dispose() {
    _swTimer?.cancel();
    _deckTabs.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Color _accent(AppColors ac) => switch (widget.discipline) {
        LabDiscipline.physics => ac.primary,
        LabDiscipline.chemistry => ac.org,
        LabDiscipline.biology => ac.grn,
        LabDiscipline.computerScience => ac.pur,
      };

  LabSceneNode? get _selectedNode {
    if (_selectedNodeId == null) return null;
    for (final n in _nodes) {
      if (n.id == _selectedNodeId) return n;
    }
    return null;
  }

  void _recomputeSimulation() {
    _sim = OpenLabEngine.evaluate(
      discipline: widget.discipline,
      nodes: _nodes,
      connections: _connections,
    );
  }

  void _loadStarterTemplate(String templateId) {
    void place(String eqId, double x, double y, {Map<String, double>? props}) {
      final item = LabEquipmentCatalog.byId(eqId);
      if (item == null) return;
      _addNode(item, x: x, y: y, overrideProps: props, select: false, markDirty: false);
    }

    void link(int fromIdx, int toIdx, {String kind = 'wire'}) {
      if (fromIdx < _nodes.length && toIdx < _nodes.length) {
        _connections.add(LabSceneConnection(
          id: 'conn_${fromIdx}_$toIdx',
          fromNodeId: _nodes[fromIdx].id,
          toNodeId: _nodes[toIdx].id,
          kind: kind,
        ));
      }
    }

    switch (templateId) {
      case 'phys_ohm_rig':
        _name = "Ohm's Law Circuit Rig";
        _description = 'DC Power Supply, Resistor, Ammeter, and Voltmeter';
        place('eq_power_supply', 70, 80, props: {'voltage': 6.0});
        place('eq_ammeter', 220, 80);
        place('eq_resistor', 220, 200, props: {'resistance': 10.0});
        place('eq_voltmeter', 70, 200);
        link(0, 1);
        link(1, 2);
        link(2, 3);
        link(3, 0);
        break;
      case 'phys_spring_rig':
        _name = "Hooke's Law Spring Rig";
        _description = 'Retort stand, helical spring, slotted masses & metre rule';
        place('eq_retort_stand', 80, 120);
        place('eq_helical_spring', 180, 90, props: {'springK': 25.0});
        place('eq_slotted_masses', 180, 200, props: {'massG': 200.0});
        place('eq_metre_rule', 280, 140, props: {'lengthM': 0.80});
        link(0, 1, kind: 'clamp');
        link(1, 2, kind: 'clamp');
        break;
      case 'chem_titration_rig':
        _name = 'Acid-Base Titration Setup';
        _description = 'Burette delivering NaOH into HCl with indicator & pH meter';
        place('eq_burette', 140, 60, props: {'volumeMl': 20.0, 'molarity': 0.10});
        place('eq_conical_flask', 140, 180);
        place('eq_reagent_hcl', 40, 180, props: {'molarity': 0.10, 'volumeMl': 25.0});
        place('eq_indicator', 250, 100);
        place('eq_ph_meter', 250, 200);
        link(0, 1, kind: 'tube');
        link(4, 1, kind: 'probe');
        break;
      case 'chem_precip_filter_rig':
        _name = 'Cu(OH)₂ Precipitation & Filtration';
        _description = 'Mixing CuSO₄(aq) with NaOH(aq) and filtering the precipitate';
        place('eq_reagent_cuso4', 60, 80);
        place('eq_reagent_naoh', 60, 190);
        place('eq_beaker', 180, 130);
        place('eq_filter_funnel', 290, 130);
        link(0, 2);
        link(1, 2);
        link(2, 3);
        break;
      case 'bio_microscopy_rig':
        _name = 'Compound Microscopy Bench';
        _description = 'Observing iodine-stained onion epidermis cells';
        place('eq_microscope', 160, 120, props: {'objectiveIdx': 1, 'focus': 52});
        place('eq_specimen_onion', 60, 170);
        place('eq_iodine_stain', 270, 170);
        link(1, 0);
        link(2, 1);
        break;
      case 'bio_respiration_rig':
        _name = 'Respirometer Temperature Study';
        _description = 'Measuring aerobic O₂ uptake rate in a thermostatic water bath';
        place('eq_water_bath', 100, 140, props: {'tempC': 25.0});
        place('eq_respirometer', 230, 140, props: {'tempC': 25.0});
        link(0, 1, kind: 'tube');
        break;
      case 'cs_half_adder_rig':
        _name = 'Binary Half-Adder Circuit';
        _description = 'Sum = A XOR B, Carry = A AND B';
        place('eq_input_switch', 40, 70, props: {'state': 1});
        place('eq_input_switch', 40, 190, props: {'state': 1});
        place('eq_gate_xor', 165, 70);
        place('eq_gate_and', 165, 190);
        place('eq_led_probe', 290, 70);
        place('eq_led_probe', 290, 190);
        link(0, 2);
        link(1, 2);
        link(0, 3);
        link(1, 3);
        link(2, 4);
        link(3, 5);
        break;
    }
    if (_nodes.isNotEmpty) {
      _selectedNodeId = _nodes.first.id;
    }
  }

  void _addNode(
    LabEquipmentItem item, {
    double? x,
    double? y,
    Map<String, double>? overrideProps,
    bool select = true,
    bool markDirty = true,
  }) {
    _nodeCounter++;
    final countOfType =
        _nodes.where((n) => n.equipmentId == item.id).length + 1;
    final defaultX = 60.0 + ((_nodes.length % 3) * 100.0);
    final defaultY = 60.0 + ((_nodes.length ~/ 3) * 100.0);
    final px = _camera.snap((x ?? defaultX).clamp(24.0, 340.0));
    final py = _camera.snap((y ?? defaultY).clamp(24.0, 300.0));

    final node = LabSceneNode(
      id: 'node_${DateTime.now().microsecondsSinceEpoch}_$_nodeCounter',
      equipmentId: item.id,
      label: countOfType > 1 ? '${item.name} #$countOfType' : item.name,
      transform: LabTransform2D(x: px, y: py),
      properties: {...item.initialProperties(), ...?overrideProps},
      zOrder: _nodes.length,
    );

    _nodes = [..._nodes, node];
    if (select) _selectedNodeId = node.id;
    if (markDirty) _dirty = true;
    _recomputeSimulation();
    LabLocalStorage.instance.recordLastActivity(
      title: _name,
      subtitle: '${widget.discipline.label} Open Lab · ${_nodes.length} apparatus',
    );
  }

  void _updateNode(LabSceneNode updated) {
    setState(() {
      _nodes = _nodes.map((n) => n.id == updated.id ? updated : n).toList();
      _dirty = true;
      _recomputeSimulation();
    });
  }

  void _deleteNode(String id) {
    HapticFeedback.lightImpact();
    setState(() {
      _nodes = _nodes.where((n) => n.id != id).toList();
      _connections = _connections
          .where((c) => c.fromNodeId != id && c.toNodeId != id)
          .toList();
      if (_selectedNodeId == id) _selectedNodeId = null;
      if (_connectSourceId == id) _connectSourceId = null;
      _dirty = true;
      _recomputeSimulation();
    });
  }

  void _duplicateSelected() {
    final sel = _selectedNode;
    if (sel == null) return;
    final item = LabEquipmentCatalog.byId(sel.equipmentId);
    if (item == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _addNode(
        item,
        x: sel.transform.x + 28,
        y: sel.transform.y + 28,
        overrideProps: Map<String, double>.from(sel.properties),
      );
    });
  }

  void _rotateSelected() {
    final sel = _selectedNode;
    if (sel == null) return;
    HapticFeedback.selectionClick();
    _updateNode(sel.copyWith(
      transform: sel.transform
          .copyWith(rotationDeg: (sel.transform.rotationDeg + 45) % 360),
    ));
  }

  void _handleNodeTap(LabSceneNode node) {
    HapticFeedback.selectionClick();
    if (_connectMode) {
      if (_connectSourceId == null) {
        setState(() {
          _connectSourceId = node.id;
          _selectedNodeId = node.id;
        });
      } else if (_connectSourceId == node.id) {
        setState(() => _connectSourceId = null);
      } else {
        final already = _connections.any((c) =>
            (c.fromNodeId == _connectSourceId && c.toNodeId == node.id) ||
            (c.fromNodeId == node.id && c.toNodeId == _connectSourceId));
        setState(() {
          if (already) {
            _connections = _connections
                .where((c) => !((c.fromNodeId == _connectSourceId &&
                        c.toNodeId == node.id) ||
                    (c.fromNodeId == node.id &&
                        c.toNodeId == _connectSourceId)))
                .toList();
          } else {
            _connections = [
              ..._connections,
              LabSceneConnection(
                id: 'c_${DateTime.now().microsecondsSinceEpoch}',
                fromNodeId: _connectSourceId!,
                toNodeId: node.id,
              ),
            ];
          }
          _connectSourceId = null;
          _selectedNodeId = node.id;
          _dirty = true;
          _recomputeSimulation();
        });
      }
      return;
    }

    setState(() {
      _selectedNodeId = node.id;
      if (_deckTabs.index == 0) {
        _deckTabs.animateTo(1);
      }
    });
  }

  void _toggleStopwatch() {
    HapticFeedback.lightImpact();
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _swTimer?.cancel();
      setState(() => _stopwatchMs = _stopwatch.elapsedMilliseconds);
    } else {
      _stopwatch.start();
      _swTimer?.cancel();
      _swTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
        if (mounted) {
          setState(() => _stopwatchMs = _stopwatch.elapsedMilliseconds);
        }
      });
    }
  }

  void _resetStopwatch() {
    _stopwatch.stop();
    _stopwatch.reset();
    _swTimer?.cancel();
    setState(() => _stopwatchMs = 0);
  }

  void _logObservation({
    required String label,
    required String value,
    String unit = '',
    String note = '',
  }) {
    HapticFeedback.lightImpact();
    setState(() {
      _observations = [
        LabObservationEntry(
          id: 'obs_${DateTime.now().microsecondsSinceEpoch}',
          label: label,
          value: value,
          unit: unit,
          note: note,
          recordedAt: DateTime.now(),
        ),
        ..._observations,
      ];
      _dirty = true;
    });
  }

  Future<void> _showAddObservationDialog() async {
    final ac = AppColors.of(context);
    final labelCtrl = TextEditingController();
    final valueCtrl = TextEditingController();
    final unitCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ac.surf,
        title: Text(
          'Record Observation',
          style: GoogleFonts.sora(
              fontSize: 16, fontWeight: FontWeight.w700, color: ac.txt),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField(ac, labelCtrl, 'Quantity / Observation (e.g. Extension e)'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _dialogField(ac, valueCtrl, 'Measured value'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _dialogField(ac, unitCtrl, 'Unit'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _dialogField(ac, noteCtrl, 'Note (optional)'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Record'),
          ),
        ],
      ),
    );

    if (ok == true && labelCtrl.text.trim().isNotEmpty) {
      _logObservation(
        label: labelCtrl.text.trim(),
        value: valueCtrl.text.trim().isEmpty ? 'Observed' : valueCtrl.text.trim(),
        unit: unitCtrl.text.trim(),
        note: noteCtrl.text.trim(),
      );
    }
  }

  Future<void> _showSaveDialog() async {
    final ac = AppColors.of(context);
    final nameCtrl = TextEditingController(text: _name);
    final descCtrl = TextEditingController(text: _description);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ac.surf,
        title: Text(
          'Save Experiment Locally',
          style: GoogleFonts.sora(
              fontSize: 16, fontWeight: FontWeight.w700, color: ac.txt),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dialogField(ac, nameCtrl, 'Experiment name'),
            const SizedBox(height: 12),
            _dialogField(ac, descCtrl, 'Short description (optional)', maxLines: 2),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save Offline'),
          ),
        ],
      ),
    );

    if (ok != true) return;
    final cleanName = nameCtrl.text.trim().isEmpty
        ? 'Untitled ${widget.discipline.label} Setup'
        : nameCtrl.text.trim();
    final record = SavedOpenLabExperiment(
      id: _experimentId,
      discipline: widget.discipline,
      name: cleanName,
      description: descCtrl.text.trim(),
      nodes: _nodes,
      connections: _connections,
      observations: _observations,
      notes: _notesCtrl.text.trim(),
      createdAt: _createdAt,
      updatedAt: DateTime.now(),
    );
    await LabLocalStorage.instance.saveOpenLab(record);
    await LabLocalStorage.instance.recordLastActivity(
      title: cleanName,
      subtitle: '${widget.discipline.label} Open Lab · ${_nodes.length} apparatus',
    );
    if (!mounted) return;
    setState(() {
      _name = cleanName;
      _description = descCtrl.text.trim();
      _dirty = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 1600),
        content: Text('Saved "$cleanName" to offline storage.'),
      ),
    );
  }

  Future<void> _confirmReset() async {
    final ac = AppColors.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ac.surf,
        title: Text(
          'Clear Workbench?',
          style: GoogleFonts.sora(
              fontSize: 16, fontWeight: FontWeight.w700, color: ac.txt),
        ),
        content: Text(
          'This removes all placed equipment and links from the current bench.',
          style: GoogleFonts.inter(fontSize: 13, color: ac.txt2),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear')),
        ],
      ),
    );
    if (ok == true) {
      setState(() {
        _nodes = [];
        _connections = [];
        _selectedNodeId = null;
        _connectSourceId = null;
        _dirty = true;
        _recomputeSimulation();
      });
    }
  }

  Widget _dialogField(
    AppColors ac,
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: GoogleFonts.inter(fontSize: 13.5, color: ac.txt),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(fontSize: 12.5, color: ac.muted),
        filled: true,
        fillColor: ac.surf2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: ac.bdr),
        ),
      ),
    );
  }

  void _openCsWorkstationModal() {
    final ac = AppColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ac.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        maxChildSize: 0.95,
        builder: (_, __) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Computer Science Practical Workstation',
                      style: GoogleFonts.sora(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: ac.txt),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: ac.txt2),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            const Expanded(child: CsWorkstationView()),
          ],
        ),
      ),
    );
  }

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
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.sora(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ac.txt,
              ),
            ),
            Text(
              '${widget.discipline.label} Open Laboratory${_dirty ? " • Unsaved" : ""}',
              style: GoogleFonts.inter(fontSize: 11, color: ac.muted),
            ),
          ],
        ),
        actions: [
          if (widget.discipline == LabDiscipline.computerScience)
            IconButton(
              tooltip: 'Code, Spreadsheet & SQL Workstation',
              icon: Icon(Icons.terminal_rounded, color: accent, size: 21),
              onPressed: _openCsWorkstationModal,
            ),
          IconButton(
            tooltip: 'Clear workbench',
            icon: Icon(Icons.refresh_rounded, color: ac.txt2, size: 21),
            onPressed: _confirmReset,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton(
              onPressed: _showSaveDialog,
              style: TextButton.styleFrom(
                foregroundColor: accent,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: Text(
                'Save',
                style: GoogleFonts.inter(
                    fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Compact Workbench Toolbar
          _buildToolbar(ac, accent),

          // Live Computed Readout Strip (clean, compact, non-cluttered)
          if (_sim.readouts.isNotEmpty) _buildLiveReadoutBar(ac, accent),

          // Main Interactive Tinkercad-style Drafting Canvas
          Expanded(
            flex: 5,
            child: _buildInteractiveCanvas(ac, accent),
          ),

          // Bottom 3-Tab Workbench Deck (Equipment | Inspector | Instruments & Log)
          Container(
            decoration: BoxDecoration(
              color: ac.surf,
              border: Border(top: BorderSide(color: ac.bdr)),
            ),
            child: TabBar(
              controller: _deckTabs,
              labelColor: accent,
              unselectedLabelColor: ac.txt2,
              indicatorColor: accent,
              indicatorWeight: 2,
              labelStyle: GoogleFonts.inter(
                  fontSize: 12, fontWeight: FontWeight.w600),
              tabs: [
                const Tab(text: 'Equipment'),
                const Tab(text: 'Inspector'),
                Tab(text: 'Instruments (${_observations.length})'),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Container(
              color: ac.surf,
              child: TabBarView(
                controller: _deckTabs,
                children: [
                  _buildEquipmentPalette(ac, accent),
                  _buildInspectorPanel(ac, accent),
                  _buildInstrumentsAndLog(ac, accent),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(AppColors ac, Color accent) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: ac.surf,
        border: Border(
          top: BorderSide(color: ac.bdr2),
          bottom: BorderSide(color: ac.bdr2),
        ),
      ),
      child: Row(
        children: [
          _toolToggle(
            ac: ac,
            accent: accent,
            icon: Icons.cable_rounded,
            label: _connectMode
                ? (_connectSourceId == null ? 'Select 1st' : 'Select 2nd')
                : 'Connect',
            active: _connectMode,
            onTap: () => setState(() {
              _connectMode = !_connectMode;
              _connectSourceId = null;
            }),
          ),
          const SizedBox(width: 8),
          _toolToggle(
            ac: ac,
            accent: accent,
            icon: Icons.grid_4x4_rounded,
            label: 'Snap',
            active: _camera.gridSnap,
            onTap: () => setState(
              () => _camera = _camera.copyWith(gridSnap: !_camera.gridSnap),
            ),
          ),
          const SizedBox(width: 8),
          _toolToggle(
            ac: ac,
            accent: accent,
            icon: Icons.straighten_rounded,
            label: 'Ruler',
            active: _showRuler,
            onTap: () => setState(() => _showRuler = !_showRuler),
          ),
          const Spacer(),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Zoom out',
            icon: Icon(Icons.remove_rounded, size: 18, color: ac.txt2),
            onPressed: () => setState(
              () => _camera = _camera.copyWith(zoom: _camera.zoom - 0.15),
            ),
          ),
          Text(
            '${(_camera.zoom * 100).round()}%',
            style: TextStyle(fontFamily: 'monospace', fontSize: 11, color: ac.muted),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Zoom in',
            icon: Icon(Icons.add_rounded, size: 18, color: ac.txt2),
            onPressed: () => setState(
              () => _camera = _camera.copyWith(zoom: _camera.zoom + 0.15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolToggle({
    required AppColors ac,
    required Color accent,
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: active ? accent.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: active ? accent : ac.bdr),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: active ? accent : ac.txt2),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: active ? accent : ac.txt2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveReadoutBar(AppColors ac, Color accent) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: ac.surf2,
        border: Border(bottom: BorderSide(color: ac.bdr2)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _sim.readouts
              .map((r) => Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          r.label,
                          style: GoogleFonts.inter(
                              fontSize: 10.5, color: ac.muted),
                        ),
                        Text(
                          r.unit.isEmpty ? r.value : '${r.value} ${r.unit}',
                          style: TextStyle(fontFamily: 'monospace', 
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildInteractiveCanvas(AppColors ac, Color accent) {
    return DragTarget<LabEquipmentItem>(
      onAcceptWithDetails: (details) {
        final box =
            _canvasKey.currentContext?.findRenderObject() as RenderBox?;
        Offset local = const Offset(140, 120);
        if (box != null) {
          local = box.globalToLocal(details.offset);
        }
        setState(() {
          _addNode(
            details.data,
            x: (local.dx / _camera.zoom) - 36,
            y: (local.dy / _camera.zoom) - 36,
          );
        });
      },
      builder: (ctx, candidate, _) {
        return GestureDetector(
          onTap: () => setState(() {
            _selectedNodeId = null;
            _connectSourceId = null;
          }),
          child: Container(
            key: _canvasKey,
            width: double.infinity,
            height: double.infinity,
            color: ac.bg,
            child: ClipRect(
              child: Stack(
                children: [
                  // 1. Technical grid & connections layer
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _WorkbenchGridAndLinksPainter(
                        nodes: _nodes,
                        connections: _connections,
                        camera: _camera,
                        gridColor: ac.bdr.withValues(alpha: 0.48),
                        linkColor: accent,
                        digitalStates: _sim.nodeDigitalStates,
                        showRuler: _showRuler,
                        rulerTextColor: ac.muted,
                      ),
                    ),
                  ),

                  // 2. Empty hint when bench has no nodes
                  if (_nodes.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Drag or tap equipment below to place apparatus on the bench.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                              fontSize: 13, color: ac.muted),
                        ),
                      ),
                    ),

                  // 3. Draggable, selectable apparatus nodes
                  ..._nodes.map((node) => _buildSceneNodeWidget(ac, accent, node)),

                  // 4. Subtle equation footer when active
                  if (_sim.equation != null)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 8,
                      child: IgnorePointer(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: ac.surf.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: ac.bdr),
                          ),
                          child: Text(
                            _sim.equation!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: 'monospace', 
                                fontSize: 11, color: ac.txt2),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSceneNodeWidget(
    AppColors ac,
    Color accent,
    LabSceneNode node,
  ) {
    final item = LabEquipmentCatalog.byId(node.equipmentId);
    final selected = _selectedNodeId == node.id;
    final isConnectSrc = _connectSourceId == node.id;
    final z = _camera.zoom;
    const baseSize = 78.0;
    final renderedSize = baseSize * z;
    final digitalHigh = _sim.nodeDigitalStates[node.id];
    final computedVal = _sim.nodeComputedValues[node.id];

    return Positioned(
      left: node.transform.x * z,
      top: node.transform.y * z,
      child: GestureDetector(
        onTap: () => _handleNodeTap(node),
        onPanUpdate: (details) {
          final nx = (node.transform.x + details.delta.dx / z).clamp(8.0, 520.0);
          final ny = (node.transform.y + details.delta.dy / z).clamp(8.0, 400.0);
          setState(() {
            _selectedNodeId = node.id;
            _nodes = _nodes
                .map((n) => n.id == node.id
                    ? n.copyWith(
                        transform: n.transform.copyWith(x: nx, y: ny),
                      )
                    : n)
                .toList();
            _dirty = true;
          });
        },
        onPanEnd: (_) {
          if (!_camera.gridSnap) return;
          final current = _nodes.firstWhere((n) => n.id == node.id, orElse: () => node);
          _updateNode(current.copyWith(
            transform: current.transform.copyWith(
              x: _camera.snap(current.transform.x),
              y: _camera.snap(current.transform.y),
            ),
          ));
        },
        child: SizedBox(
          width: renderedSize,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.rotate(
                angle: node.transform.rotationDeg * math.pi / 180.0,
                child: Container(
                  width: renderedSize * 0.86,
                  height: renderedSize * 0.86,
                  decoration: BoxDecoration(
                    color: ac.surf,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isConnectSrc
                          ? ac.grn
                          : selected
                              ? accent
                              : ac.bdr,
                      width: (selected || isConnectSrc) ? 2.0 : 1.0,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: EquipmentIllustration(
                    illustrationId: item?.illustrationId ?? 'code_unit',
                    accentColor: accent,
                    size: renderedSize * 0.62,
                    digitalHigh: digitalHigh,
                    liquidTint: _sim.liquidColorArgb != null &&
                            (node.equipmentId == 'eq_conical_flask' ||
                                node.equipmentId == 'eq_beaker')
                        ? Color(_sim.liquidColorArgb!)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                computedVal != null
                    ? '${computedVal.toStringAsFixed(2)} ${node.equipmentId == "eq_ammeter" ? "A" : node.equipmentId == "eq_voltmeter" ? "V" : "cm"}'
                    : node.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? accent : ac.txt2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // DECK TAB 1: EQUIPMENT PALETTE (Tap or Drag onto Canvas)
  // ===========================================================================
  Widget _buildEquipmentPalette(AppColors ac, Color accent) {
    final items = LabEquipmentCatalog.byDiscipline(widget.discipline);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Text(
            'Tap or drag apparatus onto the workspace (${items.length} available)',
            style: GoogleFonts.inter(fontSize: 11.5, color: ac.muted),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 14),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.05,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              final tile = Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ac.surf2,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: ac.bdr),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    EquipmentIllustration(
                      illustrationId: item.illustrationId,
                      accentColor: accent,
                      size: 36,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: ac.txt,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              );

              return LongPressDraggable<LabEquipmentItem>(
                data: item,
                feedback: Material(
                  color: Colors.transparent,
                  child: SizedBox(width: 90, height: 84, child: tile),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _addNode(item));
                  },
                  child: tile,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // DECK TAB 2: SELECTED APPARATUS INSPECTOR
  // ===========================================================================
  Widget _buildInspectorPanel(AppColors ac, Color accent) {
    final sel = _selectedNode;
    if (sel == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _sim.statusSummary ?? 'Select any apparatus on the bench to inspect or adjust variables.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 12.5, color: ac.txt2, height: 1.45),
              ),
              if (_sim.readouts.isNotEmpty) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    for (final r in _sim.readouts) {
                      _logObservation(
                        label: r.label,
                        value: r.value,
                        unit: r.unit,
                        note: r.detail ?? '',
                      );
                    }
                    _deckTabs.animateTo(2);
                  },
                  icon: const Icon(Icons.playlist_add_rounded, size: 18),
                  label: const Text('Log Current Bench Readouts'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final spec = LabEquipmentCatalog.byId(sel.equipmentId);
    final nodeConns = _connections
        .where((c) => c.fromNodeId == sel.id || c.toNodeId == sel.id)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sel.label,
                    style: GoogleFonts.sora(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: ac.txt),
                  ),
                  Text(
                    'Pos (${sel.transform.x.round()}, ${sel.transform.y.round()}) • Rot ${sel.transform.rotationDeg.round()}° • $nodeConns link(s)',
                    style: GoogleFonts.inter(fontSize: 11, color: ac.muted),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Rotate 45°',
              icon: Icon(Icons.rotate_right_rounded, size: 20, color: ac.txt2),
              onPressed: _rotateSelected,
            ),
            IconButton(
              tooltip: 'Duplicate',
              icon: Icon(Icons.copy_rounded, size: 19, color: ac.txt2),
              onPressed: _duplicateSelected,
            ),
            IconButton(
              tooltip: 'Delete',
              icon: Icon(Icons.delete_outline_rounded, size: 20, color: ac.red),
              onPressed: () => _deleteNode(sel.id),
            ),
          ],
        ),
        if (spec != null && spec.params.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...spec.params.map((p) {
            final current = sel.properties[p.key] ?? p.defaultValue;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        p.label,
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: ac.txt2),
                      ),
                      Text(
                        p.formatValue(current),
                        style: TextStyle(fontFamily: 'monospace', 
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accent),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 7),
                    ),
                    child: Slider(
                      value: current.clamp(p.min, p.max),
                      min: p.min,
                      max: p.max,
                      divisions: p.discreteOptions != null
                          ? p.discreteOptions!.length - 1
                          : 40,
                      activeColor: accent,
                      onChanged: (v) {
                        final updatedProps = Map<String, double>.from(sel.properties)
                          ..[p.key] = p.discreteOptions != null
                              ? v.roundToDouble()
                              : v;
                        _updateNode(sel.copyWith(properties: updatedProps));
                      },
                    ),
                  ),
                ],
              ),
            );
          }),
        ] else if (spec != null) ...[
          const SizedBox(height: 8),
          Text(
            spec.purpose,
            style: GoogleFonts.inter(fontSize: 12, color: ac.txt2, height: 1.4),
          ),
        ],
      ],
    );
  }

  // ===========================================================================
  // DECK TAB 3: BUILT-IN INSTRUMENTS (STOPWATCH) & OBSERVATION LOG
  // ===========================================================================
  Widget _buildInstrumentsAndLog(AppColors ac, Color accent) {
    final sec = (_stopwatchMs / 1000.0).toStringAsFixed(2);
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
      children: [
        // Built-in digital stopwatch strip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: ac.surf2,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ac.bdr),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bench Stopwatch',
                      style: GoogleFonts.inter(fontSize: 11, color: ac.muted)),
                  Text(
                    '$sec s',
                    style: TextStyle(fontFamily: 'monospace', 
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: ac.txt,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: _toggleStopwatch,
                child: Text(_stopwatch.isRunning ? 'Pause' : 'Start'),
              ),
              const SizedBox(width: 6),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: _stopwatchMs > 0
                    ? () => _logObservation(
                          label: 'Elapsed Time',
                          value: sec,
                          unit: 's',
                          note: 'Stopwatch lap',
                        )
                    : null,
                child: const Text('Log'),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Reset stopwatch',
                icon: Icon(Icons.restart_alt_rounded, size: 19, color: ac.txt2),
                onPressed: _resetStopwatch,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _showAddObservationDialog,
                icon: const Icon(Icons.edit_note_rounded, size: 17),
                label: const Text('Add Observation'),
              ),
            ),
            if (_sim.readouts.isNotEmpty) ...[
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    for (final r in _sim.readouts) {
                      _logObservation(
                        label: r.label,
                        value: r.value,
                        unit: r.unit,
                        note: r.detail ?? '',
                      );
                    }
                  },
                  icon: const Icon(Icons.sensors_rounded, size: 17),
                  label: const Text('Capture Bench'),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        if (_observations.isEmpty)
          Text(
            'No observations logged yet. Record stopwatch readings, live bench values, or manual notes.',
            style: GoogleFonts.inter(fontSize: 12, color: ac.muted),
          )
        else
          ..._observations.map((obs) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: ac.surf2,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: ac.bdr2),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${obs.label}: ${obs.value}${obs.unit.isEmpty ? "" : " ${obs.unit}"}',
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: ac.txt,
                              ),
                            ),
                            if (obs.note.isNotEmpty)
                              Text(
                                obs.note,
                                style: GoogleFonts.inter(
                                    fontSize: 11, color: ac.muted),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.close_rounded,
                            size: 16, color: ac.muted),
                        onPressed: () => setState(() {
                          _observations = _observations
                              .where((o) => o.id != obs.id)
                              .toList();
                          _dirty = true;
                        }),
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }
}

class _WorkbenchGridAndLinksPainter extends CustomPainter {
  final List<LabSceneNode> nodes;
  final List<LabSceneConnection> connections;
  final LabSceneCamera camera;
  final Color gridColor;
  final Color linkColor;
  final Map<String, bool> digitalStates;
  final bool showRuler;
  final Color rulerTextColor;

  const _WorkbenchGridAndLinksPainter({
    required this.nodes,
    required this.connections,
    required this.camera,
    required this.gridColor,
    required this.linkColor,
    required this.digitalStates,
    required this.showRuler,
    required this.rulerTextColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final step = (camera.gridSize * camera.zoom).clamp(12.0, 60.0);
    final minorPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.6;
    final majorPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.9)
      ..strokeWidth = 1.0;

    int ix = 0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        ix % 5 == 0 ? majorPaint : minorPaint,
      );
      ix++;
    }
    int iy = 0;
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        iy % 5 == 0 ? majorPaint : minorPaint,
      );
      iy++;
    }

    // Optional calibrated cm/mm measurement ruler overlay
    if (showRuler) {
      final rulerStroke = Paint()
        ..color = rulerTextColor
        ..strokeWidth = 1.0;
      for (int i = 0; i * step < size.width; i++) {
        final x = i * step;
        final isMajor = i % 5 == 0;
        canvas.drawLine(Offset(x, 0), Offset(x, isMajor ? 12 : 6), rulerStroke);
        if (isMajor && i > 0) {
          final tp = TextPainter(
            text: TextSpan(
              text: '${i}cm',
              style: TextStyle(color: rulerTextColor, fontSize: 9),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, Offset(x + 2, 2));
        }
      }
      for (int i = 1; i * step < size.height; i++) {
        final y = i * step;
        final isMajor = i % 5 == 0;
        canvas.drawLine(Offset(0, y), Offset(isMajor ? 12 : 6, y), rulerStroke);
      }
    }

    // Draw logical connections / wires between connected apparatus nodes
    final byId = {for (final n in nodes) n.id: n};
    final half = 34.0 * camera.zoom;
    for (final c in connections) {
      final a = byId[c.fromNodeId];
      final b = byId[c.toNodeId];
      if (a == null || b == null) continue;
      final p1 = Offset(a.transform.x * camera.zoom + half,
          a.transform.y * camera.zoom + half);
      final p2 = Offset(b.transform.x * camera.zoom + half,
          b.transform.y * camera.zoom + half);
      final activeSignal = digitalStates[a.id] == true;
      final wirePaint = Paint()
        ..color = activeSignal
            ? linkColor
            : linkColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = activeSignal ? 2.4 : 1.7;

      final midX = (p1.dx + p2.dx) / 2;
      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..cubicTo(midX, p1.dy, midX, p2.dy, p2.dx, p2.dy);
      canvas.drawPath(path, wirePaint);
      canvas.drawCircle(p1, 3.2, Paint()..color = wirePaint.color);
      canvas.drawCircle(p2, 3.2, Paint()..color = wirePaint.color);
    }
  }

  @override
  bool shouldRepaint(covariant _WorkbenchGridAndLinksPainter oldDelegate) =>
      true;
}
