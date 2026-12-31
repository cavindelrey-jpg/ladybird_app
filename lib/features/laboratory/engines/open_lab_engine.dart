// lib/features/laboratory/engines/open_lab_engine.dart
// Real-time coupled scientific solver for Academia's Tinkercad-inspired Open
// Laboratory. Evaluates whatever apparatus nodes and connections the student
// has arranged on the bench and computes live physical, chemical, biological,
// or digital-logic outputs without fake/hardcoded results.

import 'dart:math' as math;
import '../models/lab_models.dart';
import '../models/lab_scene_model.dart';

class OpenLabReadout {
  final String label;
  final String value;
  final String unit;
  final String? detail;

  const OpenLabReadout({
    required this.label,
    required this.value,
    this.unit = '',
    this.detail,
  });
}

class OpenLabSimulationState {
  final List<OpenLabReadout> readouts;
  final String? equation;
  final String? statusSummary;
  final Map<String, double> nodeComputedValues;
  final Map<String, bool> nodeDigitalStates;
  final int? liquidColorArgb;

  const OpenLabSimulationState({
    this.readouts = const [],
    this.equation,
    this.statusSummary,
    this.nodeComputedValues = const {},
    this.nodeDigitalStates = const {},
    this.liquidColorArgb,
  });
}

class OpenLabEngine {
  OpenLabEngine._();

  static OpenLabSimulationState evaluate({
    required LabDiscipline discipline,
    required List<LabSceneNode> nodes,
    required List<LabSceneConnection> connections,
  }) {
    if (nodes.isEmpty) {
      return const OpenLabSimulationState(
        statusSummary:
            'Add equipment from the palette below to build an experimental setup.',
      );
    }
    return switch (discipline) {
      LabDiscipline.physics => _evaluatePhysics(nodes, connections),
      LabDiscipline.chemistry => _evaluateChemistry(nodes, connections),
      LabDiscipline.biology => _evaluateBiology(nodes, connections),
      LabDiscipline.computerScience => _evaluateCs(nodes, connections),
    };
  }

  // ===========================================================================
  // PHYSICS OPEN LAB SOLVER
  // ===========================================================================
  static OpenLabSimulationState _evaluatePhysics(
    List<LabSceneNode> nodes,
    List<LabSceneConnection> connections,
  ) {
    final readouts = <OpenLabReadout>[];
    final computed = <String, double>{};
    final equations = <String>[];

    final supplies =
        nodes.where((n) => n.equipmentId == 'eq_power_supply').toList();
    final resistors =
        nodes.where((n) => n.equipmentId == 'eq_resistor').toList();
    final ammeters = nodes.where((n) => n.equipmentId == 'eq_ammeter').toList();
    final voltmeters =
        nodes.where((n) => n.equipmentId == 'eq_voltmeter').toList();

    // 1. DC Electrical Circuit Analysis (Ohm's Law)
    if (supplies.isNotEmpty && resistors.isNotEmpty) {
      final totalV = supplies.fold<double>(
          0, (sum, n) => sum + (n.properties['voltage'] ?? 6.0));
      final totalR = resistors.fold<double>(
          0, (sum, n) => sum + math.max(0.5, n.properties['resistance'] ?? 10.0));
      final currentA = totalV / totalR;
      final powerW = totalV * currentA;

      readouts.add(OpenLabReadout(
        label: 'Circuit Current (I)',
        value: currentA.toStringAsFixed(3),
        unit: 'A',
        detail: 'V = ${totalV.toStringAsFixed(1)} V, R_eq = ${totalR.toStringAsFixed(1)} Ω',
      ));
      readouts.add(OpenLabReadout(
        label: 'Power Dissipated (P)',
        value: powerW.toStringAsFixed(2),
        unit: 'W',
      ));
      for (final a in ammeters) {
        computed[a.id] = currentA;
      }
      for (final v in voltmeters) {
        computed[v.id] = totalV;
      }
      equations.add(
          'I = V / R = ${totalV.toStringAsFixed(1)} / ${totalR.toStringAsFixed(1)} = ${currentA.toStringAsFixed(3)} A');
    }

    // 2. Hooke's Law Spring-Mass System
    final springs =
        nodes.where((n) => n.equipmentId == 'eq_helical_spring').toList();
    final masses =
        nodes.where((n) => n.equipmentId == 'eq_slotted_masses').toList();
    if (springs.isNotEmpty && masses.isNotEmpty) {
      final k = math.max(1.0, springs.first.properties['springK'] ?? 25.0);
      final totalMassG = masses.fold<double>(
          0, (sum, n) => sum + (n.properties['massG'] ?? 200.0));
      final massKg = totalMassG / 1000.0;
      final forceN = massKg * 9.81;
      final extM = forceN / k;
      final extCm = extM * 100.0;
      final periodS = 2 * math.pi * math.sqrt(massKg / k);
      final energyJ = 0.5 * k * extM * extM;

      computed[springs.first.id] = extCm;
      readouts.add(OpenLabReadout(
        label: 'Applied Force (F)',
        value: forceN.toStringAsFixed(2),
        unit: 'N',
      ));
      readouts.add(OpenLabReadout(
        label: 'Spring Extension (e)',
        value: extCm.toStringAsFixed(2),
        unit: 'cm',
        detail: 'k = ${k.toStringAsFixed(1)} N/m • E_el = ${energyJ.toStringAsFixed(3)} J',
      ));
      readouts.add(OpenLabReadout(
        label: 'Oscillation Period (T)',
        value: periodS.toStringAsFixed(3),
        unit: 's',
      ));
      equations.add('e = mg / k = ${extCm.toStringAsFixed(2)} cm');
    }

    // 3. Simple Pendulum Setup (Retort Stand + Mass + Metre Rule, without Spring)
    final stands =
        nodes.where((n) => n.equipmentId == 'eq_retort_stand').toList();
    final rules = nodes.where((n) => n.equipmentId == 'eq_metre_rule').toList();
    if (stands.isNotEmpty && masses.isNotEmpty && springs.isEmpty) {
      final lengthM = rules.isNotEmpty
          ? (rules.first.properties['lengthM'] ?? 0.80)
          : ((stands.first.properties['clampHeightCm'] ?? 80.0) / 100.0);
      final period = 2 * math.pi * math.sqrt(lengthM / 9.81);
      final t10 = period * 10.0;
      readouts.add(OpenLabReadout(
        label: 'Pendulum Period (T)',
        value: period.toStringAsFixed(3),
        unit: 's',
        detail: 'L = ${lengthM.toStringAsFixed(2)} m • 10 swings = ${t10.toStringAsFixed(2)} s',
      ));
      equations.add('T = 2π√(L/g) = ${period.toStringAsFixed(3)} s');
    }

    // 4. Thin Lens Optics
    final lenses =
        nodes.where((n) => n.equipmentId == 'eq_convex_lens').toList();
    if (lenses.isNotEmpty) {
      final f = lenses.first.properties['focalCm'] ?? 15.0;
      final u = lenses.first.properties['objectDistCm'] ?? 30.0;
      final denom = (1.0 / f) - (1.0 / u);
      if (denom.abs() < 1e-4) {
        readouts.add(const OpenLabReadout(
          label: 'Image Distance (v)',
          value: '∞',
          unit: 'cm',
          detail: 'Object at principal focus — parallel emergent rays',
        ));
      } else {
        final v = 1.0 / denom;
        final mag = -v / u;
        readouts.add(OpenLabReadout(
          label: 'Image Distance (v)',
          value: v.toStringAsFixed(1),
          unit: 'cm',
          detail:
              '${v > 0 ? "Real, inverted" : "Virtual, upright"} • M = ${mag.abs().toStringAsFixed(2)}×',
        ));
        equations.add(
            '1/f = 1/u + 1/v  ⇒  v = ${v.toStringAsFixed(1)} cm');
      }
    }

    // 5. Refraction (Snell's Law)
    final mirrors =
        nodes.where((n) => n.equipmentId == 'eq_plane_mirror').toList();
    if (mirrors.isNotEmpty) {
      final iDeg = mirrors.first.properties['angleDeg'] ?? 35.0;
      final n = mirrors.first.properties['refractiveIndex'] ?? 1.50;
      final sinR = (math.sin(iDeg * math.pi / 180.0) / n).clamp(-1.0, 1.0);
      final rDeg = math.asin(sinR) * 180.0 / math.pi;
      final critDeg = math.asin((1.0 / n).clamp(0.0, 1.0)) * 180.0 / math.pi;
      readouts.add(OpenLabReadout(
        label: 'Refracted Angle (r)',
        value: rDeg.toStringAsFixed(1),
        unit: '°',
        detail: 'i = ${iDeg.toStringAsFixed(0)}°, n = ${n.toStringAsFixed(2)}, θ_c = ${critDeg.toStringAsFixed(1)}°',
      ));
      equations.add('n = sin(i)/sin(r) = ${n.toStringAsFixed(2)}');
    }

    // 6. Mass / Thermal standalone readouts
    final balances = nodes.where((n) => n.equipmentId == 'eq_balance').toList();
    if (balances.isNotEmpty) {
      final m = balances.first.properties['sampleMassG'] ?? 150.0;
      readouts.add(OpenLabReadout(
        label: 'Balance Reading',
        value: m.toStringAsFixed(2),
        unit: 'g',
        detail: 'Weight = ${(m / 1000.0 * 9.81).toStringAsFixed(2)} N',
      ));
    }

    final thermos =
        nodes.where((n) => n.equipmentId == 'eq_thermometer').toList();
    if (thermos.isNotEmpty) {
      final tC = thermos.first.properties['tempC'] ?? 25.0;
      readouts.add(OpenLabReadout(
        label: 'Temperature',
        value: tC.toStringAsFixed(1),
        unit: '°C',
        detail: '${(tC + 273.15).toStringAsFixed(2)} K',
      ));
    }

    return OpenLabSimulationState(
      readouts: readouts,
      equation: equations.isEmpty ? null : equations.join('   |   '),
      statusSummary: readouts.isEmpty
          ? '${nodes.length} item(s) placed. Combine complementary apparatus (e.g. Power Supply + Resistor, or Spring + Slotted Masses) to measure live physical relationships.'
          : 'Live physics computation active (${nodes.length} apparatus, ${connections.length} link(s)).',
      nodeComputedValues: computed,
    );
  }

  // ===========================================================================
  // CHEMISTRY OPEN LAB SOLVER
  // ===========================================================================
  static OpenLabSimulationState _evaluateChemistry(
    List<LabSceneNode> nodes,
    List<LabSceneConnection> connections,
  ) {
    final readouts = <OpenLabReadout>[];
    final equations = <String>[];
    int? liquidColor;

    final hcls =
        nodes.where((n) => n.equipmentId == 'eq_reagent_hcl').toList();
    final naohs =
        nodes.where((n) => n.equipmentId == 'eq_reagent_naoh').toList();
    final burettes = nodes.where((n) => n.equipmentId == 'eq_burette').toList();
    final cuso4s =
        nodes.where((n) => n.equipmentId == 'eq_reagent_cuso4').toList();
    final burners =
        nodes.where((n) => n.equipmentId == 'eq_bunsen_burner').toList();
    final funnels =
        nodes.where((n) => n.equipmentId == 'eq_filter_funnel').toList();
    final distillers =
        nodes.where((n) => n.equipmentId == 'eq_distillation_set').toList();
    final hasIndicator =
        nodes.any((n) => n.equipmentId == 'eq_indicator');

    // 1. Acid-Base Stoichiometry & pH Computation
    double molesAcid = 0;
    double molesBase = 0;
    double totalVolL = 0;

    for (final a in hcls) {
      final c = a.properties['molarity'] ?? 0.10;
      final vL = (a.properties['volumeMl'] ?? 25.0) / 1000.0;
      molesAcid += c * vL;
      totalVolL += vL;
    }
    for (final b in naohs) {
      final c = b.properties['molarity'] ?? 0.10;
      final vL = (b.properties['volumeMl'] ?? 25.0) / 1000.0;
      molesBase += c * vL;
      totalVolL += vL;
    }
    if (burettes.isNotEmpty && hcls.isNotEmpty && naohs.isEmpty) {
      final c = burettes.first.properties['molarity'] ?? 0.10;
      final vL = (burettes.first.properties['volumeMl'] ?? 20.0) / 1000.0;
      molesBase += c * vL;
      totalVolL += vL;
    }

    if (totalVolL > 0) {
      final diff = molesAcid - molesBase;
      double ph;
      if (diff.abs() < 1e-7) {
        ph = 7.00;
      } else if (diff > 0) {
        final hConc = diff / totalVolL;
        ph = (-math.log(hConc) / math.ln10).clamp(0.0, 7.0);
      } else {
        final ohConc = (-diff) / totalVolL;
        final poh = (-math.log(ohConc) / math.ln10).clamp(0.0, 7.0);
        ph = (14.0 - poh).clamp(7.0, 14.0);
      }

      final indicatorDesc = !hasIndicator
          ? 'No indicator added'
          : (ph < 8.2 ? 'Colourless (phenolphthalein)' : 'Pink / Magenta (alkaline)');
      liquidColor = hasIndicator
          ? (ph < 6.5
              ? 0xFFD9534F
              : ph < 8.2
                  ? 0xFF5CB85C
                  : 0xFFD63384)
          : 0xFF4A90E2;

      readouts.add(OpenLabReadout(
        label: 'Mixture pH',
        value: ph.toStringAsFixed(2),
        detail:
            'Total volume ${(totalVolL * 1000).toStringAsFixed(1)} cm³ • $indicatorDesc',
      ));

      if (molesAcid > 0 && molesBase > 0) {
        final reacted = math.min(molesAcid, molesBase);
        final heatJ = reacted * 57300.0; // ΔH_neut ≈ -57.3 kJ/mol
        final deltaT = heatJ / (totalVolL * 1000.0 * 4.18);
        readouts.add(OpenLabReadout(
          label: 'Neutralisation ΔT',
          value: '+${deltaT.toStringAsFixed(2)}',
          unit: '°C',
          detail: 'n(H₂O) = ${(reacted * 1000).toStringAsFixed(2)} mmol',
        ));
        equations.add('HCl(aq) + NaOH(aq) → NaCl(aq) + H₂O(l)');
      }
    }

    // 2. Precipitation Reaction: CuSO4 + NaOH -> Cu(OH)2(s)
    if (cuso4s.isNotEmpty && naohs.isNotEmpty) {
      liquidColor = 0xFF2B7CD3;
      readouts.add(const OpenLabReadout(
        label: 'Precipitate Observed',
        value: 'Cu(OH)₂(s)',
        detail: 'Pale blue gelatinous precipitate, insoluble in excess NaOH',
      ));
      equations.add('Cu²⁺(aq) + 2OH⁻(aq) → Cu(OH)₂(s)');
    } else if (cuso4s.isNotEmpty) {
      liquidColor = 0xFF2563EB;
      readouts.add(OpenLabReadout(
        label: 'Solution',
        value: 'CuSO₄(aq)',
        detail:
            'Clear blue aqueous solution (${(cuso4s.first.properties['molarity'] ?? 0.5).toStringAsFixed(2)} mol/dm³)',
      ));
    }

    // 3. Heating & Distillation
    if (burners.isNotEmpty) {
      final tempC = burners.first.properties['heatLevel'] ?? 75.0;
      final isBoiling = tempC >= 100.0;
      readouts.add(OpenLabReadout(
        label: 'Solution Temp',
        value: tempC.toStringAsFixed(0),
        unit: '°C',
        detail: distillers.isNotEmpty
            ? (isBoiling
                ? 'Active distillation: vapour condensing in Liebig condenser'
                : 'Warming mixture toward 100 °C boiling plateau')
            : (isBoiling ? 'Vigorous boiling' : 'Gentle heating'),
      ));
    }

    // 4. Gravity Filtration
    if (funnels.isNotEmpty) {
      final hasPrecip = cuso4s.isNotEmpty && naohs.isNotEmpty;
      readouts.add(OpenLabReadout(
        label: 'Filtration Output',
        value: hasPrecip ? 'Solid Residue Retained' : 'Clear Filtrate',
        detail: hasPrecip
            ? 'Cu(OH)₂(s) retained on filter paper; colourless Na₂SO₄(aq) passes through'
            : 'No insoluble solid present to trap on filter paper',
      ));
    }

    return OpenLabSimulationState(
      readouts: readouts,
      equation: equations.isEmpty ? null : equations.join('   |   '),
      statusSummary: readouts.isEmpty
          ? 'Add reagents, glassware, or heating apparatus to simulate reactions and separation.'
          : 'Chemical system active (${nodes.length} apparatus, ${connections.length} link(s)).',
      liquidColorArgb: liquidColor,
    );
  }

  // ===========================================================================
  // BIOLOGY OPEN LAB SOLVER
  // ===========================================================================
  static OpenLabSimulationState _evaluateBiology(
    List<LabSceneNode> nodes,
    List<LabSceneConnection> connections,
  ) {
    final readouts = <OpenLabReadout>[];
    final equations = <String>[];

    final scopes =
        nodes.where((n) => n.equipmentId == 'eq_microscope').toList();
    final hasOnion =
        nodes.any((n) => n.equipmentId == 'eq_specimen_onion');
    final hasLeaf =
        nodes.any((n) => n.equipmentId == 'eq_specimen_leaf');
    final hasStain =
        nodes.any((n) => n.equipmentId == 'eq_iodine_stain');

    // 1. Compound Light Microscopy Optics
    if (scopes.isNotEmpty) {
      const objPowers = [4, 10, 40, 100];
      const fovsUm = [4500.0, 1800.0, 450.0, 180.0];
      final idx = (scopes.first.properties['objectiveIdx'] ?? 1)
          .round()
          .clamp(0, 3);
      final totalMag = 10 * objPowers[idx];
      final focus = scopes.first.properties['focus'] ?? 50.0;
      final optimalFocus = [48.0, 52.0, 56.0, 62.0][idx];
      final sharpness =
          (100.0 - (focus - optimalFocus).abs() * 2.2).clamp(10.0, 100.0);
      final specimenName = hasOnion
          ? 'Onion epidermis'
          : hasLeaf
              ? 'Dicot leaf TS'
              : 'Empty stage';

      readouts.add(OpenLabReadout(
        label: 'Total Magnification',
        value: '${totalMag}×',
        detail:
            'Eyepiece 10× × Objective ${objPowers[idx]}× • FOV ${fovsUm[idx].toStringAsFixed(0)} µm',
      ));
      readouts.add(OpenLabReadout(
        label: 'Image Sharpness',
        value: '${sharpness.toStringAsFixed(0)}%',
        detail:
            '$specimenName${hasStain ? " (stained — nuclei/starch high contrast)" : " (unstained)"}',
      ));
      equations.add('M_total = M_eyepiece × M_objective = ${totalMag}×');
    }

    // 2. Respirometer (Q10 Aerobic Respiration Rate)
    final resps =
        nodes.where((n) => n.equipmentId == 'eq_respirometer').toList();
    final baths =
        nodes.where((n) => n.equipmentId == 'eq_water_bath').toList();
    if (resps.isNotEmpty) {
      final tempC = baths.isNotEmpty
          ? (baths.first.properties['tempC'] ?? 25.0)
          : (resps.first.properties['tempC'] ?? 25.0);
      // Q10 ≈ 2 up to 38°C, enzyme denaturation above 40°C
      double rate;
      if (tempC <= 38.0) {
        rate = 12.0 * math.pow(2.0, (tempC - 20.0) / 10.0);
      } else {
        final peak = 12.0 * math.pow(2.0, 1.8);
        rate = math.max(1.5, peak * math.exp(-0.22 * (tempC - 38.0)));
      }
      readouts.add(OpenLabReadout(
        label: 'O₂ Uptake Rate',
        value: rate.toStringAsFixed(1),
        unit: 'mm³/min',
        detail: 'At ${tempC.toStringAsFixed(0)} °C with soda lime CO₂ absorber',
      ));
      equations.add('C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O + ATP');
    }

    // 3. Photosynthesis Lamp Inverse-Square Intensity
    final lamps =
        nodes.where((n) => n.equipmentId == 'eq_light_lamp').toList();
    if (lamps.isNotEmpty) {
      final dCm = math.max(10.0, lamps.first.properties['distanceCm'] ?? 30.0);
      final intensity = 10000.0 / (dCm * dCm); // arbitrary light units
      final bubblesPerMin = (85.0 * intensity / (intensity + 18.0));
      readouts.add(OpenLabReadout(
        label: 'Relative Light (1/d²)',
        value: intensity.toStringAsFixed(1),
        unit: 'a.u.',
        detail: 'Estimated O₂ rate: ${bubblesPerMin.toStringAsFixed(0)} bubbles/min',
      ));
      equations.add('I ∝ 1/d²  (d = ${dCm.toStringAsFixed(0)} cm)');
    }

    // 4. Ecology Quadrat Sampling
    final quadrats =
        nodes.where((n) => n.equipmentId == 'eq_quadrat').toList();
    if (quadrats.isNotEmpty) {
      final count = quadrats.first.properties['sampleCount'] ?? 14.0;
      final area = quadrats.first.properties['plotAreaM2'] ?? 100.0;
      final density = count / 0.25; // 0.5m × 0.5m = 0.25 m²
      final popEst = density * area;
      readouts.add(OpenLabReadout(
        label: 'Population Density',
        value: density.toStringAsFixed(1),
        unit: 'm⁻²',
        detail: 'Estimated total over ${area.toStringAsFixed(0)} m²: ${popEst.round()}',
      ));
    }

    return OpenLabSimulationState(
      readouts: readouts,
      equation: equations.isEmpty ? null : equations.join('   |   '),
      statusSummary: readouts.isEmpty
          ? 'Place a microscope, specimen slide, respirometer, or quadrat to take biological measurements.'
          : 'Biological bench active (${nodes.length} item(s), ${connections.length} link(s)).',
    );
  }

  // ===========================================================================
  // COMPUTER SCIENCE OPEN LAB SOLVER (Real Digital Logic Propagation)
  // ===========================================================================
  static OpenLabSimulationState _evaluateCs(
    List<LabSceneNode> nodes,
    List<LabSceneConnection> connections,
  ) {
    final states = <String, bool>{};
    final incoming = <String, List<String>>{};
    for (final c in connections) {
      incoming.putIfAbsent(c.toNodeId, () => <String>[]).add(c.fromNodeId);
    }

    // Initialize switch outputs
    for (final n in nodes) {
      if (n.equipmentId == 'eq_input_switch') {
        states[n.id] = (n.properties['state'] ?? 0).round() == 1;
      } else {
        states[n.id] = false;
      }
    }

    // Fixed-point propagation across up to N+2 iterations (handles multi-stage circuits)
    for (int pass = 0; pass < nodes.length + 2; pass++) {
      var changed = false;
      for (final n in nodes) {
        if (n.equipmentId == 'eq_input_switch') continue;
        final srcs = incoming[n.id] ?? const <String>[];
        final inputs = srcs.map((id) => states[id] ?? false).toList();
        bool next = false;
        switch (n.equipmentId) {
          case 'eq_gate_and':
            next = inputs.isNotEmpty && inputs.every((v) => v);
            break;
          case 'eq_gate_or':
            next = inputs.any((v) => v);
            break;
          case 'eq_gate_not':
            next = inputs.isEmpty ? true : !inputs.first;
            break;
          case 'eq_gate_xor':
            next = inputs.fold<bool>(false, (acc, v) => acc ^ v);
            break;
          case 'eq_led_probe':
            next = inputs.any((v) => v);
            break;
          default:
            next = inputs.any((v) => v);
        }
        if (states[n.id] != next) {
          states[n.id] = next;
          changed = true;
        }
      }
      if (!changed) break;
    }

    final readouts = <OpenLabReadout>[];
    final switches =
        nodes.where((n) => n.equipmentId == 'eq_input_switch').toList();
    final leds = nodes.where((n) => n.equipmentId == 'eq_led_probe').toList();
    final gates = nodes
        .where((n) => n.equipmentId.startsWith('eq_gate_'))
        .toList();

    if (switches.isNotEmpty) {
      final bits = switches.map((s) => states[s.id] == true ? '1' : '0').join('');
      final dec = int.tryParse(bits, radix: 2) ?? 0;
      readouts.add(OpenLabReadout(
        label: 'Input Vector',
        value: bits,
        detail: 'Decimal = $dec (${switches.length}-bit)',
      ));
    }
    for (int i = 0; i < leds.length; i++) {
      final on = states[leds[i].id] == true;
      readouts.add(OpenLabReadout(
        label: leds[i].label.isEmpty ? 'Output ${i + 1}' : leds[i].label,
        value: on ? '1 (HIGH)' : '0 (LOW)',
      ));
    }
    if (gates.isNotEmpty && leds.isEmpty) {
      final last = gates.last;
      readouts.add(OpenLabReadout(
        label: last.label,
        value: states[last.id] == true ? '1 (HIGH)' : '0 (LOW)',
        detail: 'Connect an Output LED Probe or toggle Input Switches',
      ));
    }

    return OpenLabSimulationState(
      readouts: readouts,
      equation: gates.isNotEmpty
          ? '${switches.length} input(s) • ${gates.length} gate(s) • ${connections.length} wire(s)'
          : null,
      statusSummary: readouts.isEmpty
          ? 'Place Input Switches, Logic Gates, and Output Probes — or open the Code / Spreadsheet / SQL Workstation.'
          : 'Live digital logic simulation active.',
      nodeDigitalStates: states,
    );
  }
}
