// lib/features/laboratory/data/physics_methodology_data.dart
// Part 18 (Physics Experimental Reconstruction Methodology — exclusively for Physics)
// & Part 19 (8 Compulsory Physics Experiment Reconstruction Challenges).

class PhysicsQuantitySpec {
  final String quantity;
  final String symbol;
  final String siUnit;
  final String role; // Independent, Dependent, Controlled, Derived, Constant
  final String measurementMethod;

  const PhysicsQuantitySpec({
    required this.quantity,
    required this.symbol,
    required this.siUnit,
    required this.role,
    required this.measurementMethod,
  });
}

class PhysicsInstrumentSpec {
  final String quantity;
  final String instrument;
  final String range;
  final String leastCount;
  final String uncertaintyNote;

  const PhysicsInstrumentSpec({
    required this.quantity,
    required this.instrument,
    required this.range,
    required this.leastCount,
    required this.uncertaintyNote,
  });
}

class PhysicsPrecautionGroup {
  final List<String> instrument;
  final List<String> measurement;
  final List<String> data;
  final List<String> experimental;

  const PhysicsPrecautionGroup({
    required this.instrument,
    required this.measurement,
    required this.data,
    required this.experimental,
  });
}

class PhysicsLinearisationSpec {
  final bool isLinearisable;
  final String originalEquation;
  final String linearForm; // y = m x + c form
  final String yVariable;
  final String xVariable;
  final String gradientMeaning;
  final String interceptMeaning;
  final String explanation;
  final List<String> axisOptions;
  final int correctAxisOptionIndex;

  const PhysicsLinearisationSpec({
    required this.isLinearisable,
    required this.originalEquation,
    required this.linearForm,
    required this.yVariable,
    required this.xVariable,
    required this.gradientMeaning,
    required this.interceptMeaning,
    required this.explanation,
    required this.axisOptions,
    required this.correctAxisOptionIndex,
  });
}

class PhysicsReconstructionSpec {
  final String experimentId;
  final String principle;
  final List<String> formulaChoices;
  final int correctFormulaIndex;
  final String formulaDerivationNote;
  final List<PhysicsQuantitySpec> quantities;
  final List<PhysicsInstrumentSpec> instruments;
  final List<String> distractorInstruments;
  final PhysicsPrecautionGroup precautions;
  final PhysicsLinearisationSpec linearisation;
  final List<String> systematicErrors;
  final List<String> randomErrors;
  final List<String> keyReportKeywords;

  const PhysicsReconstructionSpec({
    required this.experimentId,
    required this.principle,
    required this.formulaChoices,
    required this.correctFormulaIndex,
    required this.formulaDerivationNote,
    required this.quantities,
    required this.instruments,
    required this.distractorInstruments,
    required this.precautions,
    required this.linearisation,
    required this.systematicErrors,
    required this.randomErrors,
    required this.keyReportKeywords,
  });
}

enum ReconstructionChallengeKind {
  identifyExperiment,
  reconstructApparatus,
  identifyErrors,
  completeTable,
  lineariseEquation,
  graphAnalysis,
  writeReport,
  designOwnExperiment,
}

class PhysicsReconstructionChallenge {
  final String id;
  final int number;
  final ReconstructionChallengeKind kind;
  final String title;
  final String subtitle;
  final String scenario;
  final List<String> prompts;
  final List<String>? options;
  final int? correctOptionIndex;
  final List<String>? multiSelectItems;
  final Set<int>? correctMultiIndices;
  final double? expectedNumericAnswer;
  final double? numericTolerance;
  final String? numericUnit;
  final List<String> rubricKeywords;
  final String modelExplanation;

  const PhysicsReconstructionChallenge({
    required this.id,
    required this.number,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.scenario,
    required this.prompts,
    this.options,
    this.correctOptionIndex,
    this.multiSelectItems,
    this.correctMultiIndices,
    this.expectedNumericAnswer,
    this.numericTolerance,
    this.numericUnit,
    required this.rubricKeywords,
    required this.modelExplanation,
  });
}

class PhysicsMethodologyData {
  PhysicsMethodologyData._();

  static PhysicsReconstructionSpec forExperiment(String id) {
    return _byId[id] ?? _byId['phys_pendulum']!;
  }

  static final Map<String, PhysicsReconstructionSpec> _byId = {
    'phys_pendulum': const PhysicsReconstructionSpec(
      experimentId: 'phys_pendulum',
      principle: 'Simple Harmonic Motion under uniform gravitational restoring torque (small angles θ < 15°)',
      formulaChoices: [
        'T = 2π √(L / g)',
        'T = 2π √(m / k)',
        'F = m · g · L',
        'T = g · L² / 4π²',
      ],
      correctFormulaIndex: 0,
      formulaDerivationNote:
          'For small angles sin(θ) ≈ θ, so restoring acceleration a = -(g/L)x = -ω²x with ω = √(g/L), giving period T = 2π/ω = 2π√(L/g). Mass cancels because gravitational force and inertia are both proportional to m.',
      quantities: [
        PhysicsQuantitySpec(
          quantity: 'Length of Pendulum',
          symbol: 'L',
          siUnit: 'm',
          role: 'Independent',
          measurementMethod: 'Direct (suspension point to bob centre)',
        ),
        PhysicsQuantitySpec(
          quantity: 'Time for 10 Oscillations',
          symbol: 't₁₀',
          siUnit: 's',
          role: 'Dependent (Raw)',
          measurementMethod: 'Direct with stopwatch across equilibrium mark',
        ),
        PhysicsQuantitySpec(
          quantity: 'Period & Period Squared',
          symbol: 'T, T²',
          siUnit: 's, s²',
          role: 'Derived',
          measurementMethod: 'Calculated: T = t₁₀ / 10, then T²',
        ),
        PhysicsQuantitySpec(
          quantity: 'Release Angle & Bob Mass',
          symbol: 'θ₀, m',
          siUnit: '°, kg',
          role: 'Controlled',
          measurementMethod: 'Keep θ₀ < 15°; keep same bob',
        ),
        PhysicsQuantitySpec(
          quantity: 'Acceleration Due to Gravity',
          symbol: 'g',
          siUnit: 'm/s²',
          role: 'Unknown Constant',
          measurementMethod: 'Derived from gradient: g = 4π² / slope',
        ),
      ],
      instruments: [
        PhysicsInstrumentSpec(
          quantity: 'Length L',
          instrument: 'Metre rule',
          range: '0 – 1.50 m',
          leastCount: '1 mm (0.001 m)',
          uncertaintyNote: '±0.5 mm; avoid parallax and include bob radius',
        ),
        PhysicsInstrumentSpec(
          quantity: 'Bob diameter',
          instrument: 'Vernier calipers',
          range: '0 – 150 mm',
          leastCount: '0.1 mm (0.01 cm)',
          uncertaintyNote: 'Check zero error before measuring diameter d (r = d/2)',
        ),
        PhysicsInstrumentSpec(
          quantity: 'Time t₁₀',
          instrument: 'Digital stopwatch',
          range: '0 – 60 min',
          leastCount: '0.01 s',
          uncertaintyNote: 'Human reaction time ±0.2 s (reduced 10× by timing 10 swings)',
        ),
      ],
      distractorInstruments: ['Ammeter', 'Thermometer', 'Burette', 'Voltmeter'],
      precautions: PhysicsPrecautionGroup(
        instrument: [
          'Check Vernier calipers for zero error before measuring bob diameter.',
          'Read the metre rule strictly at eye level to eliminate parallax error.',
        ],
        measurement: [
          'Time at least 10 (or 20) complete oscillations to reduce human reaction-time error.',
          'Start and stop the stopwatch as the bob passes through the vertical equilibrium fiducial pin.',
        ],
        data: [
          'Record raw t₁₀ separately from calculated T and T² with SI units in column headings.',
          'Keep consistent significant figures (3 s.f.) and retain anomalous readings for re-check.',
        ],
        experimental: [
          'Keep angular amplitude below 15° so small-angle SHM holds.',
          'Ensure oscillations occur strictly in one vertical plane (no conical swirling) and shield from draughts.',
        ],
      ),
      linearisation: PhysicsLinearisationSpec(
        isLinearisable: true,
        originalEquation: 'T = 2π √(L / g)',
        linearForm: 'T² = (4π² / g) · L + 0',
        yVariable: 'T² (s²)',
        xVariable: 'L (m)',
        gradientMeaning: 'm = 4π² / g  ⇒  g = 4π² / m',
        interceptMeaning: 'c = 0 (non-zero intercept reveals systematic length zero error)',
        explanation:
            'T vs L is curved (T ∝ √L). Squaring both sides yields T² = (4π²/g)L, matching y = mx + c directly.',
        axisOptions: [
          'Plot T² (y-axis) against L (x-axis)',
          'Plot T (y-axis) against L (x-axis)',
          'Plot L (y-axis) against m (x-axis)',
          'Plot 1/T (y-axis) against L² (x-axis)',
        ],
        correctAxisOptionIndex: 0,
      ),
      systematicErrors: [
        'Measuring length only to top of bob instead of centre of mass (shifts intercept c).',
        'Using large release angles (>20°), which systematically lengthens T.',
      ],
      randomErrors: [
        'Human reaction-time variation when pressing stopwatch start/stop.',
        'Slight air currents or unintentional lateral push during release.',
      ],
      keyReportKeywords: ['pendulum', 'period', 'length', 'gravity', 'gradient', 'stopwatch', 'oscillation'],
    ),

    'phys_hooke': const PhysicsReconstructionSpec(
      experimentId: 'phys_hooke',
      principle: "Hooke's Law: within the elastic limit, tensile extension is directly proportional to applied load",
      formulaChoices: ['F = k · x', 'F = m · a', 'k = F · x', 'F = k / x²'],
      correctFormulaIndex: 0,
      formulaDerivationNote:
          'Interatomic bonds behave like linear restoring springs for small strains, yielding restoring force F = k·x where k is spring stiffness (N/m).',
      quantities: [
        PhysicsQuantitySpec(quantity: 'Applied Force', symbol: 'F = mg', siUnit: 'N', role: 'Independent', measurementMethod: 'Calculated from calibrated slotted masses'),
        PhysicsQuantitySpec(quantity: 'Extension', symbol: 'x = L - L₀', siUnit: 'm', role: 'Dependent', measurementMethod: 'Metre rule difference from natural length L₀'),
        PhysicsQuantitySpec(quantity: 'Spring Constant', symbol: 'k', siUnit: 'N/m', role: 'Unknown Constant', measurementMethod: 'Gradient of F against x'),
      ],
      instruments: [
        PhysicsInstrumentSpec(quantity: 'Extension x', instrument: 'Vertical metre rule + pointer', range: '0 – 100 cm', leastCount: '1 mm', uncertaintyNote: 'Read eye-level perpendicular to scale'),
        PhysicsInstrumentSpec(quantity: 'Mass m', instrument: 'Slotted masses & balance', range: '0 – 500 g', leastCount: '1 g', uncertaintyNote: 'Check mass calibration; multiply by g = 9.81 m/s²'),
      ],
      distractorInstruments: ['Stopwatch', 'Ammeter', 'Measuring cylinder'],
      precautions: PhysicsPrecautionGroup(
        instrument: ['Clamp the metre rule strictly vertically using a set square.', 'Attach a thin horizontal optical pointer close to the scale to avoid parallax.'],
        measurement: ['Wait until the spring stops oscillating before reading the pointer.', 'Verify the pointer returns to L₀ after unloading (confirming elastic limit was not exceeded).'],
        data: ['Convert extension from cm to metres (m) before calculating k in N/m.', 'Include units in column headings and tabulate both L and x = L - L₀.'],
        experimental: ['Do not overload the spring beyond its elastic limit.', 'Add masses gently without jerking the retort stand.'],
      ),
      linearisation: PhysicsLinearisationSpec(
        isLinearisable: true,
        originalEquation: 'F = k · x',
        linearForm: 'F = k · x + 0',
        yVariable: 'Force F (N)',
        xVariable: 'Extension x (m)',
        gradientMeaning: 'm = k (spring constant in N/m)',
        interceptMeaning: 'c = 0 (if x = L - L₀ is correctly subtracted)',
        explanation: 'F = kx is already linear in y = mx + c form with slope k and zero intercept.',
        axisOptions: [
          'Plot Force F (y-axis) against Extension x in metres (x-axis)',
          'Plot Extension x² (y-axis) against Mass (x-axis)',
          'Plot 1/F (y-axis) against x (x-axis)',
        ],
        correctAxisOptionIndex: 0,
      ),
      systematicErrors: ['Forgetting to subtract natural unloaded length L₀ (gives non-zero intercept).', 'Parallax error from consistently reading above pointer level.'],
      randomErrors: ['Small residual vertical oscillations during reading.', 'Slight friction if pointer brushes against ruler.'],
      keyReportKeywords: ['hooke', 'force', 'extension', 'spring', 'gradient', 'elastic'],
    ),

    'phys_ohm': const PhysicsReconstructionSpec(
      experimentId: 'phys_ohm',
      principle: "Ohm's Law: current through a metallic conductor at constant temperature is proportional to potential difference",
      formulaChoices: ['V = I · R', 'V = I / R', 'R = I · V', 'P = I / R'],
      correctFormulaIndex: 0,
      formulaDerivationNote: 'Constant drift mobility in a conductor at fixed temperature yields V ∝ I with proportionality constant R (resistance in Ω).',
      quantities: [
        PhysicsQuantitySpec(quantity: 'Current', symbol: 'I', siUnit: 'A', role: 'Independent/Measured', measurementMethod: 'Series Ammeter'),
        PhysicsQuantitySpec(quantity: 'Potential Difference', symbol: 'V', siUnit: 'V', role: 'Dependent/Measured', measurementMethod: 'Parallel Voltmeter'),
        PhysicsQuantitySpec(quantity: 'Resistance', symbol: 'R', siUnit: 'Ω', role: 'Unknown Constant', measurementMethod: 'Gradient of V against I'),
      ],
      instruments: [
        PhysicsInstrumentSpec(quantity: 'Current I', instrument: 'Ammeter (series)', range: '0 – 3.0 A', leastCount: '0.01 A', uncertaintyNote: 'Check zero error; connect in series'),
        PhysicsInstrumentSpec(quantity: 'Voltage V', instrument: 'Voltmeter (parallel)', range: '0 – 12.0 V', leastCount: '0.1 V', uncertaintyNote: 'Connect strictly across the resistor terminals'),
      ],
      distractorInstruments: ['Micrometer screw gauge', 'Stopwatch', 'Burette'],
      precautions: PhysicsPrecautionGroup(
        instrument: ['Check ammeter and voltmeter zero readings with switch open.', 'Verify correct +/− polarity before closing the circuit.'],
        measurement: ['Take readings quickly and open the switch between trials to keep temperature constant.'],
        data: ['Tabulate I (A) and V (V) to consistent decimal places.'],
        experimental: ['Ensure tight wire connections to avoid contact resistance.', 'Keep current low enough to prevent Joule heating of the resistor.'],
      ),
      linearisation: PhysicsLinearisationSpec(
        isLinearisable: true,
        originalEquation: 'V = I · R',
        linearForm: 'V = R · I + 0',
        yVariable: 'Potential Difference V (V)',
        xVariable: 'Current I (A)',
        gradientMeaning: 'm = R (Resistance in Ω)',
        interceptMeaning: 'c = 0 V',
        explanation: 'V = RI directly matches y = mx + c, making resistance equal to the V–I gradient.',
        axisOptions: [
          'Plot V (y-axis) against I (x-axis)',
          'Plot V² (y-axis) against I (x-axis)',
          'Plot 1/V (y-axis) against I (x-axis)',
        ],
        correctAxisOptionIndex: 0,
      ),
      systematicErrors: ['Zero offset on analog meters.', 'Joule heating raising resistor temperature at high currents.'],
      randomErrors: ['Fluctuating contact resistance at crocodile clips.', 'Needle reading parallax.'],
      keyReportKeywords: ['ohm', 'voltage', 'current', 'resistance', 'ammeter', 'voltmeter', 'temperature'],
    ),

    'phys_lens': const PhysicsReconstructionSpec(
      experimentId: 'phys_lens',
      principle: 'Thin Convex Lens refraction equation relating object distance u, image distance v, and focal length f',
      formulaChoices: ['1/u + 1/v = 1/f', 'u + v = f', 'u · v = f', '1/u - 1/v = f'],
      correctFormulaIndex: 0,
      formulaDerivationNote: 'Similar triangles formed by paraxial rays through the optical centre and principal focus give 1/u + 1/v = 1/f.',
      quantities: [
        PhysicsQuantitySpec(quantity: 'Object Distance', symbol: 'u', siUnit: 'cm (or m)', role: 'Independent', measurementMethod: 'Optical bench metre scale'),
        PhysicsQuantitySpec(quantity: 'Image Distance', symbol: 'v', siUnit: 'cm (or m)', role: 'Dependent', measurementMethod: 'Optical bench metre scale at sharpest focus'),
        PhysicsQuantitySpec(quantity: 'Reciprocals', symbol: '1/u, 1/v', siUnit: 'cm⁻¹', role: 'Derived', measurementMethod: 'Calculated reciprocals for linearisation'),
      ],
      instruments: [
        PhysicsInstrumentSpec(quantity: 'u and v', instrument: 'Optical bench metre rule', range: '0 – 100 cm', leastCount: '1 mm', uncertaintyNote: 'Measure from centre plane of lens'),
      ],
      distractorInstruments: ['Spring balance', 'Ammeter', 'Stopwatch'],
      precautions: PhysicsPrecautionGroup(
        instrument: ['Align object, lens centre, and screen along the same horizontal principal axis.'],
        measurement: ['Move screen back and forth to bracket the sharpest focus position.'],
        data: ['Record only real images (u > f) for the 1/v vs 1/u linear plot.'],
        experimental: ['Conduct in a dimly lit room so the projected image contrast is crisp.'],
      ),
      linearisation: PhysicsLinearisationSpec(
        isLinearisable: true,
        originalEquation: '1/u + 1/v = 1/f',
        linearForm: '1/v = (-1) · (1/u) + 1/f',
        yVariable: '1/v (cm⁻¹)',
        xVariable: '1/u (cm⁻¹)',
        gradientMeaning: 'm = -1 (dimensionless check of accuracy)',
        interceptMeaning: 'c = 1/f  ⇒  f = 1 / c',
        explanation: 'v vs u is a hyperbola; taking reciprocals transforms it into a straight line of slope -1 and intercept 1/f.',
        axisOptions: [
          'Plot 1/v (y-axis) against 1/u (x-axis)',
          'Plot v (y-axis) against u (x-axis)',
          'Plot v² (y-axis) against u (x-axis)',
        ],
        correctAxisOptionIndex: 0,
      ),
      systematicErrors: ['Measuring u or v from lens holder edge instead of optical centre.'],
      randomErrors: ['Depth-of-focus ambiguity when judging sharpest screen image.'],
      keyReportKeywords: ['lens', 'focal', 'image', 'object', 'intercept', 'real'],
    ),

    'phys_snell': const PhysicsReconstructionSpec(
      experimentId: 'phys_snell',
      principle: "Snell's Law of Refraction across an optical boundary",
      formulaChoices: ['n₁ sin(i) = n₂ sin(r)', 'n = i / r', 'sin(i) + sin(r) = n', 'n = cos(i) / cos(r)'],
      correctFormulaIndex: 0,
      formulaDerivationNote: 'Wavefront continuity across a boundary where light speed drops from c to c/n requires sin(i)/sin(r) = n₂/n₁.',
      quantities: [
        PhysicsQuantitySpec(quantity: 'Angle of Incidence', symbol: 'i', siUnit: '°', role: 'Independent', measurementMethod: 'Protractor from normal'),
        PhysicsQuantitySpec(quantity: 'Angle of Refraction', symbol: 'r', siUnit: '°', role: 'Dependent', measurementMethod: 'Protractor from normal'),
        PhysicsQuantitySpec(quantity: 'Refractive Index', symbol: 'n', siUnit: 'dimensionless', role: 'Unknown Constant', measurementMethod: 'Gradient of sin(i) against sin(r)'),
      ],
      instruments: [
        PhysicsInstrumentSpec(quantity: 'Angles i & r', instrument: '360° Protractor', range: '0 – 90°', leastCount: '1°', uncertaintyNote: 'Always measure from the normal line'),
      ],
      distractorInstruments: ['Stopwatch', 'Balance', 'Voltmeter'],
      precautions: PhysicsPrecautionGroup(
        instrument: ['Centre the protractor accurately at the point of incidence on the boundary.'],
        measurement: ['Use a narrow collimated ray beam and measure from the normal, never the block surface.'],
        data: ['Compute sin(i) and sin(r) to 3–4 decimal places in degrees mode.'],
        experimental: ['Keep the glass block firmly fixed on its traced outline throughout.'],
      ),
      linearisation: PhysicsLinearisationSpec(
        isLinearisable: true,
        originalEquation: 'sin(i) = n · sin(r)',
        linearForm: 'sin(i) = n · sin(r) + 0',
        yVariable: 'sin(i)',
        xVariable: 'sin(r)',
        gradientMeaning: 'm = n (Refractive index)',
        interceptMeaning: 'c = 0',
        explanation: 'i vs r curves at large angles, whereas sin(i) vs sin(r) is strictly linear with gradient n.',
        axisOptions: [
          'Plot sin(i) (y-axis) against sin(r) (x-axis)',
          'Plot i (y-axis) against r (x-axis)',
          'Plot cos(i) (y-axis) against r (x-axis)',
        ],
        correctAxisOptionIndex: 0,
      ),
      systematicErrors: ['Misaligned normal line shifting all angle measurements by a constant offset.'],
      randomErrors: ['Finite beam width making exact centre hard to mark.'],
      keyReportKeywords: ['snell', 'refraction', 'normal', 'sin', 'refractive', 'gradient'],
    ),

    'phys_boyle': const PhysicsReconstructionSpec(
      experimentId: 'phys_boyle',
      principle: "Boyle's Law: pressure of a fixed mass of gas at constant temperature is inversely proportional to volume",
      formulaChoices: ['P · V = constant', 'P / V = constant', 'P + V = constant', 'P = V² · T'],
      correctFormulaIndex: 0,
      formulaDerivationNote: 'At constant T, average molecular kinetic energy is fixed; halving volume doubles wall collision frequency, doubling pressure.',
      quantities: [
        PhysicsQuantitySpec(quantity: 'Gas Volume', symbol: 'V', siUnit: 'cm³ (or m³)', role: 'Independent', measurementMethod: 'Graduated gas syringe'),
        PhysicsQuantitySpec(quantity: 'Reciprocal Volume', symbol: '1/V', siUnit: 'cm⁻³', role: 'Derived', measurementMethod: 'Calculated 1/V'),
        PhysicsQuantitySpec(quantity: 'Gas Pressure', symbol: 'P', siUnit: 'kPa', role: 'Dependent', measurementMethod: 'Bourdon / digital pressure gauge'),
      ],
      instruments: [
        PhysicsInstrumentSpec(quantity: 'Volume V', instrument: 'Graduated gas syringe', range: '10 – 60 cm³', leastCount: '1 cm³', uncertaintyNote: 'Account for dead volume in tubing'),
        PhysicsInstrumentSpec(quantity: 'Pressure P', instrument: 'Pressure gauge', range: '0 – 300 kPa', leastCount: '1 kPa', uncertaintyNote: 'Read at eye level'),
      ],
      distractorInstruments: ['Vernier calipers', 'Ammeter'],
      precautions: PhysicsPrecautionGroup(
        instrument: ['Check tubing seals for air leaks before starting.'],
        measurement: ['Wait 30 seconds after each compression so temperature returns to ambient (isothermal).'],
        data: ['Tabulate V, 1/V, P, and PV product.'],
        experimental: ['Compress slowly to avoid adiabatic heating.'],
      ),
      linearisation: PhysicsLinearisationSpec(
        isLinearisable: true,
        originalEquation: 'P · V = k',
        linearForm: 'P = k · (1/V) + 0',
        yVariable: 'Pressure P (kPa)',
        xVariable: 'Reciprocal Volume 1/V (cm⁻³)',
        gradientMeaning: 'm = k = P·V',
        interceptMeaning: 'c = 0',
        explanation: 'P vs V is a curve (hyperbola); plotting P against 1/V linearises the inverse relationship.',
        axisOptions: [
          'Plot Pressure P (y-axis) against 1/V (x-axis)',
          'Plot Pressure P (y-axis) against V (x-axis)',
          'Plot V² (y-axis) against P (x-axis)',
        ],
        correctAxisOptionIndex: 0,
      ),
      systematicErrors: ['Unmeasured dead volume in connecting tube.', 'Trapped air slowly leaking past piston seal.'],
      randomErrors: ['Small temperature drifts during compression.'],
      keyReportKeywords: ['boyle', 'pressure', 'volume', 'inverse', 'temperature', 'constant'],
    ),

    'phys_projectile': const PhysicsReconstructionSpec(
      experimentId: 'phys_projectile',
      principle: 'Independent horizontal constant velocity and vertical uniform gravitational acceleration',
      formulaChoices: ['R = (u² sin 2θ) / g', 'R = u · g · cos θ', 'R = u / (2g sin θ)', 'R = ½ g θ²'],
      correctFormulaIndex: 0,
      formulaDerivationNote: 'Combining flight time t = 2u sin(θ)/g with horizontal range R = (u cos θ)·t gives R = u² sin(2θ)/g.',
      quantities: [
        PhysicsQuantitySpec(quantity: 'Launch Angle', symbol: 'θ', siUnit: '°', role: 'Independent', measurementMethod: 'Launcher protractor'),
        PhysicsQuantitySpec(quantity: 'Horizontal Range', symbol: 'R', siUnit: 'm', role: 'Dependent', measurementMethod: 'Landing tape measure'),
        PhysicsQuantitySpec(quantity: 'Muzzle Speed', symbol: 'u', siUnit: 'm/s', role: 'Controlled', measurementMethod: 'Photogate / fixed spring notch'),
      ],
      instruments: [
        PhysicsInstrumentSpec(quantity: 'Angle θ', instrument: 'Launcher protractor', range: '0 – 90°', leastCount: '1°', uncertaintyNote: 'Ensure launcher base is horizontal'),
        PhysicsInstrumentSpec(quantity: 'Range R', instrument: 'Metre tape', range: '0 – 100 m', leastCount: '1 cm', uncertaintyNote: 'Measure from directly beneath muzzle'),
      ],
      distractorInstruments: ['Voltmeter', 'Thermometer'],
      precautions: PhysicsPrecautionGroup(
        instrument: ['Level the launcher base horizontally before setting angle θ.'],
        measurement: ['Fire 3 repeat shots per angle and average landing impact marks.'],
        data: ['Record θ, R, Hmax and t with consistent SI units.'],
        experimental: ['Use the exact same launch speed setting across every angle.'],
      ),
      linearisation: PhysicsLinearisationSpec(
        isLinearisable: false,
        originalEquation: 'R = (u² / g) · sin(2θ)',
        linearForm: 'R vs θ is a symmetric curve peaking at 45° (or R vs sin(2θ) is linear)',
        yVariable: 'Range R (m)',
        xVariable: 'Launch Angle θ (°)',
        gradientMeaning: 'Peak occurs at θ = 45° where sin(2θ) = 1',
        interceptMeaning: 'R = 0 at θ = 0° and 90°',
        explanation: 'To examine maximum range directly, plot smooth curve R against θ; do not force a straight line through a parabolic peak!',
        axisOptions: [
          'Plot Range R (y-axis) against Launch Angle θ (x-axis) as a smooth curve',
          'Plot Angle (y-axis) against Mass (x-axis)',
          'Force a straight line through R vs θ',
        ],
        correctAxisOptionIndex: 0,
      ),
      systematicErrors: ['Air drag shortening actual range and shifting optimal angle slightly below 45°.'],
      randomErrors: ['Slight variation in spring release speed between launches.'],
      keyReportKeywords: ['projectile', 'angle', 'range', '45', 'parabolic', 'gravity'],
    ),

    'phys_archimedes': const PhysicsReconstructionSpec(
      experimentId: 'phys_archimedes',
      principle: "Archimedes' Principle: upthrust equals weight of displaced fluid",
      formulaChoices: ['U = ρ · V · g', 'U = m / V', 'U = ρ / (V · g)', 'U = W_air + W_app'],
      correctFormulaIndex: 0,
      formulaDerivationNote: 'Fluid pressure difference between bottom and top faces integrates to upward buoyancy U = ρ_fluid · V_displaced · g.',
      quantities: [
        PhysicsQuantitySpec(quantity: 'Displaced Volume', symbol: 'V_disp', siUnit: 'cm³ (m³)', role: 'Independent', measurementMethod: 'Measuring cylinder under overflow spout'),
        PhysicsQuantitySpec(quantity: 'Upthrust', symbol: 'U = W_air - W_app', siUnit: 'N', role: 'Dependent', measurementMethod: 'Spring balance difference'),
        PhysicsQuantitySpec(quantity: 'Fluid Density', symbol: 'ρ', siUnit: 'kg/m³', role: 'Unknown Constant', measurementMethod: 'Slope / g'),
      ],
      instruments: [
        PhysicsInstrumentSpec(quantity: 'Weight & Upthrust', instrument: 'Spring balance (Newton meter)', range: '0 – 10 N', leastCount: '0.1 N', uncertaintyNote: 'Check zero error while suspended vertically'),
        PhysicsInstrumentSpec(quantity: 'Displaced Volume', instrument: 'Measuring cylinder', range: '0 – 250 cm³', leastCount: '1 cm³', uncertaintyNote: 'Read bottom of meniscus at eye level'),
      ],
      distractorInstruments: ['Micrometer', 'Ammeter'],
      precautions: PhysicsPrecautionGroup(
        instrument: ['Zero the spring balance vertically before hanging the block.'],
        measurement: ['Fill the Eureka can until water just drips from the spout before starting.'],
        data: ['Record both W_air and W_app, then calculate U = W_air - W_app.'],
        experimental: ['Do not let the submerged block touch the bottom or sides of the Eureka can.'],
      ),
      linearisation: PhysicsLinearisationSpec(
        isLinearisable: true,
        originalEquation: 'U = ρ · g · V',
        linearForm: 'U = (ρg) · V + 0',
        yVariable: 'Upthrust U (N)',
        xVariable: 'Displaced Volume V (cm³)',
        gradientMeaning: 'm = ρg  ⇒  ρ = m / g',
        interceptMeaning: 'c = 0 N',
        explanation: 'Upthrust is directly proportional to displaced volume, giving a straight line through the origin.',
        axisOptions: [
          'Plot Upthrust U (y-axis) against Displaced Volume V (x-axis)',
          'Plot W_air (y-axis) against Time (x-axis)',
          'Plot 1/U (y-axis) against V (x-axis)',
        ],
        correctAxisOptionIndex: 0,
      ),
      systematicErrors: ['Water clinging to spout or Eureka can initially under-filled.'],
      randomErrors: ['Meniscus reading uncertainty on measuring cylinder.'],
      keyReportKeywords: ['archimedes', 'upthrust', 'displaced', 'density', 'volume', 'buoyancy'],
    ),
  };

  /// Part 19: All 8 Compulsory Physics Experiment Reconstruction Challenges.
  static const List<PhysicsReconstructionChallenge> challenges = [
    PhysicsReconstructionChallenge(
      id: 'recon_1',
      number: 1,
      kind: ReconstructionChallengeKind.identifyExperiment,
      title: 'Challenge 1: Identify the Experiment',
      subtitle: 'From Aim → Formula, Quantities, Instruments & Precautions',
      scenario:
          'AIM: "Determine the Young\'s modulus (or stiffness) of a thin cylindrical copper wire by stretching it under known weights and measuring its tiny extension (~0.5 mm) and wire diameter (~0.40 mm)."',
      prompts: [
        'Which measuring instrument is essential for measuring the 0.40 mm diameter of the thin copper wire accurately?',
      ],
      options: [
        'Metre rule (least count 1 mm)',
        'Micrometer screw gauge (least count 0.01 mm)',
        'Measuring cylinder (least count 1 cm³)',
        'Spring balance (least count 0.1 N)',
      ],
      correctOptionIndex: 1,
      rubricKeywords: ['micrometer', '0.01', 'zero error', 'diameter'],
      modelExplanation:
          'A 0.40 mm wire cannot be measured with a 1 mm metre rule (250% error!). A micrometer screw gauge (least count 0.01 mm) gives 2.5% resolution; check zero error and take perpendicular diameter readings along the wire.',
    ),
    PhysicsReconstructionChallenge(
      id: 'recon_2',
      number: 2,
      kind: ReconstructionChallengeKind.reconstructApparatus,
      title: 'Challenge 2: Reconstruct the Apparatus',
      subtitle: 'Select every required instrument & reject distractors',
      scenario:
          'OBJECTIVE: Determine the specific heat capacity c of an aluminium metal block using electrical heating (E = V·I·t = m·c·ΔT). Select ONLY the instruments required for this investigation.',
      prompts: [
        'Tap every instrument needed to reconstruct this electrical calorimetry setup:',
      ],
      multiSelectItems: [
        'Digital Stopwatch (measure heating time t)',
        'Ammeter & Voltmeter (measure current I & voltage V)',
        'Thermometer (measure temperature rise ΔT)',
        'Top-pan Balance (measure block mass m)',
        'Vernier Calipers',
        'Optical Bench Convex Lens',
      ],
      correctMultiIndices: {0, 1, 2, 3},
      rubricKeywords: ['stopwatch', 'ammeter', 'voltmeter', 'thermometer', 'balance'],
      modelExplanation:
          'From V·I·t = m·c·ΔT, you must measure V (voltmeter), I (ammeter), t (stopwatch), m (balance), and ΔT (thermometer). Calipers and lenses are irrelevant distractors.',
    ),
    PhysicsReconstructionChallenge(
      id: 'recon_3',
      number: 3,
      kind: ReconstructionChallengeKind.identifyErrors,
      title: 'Challenge 3: Identify Experimental Errors',
      subtitle: 'Audit a flawed student procedure and pinpoint the root mistake',
      scenario:
          'A student investigating a simple pendulum to find g:\n1. Released the bob at θ = 45° so it would swing dramatically.\n2. Timed ONLY 1 single oscillation for each length.\n3. Measured string length from the clamp to the TOP hook of the bob.\nWhich error causes a SYSTEMATIC shift (non-zero intercept) on the T² vs L graph?',
      prompts: ['Select the mistake that introduces a systematic zero-offset error in L:'],
      options: [
        'Measuring length only to the top hook instead of the bob\'s centre of mass',
        'Recording t in seconds instead of minutes',
        'Using a brass bob instead of steel',
        'Plotting T² on the y-axis and L on the x-axis',
      ],
      correctOptionIndex: 0,
      rubricKeywords: ['centre of mass', 'radius', 'systematic', 'intercept'],
      modelExplanation:
          'Omitting the bob radius r makes every recorded L smaller than true L by a constant amount r, shifting the T² vs L line horizontally and creating a non-zero intercept (systematic error). Also: keep θ < 15° and time 10–20 swings!',
    ),
    PhysicsReconstructionChallenge(
      id: 'recon_4',
      number: 4,
      kind: ReconstructionChallengeKind.completeTable,
      title: 'Challenge 4: Complete the Observation Table',
      subtitle: 'Fix missing derived values & check units/significant figures',
      scenario:
          'Pendulum Raw Data for L = 0.90 m: A student recorded 10 complete oscillations in t₁₀ = 19.00 s.\nCompute the missing derived column value T² (in s²) for this row to 2 decimal places.',
      prompts: ['Enter T² (in s²) for t₁₀ = 19.00 s:'],
      expectedNumericAnswer: 3.61,
      numericTolerance: 0.03,
      numericUnit: 's²',
      rubricKeywords: ['1.90', '3.61', 's²'],
      modelExplanation:
          'First find single period T = t₁₀ / 10 = 19.00 / 10 = 1.90 s. Then square it: T² = (1.90)² = 3.61 s² (always include unit s² in the column heading!).',
    ),
    PhysicsReconstructionChallenge(
      id: 'recon_5',
      number: 5,
      kind: ReconstructionChallengeKind.lineariseEquation,
      title: 'Challenge 5: Linearise the Equation',
      subtitle: 'Transform a non-linear physical law into y = m·x + c',
      scenario:
          'A ball falls from rest through height h in time t according to h = ½ g t². You want to determine g accurately from the gradient of a straight-line graph.',
      prompts: [
        'Which axis pair linearises h = ½ g t² into y = m·x + c, and what does the gradient m equal?',
      ],
      options: [
        'Plot h (y) vs t (x); gradient = g',
        'Plot h (y) vs t² (x); gradient m = ½ g  ⇒  g = 2m',
        'Plot √h (y) vs t² (x); gradient = g',
        'Plot 1/h (y) vs t (x); gradient = 2g',
      ],
      correctOptionIndex: 1,
      rubricKeywords: ['t²', 'gradient', '2m', 'linear'],
      modelExplanation:
          'Comparing h = (½g)·t² + 0 with y = m·x + c gives y = h, x = t², slope m = ½g, and intercept c = 0. Thus g = 2 × gradient.',
    ),
    PhysicsReconstructionChallenge(
      id: 'recon_6',
      number: 6,
      kind: ReconstructionChallengeKind.graphAnalysis,
      title: 'Challenge 6: Graph Analysis & Constant Calculation',
      subtitle: 'Extract gradient from experimental coordinates and compute k',
      scenario:
          'From a Hooke\'s Law F against x graph, two widely separated points on the line of best fit are:\n• Point A: (x₁ = 0.020 m, F₁ = 0.60 N)\n• Point B: (x₂ = 0.140 m, F₂ = 4.20 N)\nCalculate the spring constant k (in N/m).',
      prompts: ['Enter the spring constant k (N/m):'],
      expectedNumericAnswer: 30.0,
      numericTolerance: 0.5,
      numericUnit: 'N/m',
      rubricKeywords: ['30', 'N/m', 'gradient'],
      modelExplanation:
          'Gradient k = ΔF / Δx = (4.20 - 0.60) / (0.140 - 0.020) = 3.60 / 0.120 = 30.0 N/m. Always use two widely separated points ON the line of best fit, not raw unaligned table points.',
    ),
    PhysicsReconstructionChallenge(
      id: 'recon_7',
      number: 7,
      kind: ReconstructionChallengeKind.writeReport,
      title: 'Challenge 7: Write an Evidence-Based Conclusion',
      subtitle: 'Synthesise data, linear graph, constant & error analysis',
      scenario:
          'Simulated Ohm\'s Law data for a metallic wire yielded a straight V vs I graph through the origin with gradient 12.1 Ω (R² = 0.999) against nominal 12.0 Ω (0.8% error). Write a concise scientific conclusion & error evaluation addressing the aim.',
      prompts: [
        'Write your scientific conclusion referencing proportionality, gradient/resistance in Ω, and one precaution/source of error:',
      ],
      rubricKeywords: ['proportional', '12.1', 'ohm', 'temperature', 'origin', 'linear'],
      modelExplanation:
          'A strong conclusion directly answers the aim with numbers: "Potential difference V is directly proportional to current I because the V–I graph is a straight line through the origin (R² = 0.999), verifying Ohm\'s Law. The wire\'s resistance from the gradient is 12.1 Ω (0.8% error). Opening the switch between readings prevented temperature rise."',
    ),
    PhysicsReconstructionChallenge(
      id: 'recon_8',
      number: 8,
      kind: ReconstructionChallengeKind.designOwnExperiment,
      title: 'Challenge 8: Design Your Own Experiment',
      subtitle: 'Highest-level independent reconstruction from an unfamiliar problem',
      scenario:
          'UNFAMILIAR PROBLEM: "Investigate how the intensity I of light from a point LED bulb varies with distance d from the bulb, and test whether the Inverse-Square Law (I = k / d²) holds."',
      prompts: [
        'Reconstruct the investigation completely: state the formula, independent/dependent/controlled variables, instruments (metre rule + lux meter), precautions (dark room), linearisation (I vs 1/d²), and how you would conclude.',
      ],
      rubricKeywords: ['1/d', 'metre', 'dark', 'lux', 'inverse', 'straight', 'origin'],
      modelExplanation:
          'Formula: I = k / d². Independent: distance d (metre rule, ±1 mm). Dependent: light intensity I (digital lux meter). Controlled: constant LED voltage, dark room (zero ambient light). Linearisation: plot I on y-axis against 1/d² on x-axis — a straight line through the origin confirms the Inverse-Square Law with gradient k.',
    ),
  ];
}
