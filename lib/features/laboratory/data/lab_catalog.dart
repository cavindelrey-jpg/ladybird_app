// lib/features/laboratory/data/lab_catalog.dart
// Self-contained offline catalog of 24 practical laboratory experiments across
// Physics (8), Chemistry (6), Biology (5), and Computer Science (5), tailored
// to the Cameroon GCE O-Level / A-Level and secondary science syllabus.

import '../models/lab_models.dart';

class LabCatalog {
  LabCatalog._();

  static const List<LabExperimentSpec> all = [
    // =========================================================================
    // PHYSICS (8 Experiments — Simple Pendulum is the Flagship Reference Lab)
    // =========================================================================
    LabExperimentSpec(
      id: 'phys_pendulum',
      discipline: LabDiscipline.physics,
      difficulty: LabDifficulty.oLevel,
      isReferenceFlagship: true,
      title: 'Simple Pendulum & Measuring g',
      subtitle: 'Determine acceleration due to gravity from T² vs L regression',
      aim:
          'Investigate the relationship between the length L of a simple pendulum and its period of oscillation T, and determine the local acceleration due to gravity g from the gradient of a T² against L graph.',
      equation: 'T = 2π √(L / g)   ⇒   T² = (4π² / g) · L',
      theory:
          'For small angular displacements (θ < 15°), the restoring torque on a pendulum bob is approximately proportional to its angular displacement, producing simple harmonic motion. Squaring T = 2π√(L/g) yields T² = (4π²/g)L. Plotting T² on the vertical axis against L on the horizontal axis produces a straight line through the origin with slope m = 4π²/g, from which g = 4π²/m is determined independently of bob mass.',
      apparatus: [
        'Retort stand, bosshead & split-cork clamp (draggable vertically)',
        'Inextensible light string (0.20 m – 1.50 m)',
        'Spherical metallic pendulum bob (draggable release angle)',
        'Digital stopwatch & automated 10-oscillation counter',
        'Metre rule (mm divisions) & angular protractor scale',
      ],
      procedure: [
        'Drag the clamp along the retort stand (or adjust Length L) to 0.40 m.',
        'Drag the pendulum bob sideways to a small release angle (10°–15°) and release it.',
        'Tap Start Timer on the bench stopwatch to time 10 complete oscillations (t₁₀) cleanly through the equilibrium mark.',
        'Tap Record Trial to log L, t₁₀, T = t₁₀/10, and T² into your measurement table.',
        'Repeat for at least 5 different lengths (e.g. 0.40, 0.60, 0.80, 1.00, 1.20 m).',
        'Open Data & Graph to inspect your T² vs L line of best fit, computed g, and % error, then complete your Lab Report.',
      ],
      safetyAndAccuracyNotes: [
        'Keep the initial displacement angle below 15° so sin(θ) ≈ θ holds.',
        'Timing 10 or 20 oscillations reduces random human reaction-time error by 10×.',
        'Measure length L from the point of suspension to the centre of mass of the bob.',
      ],
      interactionHint:
          'Drag the brass bob sideways to release • Drag the clamp up/down to change length L • Tap the stopwatch directly on the bench.',
      controls: [
        LabControlSpec(
          key: 'length',
          label: 'String Length (L)',
          unit: 'm',
          min: 0.25,
          max: 1.45,
          initial: 0.80,
          divisions: 24,
          decimals: 2,
        ),
        LabControlSpec(
          key: 'mass',
          label: 'Bob Mass (m)',
          unit: 'kg',
          min: 0.05,
          max: 0.50,
          initial: 0.20,
          divisions: 9,
          decimals: 2,
        ),
        LabControlSpec(
          key: 'gravity',
          label: 'Gravity Field (g)',
          unit: 'm/s²',
          min: 1.62,
          max: 15.0,
          initial: 9.81,
          divisions: 67,
          decimals: 2,
        ),
      ],
      columns: [
        LabDataColumn(key: 'length', label: 'L', unit: 'm', decimals: 2),
        LabDataColumn(key: 'time10', label: 't₁₀', unit: 's', decimals: 2),
        LabDataColumn(key: 'period', label: 'T', unit: 's', decimals: 3),
        LabDataColumn(key: 'periodSq', label: 'T²', unit: 's²', decimals: 3),
      ],
      graphSpec: LabGraphSpec(
        title: 'T² against Pendulum Length L',
        xKey: 'length',
        yKey: 'periodSq',
        xLabel: 'Length L (m)',
        yLabel: 'Period Squared T² (s²)',
        derivedConstantName: 'Experimental g',
        derivedConstantUnit: 'm/s²',
        theoreticalConstant: 9.81,
        slopeFormulaId: 'pendulum_g',
      ),
      quiz: [
        LabQuizQuestion(
          question:
              'If you double the mass of the pendulum bob while keeping length L constant, how does the small-angle period T change?',
          options: [
            'It doubles',
            'It remains unchanged',
            'It increases by √2',
            'It halves',
          ],
          correctIndex: 1,
          explanation:
              'In T = 2π√(L/g), mass m cancels out because gravitational force and inertia are both proportional to m.',
        ),
        LabQuizQuestion(
          question:
              'A T² against L graph has gradient m = 4.02 s²/m. What is the experimental value of g?',
          options: ['4.02 m/s²', '9.82 m/s²', '1.56 m/s²', '19.6 m/s²'],
          correctIndex: 1,
          explanation:
              'Since slope m = 4π²/g, g = 4π² / 4.02 ≈ 39.478 / 4.02 ≈ 9.82 m/s².',
        ),
        LabQuizQuestion(
          question:
              'Why is the stopwatch started and stopped as the bob passes through the vertical equilibrium position?',
          options: [
            'The bob is moving slowest there',
            'The bob is moving fastest there, making transit timing sharpest',
            'Gravity is zero at the centre',
            'Air resistance is zero at the centre',
          ],
          correctIndex: 1,
          explanation:
              'At equilibrium speed is maximum, so the exact instant of crossing a fiducial mark is most precisely defined.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'phys_hooke',
      discipline: LabDiscipline.physics,
      difficulty: LabDifficulty.oLevel,
      title: "Hooke's Law & Spring Constant k",
      subtitle: 'Measure helical spring extension under hanging slotted masses',
      aim:
          'Verify Hooke\'s Law (F = k·e) for a helical steel spring and determine its spring constant k from the gradient of Force F against extension e.',
      equation: 'F = m · g = k · e',
      theory:
          'Within the elastic limit, the extension e of a helical spring is directly proportional to the applied tensile load F = mg. Plotting F (N) against e (m) yields a straight line whose gradient equals the spring constant k (N/m), and the area under the graph equals stored elastic potential energy ½ke².',
      apparatus: [
        'Retort stand & clamp',
        'Helical steel spring with optical pointer',
        'Vertical metre rule (cm scale)',
        'Slotted masses (50 g – 500 g)',
      ],
      procedure: [
        'Note the unloaded natural pointer reading L₀ = 20.0 cm on the vertical scale.',
        'Drag the mass hanger down or add slotted masses (50 g, 100 g, 200 g, 300 g, 400 g).',
        'Wait for the spring oscillation to settle and tap Record Trial.',
        'Inspect the Force F vs Extension e graph to determine k = slope (N/m).',
      ],
      safetyAndAccuracyNotes: [
        'Read the metre rule strictly at eye level to eliminate parallax error.',
        'Do not exceed the spring\'s elastic limit or it will permanently deform.',
      ],
      interactionHint:
          'Drag the weight hanger up/down on the bench to change load or use the Mass slider.',
      controls: [
        LabControlSpec(
          key: 'massG',
          label: 'Slotted Mass (m)',
          unit: 'g',
          min: 50,
          max: 500,
          initial: 150,
          divisions: 9,
          decimals: 0,
        ),
        LabControlSpec(
          key: 'springK',
          label: 'Spring Stiffness (k)',
          unit: 'N/m',
          min: 10,
          max: 50,
          initial: 25,
          divisions: 8,
          decimals: 1,
        ),
      ],
      columns: [
        LabDataColumn(key: 'massG', label: 'Mass', unit: 'g', decimals: 0),
        LabDataColumn(key: 'force', label: 'F', unit: 'N', decimals: 2),
        LabDataColumn(key: 'extCm', label: 'e', unit: 'cm', decimals: 2),
        LabDataColumn(key: 'extM', label: 'e', unit: 'm', decimals: 4),
      ],
      graphSpec: LabGraphSpec(
        title: 'Applied Force F against Extension e',
        xKey: 'extM',
        yKey: 'force',
        xLabel: 'Extension e (m)',
        yLabel: 'Force F (N)',
        derivedConstantName: 'Spring Constant k',
        derivedConstantUnit: 'N/m',
        theoreticalConstant: 25.0,
        slopeFormulaId: 'hooke_k',
      ),
      quiz: [
        LabQuizQuestion(
          question:
              'A 2.0 N load stretches a spring by 0.08 m within its elastic limit. What is its spring constant k?',
          options: ['0.16 N/m', '16 N/m', '25 N/m', '40 N/m'],
          correctIndex: 2,
          explanation: 'k = F / e = 2.0 / 0.08 = 25 N/m.',
        ),
        LabQuizQuestion(
          question: 'What physical quantity does the area under a Force-extension graph represent?',
          options: [
            'Spring constant',
            'Elastic potential energy stored',
            'Gravitational field strength',
            'Momentum',
          ],
          correctIndex: 1,
          explanation: 'Area of triangle = ½ × F × e = ½ke² = elastic potential energy.',
        ),
        LabQuizQuestion(
          question: 'What happens if a spring is stretched beyond its elastic limit?',
          options: [
            'k becomes infinite',
            'It fails to return to its original length when unloaded',
            'Extension becomes negative',
            'Mass decreases',
          ],
          correctIndex: 1,
          explanation: 'Beyond the elastic limit plastic deformation occurs permanently.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'phys_ohm',
      discipline: LabDiscipline.physics,
      difficulty: LabDifficulty.oLevel,
      title: "Ohm's Law & DC Circuit Bench",
      subtitle: 'Verify V = IR with live ammeter, voltmeter & rheostat',
      aim:
          'Measure current I and potential difference V across an ohmic resistor and determine resistance R from the gradient of V against I.',
      equation: 'V = I · R   |   P = V · I',
      theory:
          'Ohm\'s Law states that the current flowing through a metallic conductor at constant temperature is directly proportional to the potential difference across its ends. The gradient of a V–I graph equals the resistance R in ohms (Ω).',
      apparatus: [
        'Variable DC power supply (0 – 12 V)',
        'Digital Ammeter (series) & Voltmeter (parallel)',
        'Standard carbon-film resistor & indicator filament',
        'Interactive circuit knife switch',
      ],
      procedure: [
        'Tap the circuit switch on the bench to close the circuit.',
        'Set voltage V to 2.0 V, 4.0 V, 6.0 V, 8.0 V, 10.0 V and 12.0 V.',
        'Observe the moving electron drift speed and lamp glow, then tap Record Trial for each setting.',
        'Review the V vs I graph to confirm linearity and read R = slope.',
      ],
      safetyAndAccuracyNotes: [
        'Open the switch between readings so the resistor stays at constant temperature.',
        'Connect ammeters in series and voltmeters strictly in parallel.',
      ],
      interactionHint:
          'Tap the switch directly on the circuit bench to open/close current flow.',
      controls: [
        LabControlSpec(
          key: 'voltage',
          label: 'Supply Voltage (V)',
          unit: 'V',
          min: 1.0,
          max: 12.0,
          initial: 6.0,
          divisions: 22,
          decimals: 1,
        ),
        LabControlSpec(
          key: 'resistance',
          label: 'Resistor (R)',
          unit: 'Ω',
          min: 4.0,
          max: 40.0,
          initial: 10.0,
          divisions: 18,
          decimals: 1,
        ),
      ],
      columns: [
        LabDataColumn(key: 'current', label: 'I', unit: 'A', decimals: 3),
        LabDataColumn(key: 'voltage', label: 'V', unit: 'V', decimals: 2),
        LabDataColumn(key: 'power', label: 'P', unit: 'W', decimals: 2),
      ],
      graphSpec: LabGraphSpec(
        title: 'Potential Difference V against Current I',
        xKey: 'current',
        yKey: 'voltage',
        xLabel: 'Current I (A)',
        yLabel: 'Voltage V (V)',
        derivedConstantName: 'Resistance R',
        derivedConstantUnit: 'Ω',
        theoreticalConstant: 10.0,
        slopeFormulaId: 'ohm_r',
      ),
      quiz: [
        LabQuizQuestion(
          question: 'A 10 Ω resistor carries a current of 0.6 A. What is the potential difference across it?',
          options: ['0.06 V', '6.0 V', '16.7 V', '60 V'],
          correctIndex: 1,
          explanation: 'V = I × R = 0.6 A × 10 Ω = 6.0 V.',
        ),
        LabQuizQuestion(
          question: 'How must an ammeter be connected in a circuit?',
          options: [
            'In parallel with the resistor',
            'In series with the component',
            'Across the power switch only',
            'Without a power source',
          ],
          correctIndex: 1,
          explanation: 'An ammeter has very low resistance and must carry the full circuit current in series.',
        ),
        LabQuizQuestion(
          question: 'Why does a filament lamp deviate from Ohm\'s Law at high current?',
          options: [
            'Its length shrinks',
            'Its temperature rises sharply, increasing metallic resistance',
            'Voltage stops increasing',
            'Electrons reverse direction',
          ],
          correctIndex: 1,
          explanation: 'Heating increases lattice vibrations, impeding electron drift and raising R.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'phys_projectile',
      discipline: LabDiscipline.physics,
      difficulty: LabDifficulty.aLevel,
      isSyllabusPrescribed: false,
      title: 'Projectile Motion & Range Lab',
      subtitle: 'Launch parabolic trajectories and verify maximum range at 45°',
      aim:
          'Investigate how launch angle θ affects horizontal range R and maximum height H of a projectile under uniform gravity.',
      equation: 'R = (u² sin 2θ) / g   |   H = (u² sin²θ) / 2g',
      theory:
          'Neglecting air drag, horizontal velocity u·cos(θ) remains constant while vertical motion undergoes uniform downward acceleration g. Complementary angles (e.g. 30° and 60°) yield identical horizontal range, with maximum range achieved at θ = 45°.',
      apparatus: [
        'Spring-loaded angle launcher (10° – 80°)',
        'Digital photogate muzzle speedometer',
        'Horizontal landing metre scale & trajectory tracer',
      ],
      procedure: [
        'Drag the cannon barrel on the bench (or adjust Launch Angle) to 20°, 30°, 45°, 60° and 75°.',
        'Tap Launch to fire the steel sphere and trace its full parabolic path.',
        'Record each trial\'s Angle, Range R, Max Height H, and Flight Time.',
        'Inspect Range against Angle in Data & Graph to confirm the 45° peak.',
      ],
      safetyAndAccuracyNotes: [
        'Keep muzzle speed constant across trials when testing angle dependence.',
        'Compare ideal drag-free motion with air drag to observe trajectory asymmetry.',
      ],
      interactionHint:
          'Drag the launcher barrel up/down on the bench to aim • Tap Launch to fire.',
      controls: [
        LabControlSpec(
          key: 'angle',
          label: 'Launch Angle (θ)',
          unit: '°',
          min: 15,
          max: 80,
          initial: 45,
          divisions: 13,
          decimals: 0,
        ),
        LabControlSpec(
          key: 'speed',
          label: 'Initial Speed (u)',
          unit: 'm/s',
          min: 10,
          max: 35,
          initial: 22,
          divisions: 25,
          decimals: 1,
        ),
      ],
      columns: [
        LabDataColumn(key: 'angle', label: 'θ', unit: '°', decimals: 0),
        LabDataColumn(key: 'range', label: 'Range R', unit: 'm', decimals: 2),
        LabDataColumn(key: 'maxHeight', label: 'Hmax', unit: 'm', decimals: 2),
        LabDataColumn(key: 'time', label: 'Flight t', unit: 's', decimals: 2),
      ],
      graphSpec: LabGraphSpec(
        title: 'Horizontal Range R against Launch Angle θ',
        xKey: 'angle',
        yKey: 'range',
        xLabel: 'Launch Angle θ (°)',
        yLabel: 'Horizontal Range R (m)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Without air resistance, which launch angle gives maximum horizontal range on level ground?',
          options: ['30°', '45°', '60°', '75°'],
          correctIndex: 1,
          explanation: 'sin(2θ) reaches its maximum value of 1 when 2θ = 90°, i.e. θ = 45°.',
        ),
        LabQuizQuestion(
          question: 'At the very peak of a projectile\'s path, what is its vertical velocity?',
          options: ['Equal to u', 'Zero', 'Equal to -g', 'Maximum'],
          correctIndex: 1,
          explanation: 'Vertical velocity vy decreases to 0 m/s at maximum height before turning negative.',
        ),
        LabQuizQuestion(
          question: 'Which angle gives the exact same ideal horizontal range as 30°?',
          options: ['45°', '60°', '75°', '15°'],
          correctIndex: 1,
          explanation: 'Complementary angles (30° and 90° - 30° = 60°) have equal sin(2θ).',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'phys_lens',
      discipline: LabDiscipline.physics,
      difficulty: LabDifficulty.oLevel,
      title: 'Convex Lens & Focal Length',
      subtitle: 'Optical bench ray-tracing to verify 1/u + 1/v = 1/f',
      aim:
          'Determine the focal length f of a converging convex lens by tracing real images and plotting 1/v against 1/u.',
      equation: '1/u + 1/v = 1/f   |   m = -v/u',
      theory:
          'Parallel light rays entering a thin convex lens converge at principal focus F. For object distance u > f, a real inverted image forms at distance v on the opposite side. Plotting 1/v against 1/u produces a straight line of slope -1 and y-intercept 1/f.',
      apparatus: [
        'Illuminated object arrow (draggable along optical bench)',
        'Thin biconvex glass lens (f = 15 cm)',
        'Principal ray beam tracer & white viewing screen',
      ],
      procedure: [
        'Drag the illuminated object arrow along the optical bench to set u = 20, 25, 30, 40, 50 cm.',
        'Observe the three principal rays converging to form the sharp real image.',
        'Tap Record Trial at each position (keeping u > f for real images).',
        'Check the 1/v vs 1/u graph intercept to calculate experimental focal length f.',
      ],
      safetyAndAccuracyNotes: [
        'Record only real images (u > f) for the linear 1/v vs 1/u regression.',
        'Try dragging u < f to observe a magnified upright virtual image!',
      ],
      interactionHint: 'Drag the glowing object arrow left/right along the optical bench.',
      controls: [
        LabControlSpec(
          key: 'u',
          label: 'Object Distance (u)',
          unit: 'cm',
          min: 10,
          max: 55,
          initial: 30,
          divisions: 45,
          decimals: 1,
        ),
        LabControlSpec(
          key: 'f',
          label: 'Lens Focal Length (f)',
          unit: 'cm',
          min: 8,
          max: 22,
          initial: 15,
          divisions: 14,
          decimals: 1,
        ),
      ],
      columns: [
        LabDataColumn(key: 'u', label: 'u', unit: 'cm', decimals: 1),
        LabDataColumn(key: 'v', label: 'v', unit: 'cm', decimals: 1),
        LabDataColumn(key: 'invU', label: '1/u', unit: 'cm⁻¹', decimals: 4),
        LabDataColumn(key: 'invV', label: '1/v', unit: 'cm⁻¹', decimals: 4),
      ],
      graphSpec: LabGraphSpec(
        title: '1/v against 1/u (Thin Lens Equation)',
        xKey: 'invU',
        yKey: 'invV',
        xLabel: '1/u (cm⁻¹)',
        yLabel: '1/v (cm⁻¹)',
        derivedConstantName: 'Focal Length f',
        derivedConstantUnit: 'cm',
        theoreticalConstant: 15.0,
        slopeFormulaId: 'lens_f',
      ),
      quiz: [
        LabQuizQuestion(
          question: 'When an object is placed at u = 2f from a convex lens, where does the image form?',
          options: [
            'At f, diminished',
            'At 2f, real, inverted and same size',
            'At infinity',
            'Virtual and upright',
          ],
          correctIndex: 1,
          explanation: '1/v = 1/f - 1/(2f) = 1/(2f) ⇒ v = 2f, magnification m = -1.',
        ),
        LabQuizQuestion(
          question: 'What kind of image forms when u < f for a convex lens?',
          options: [
            'Real and inverted',
            'Virtual, upright and magnified',
            'Real and diminished',
            'No image forms',
          ],
          correctIndex: 1,
          explanation: 'This is the magnifying glass regime: rays diverge after the lens and trace back to a virtual upright image.',
        ),
        LabQuizQuestion(
          question: 'What is the theoretical slope of a graph of 1/v against 1/u?',
          options: ['+1', '-1', '+f', '1/f'],
          correctIndex: 1,
          explanation: 'Rearranging 1/v = -1/u + 1/f gives slope = -1 and y-intercept = 1/f.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'phys_snell',
      discipline: LabDiscipline.physics,
      difficulty: LabDifficulty.oLevel,
      title: "Snell's Law & Refraction Bench",
      subtitle: 'Laser ray box across air, water, glass & diamond interfaces',
      aim:
          'Verify Snell\'s Law of refraction (sin i / sin r = n) and determine the refractive index n of optical glass.',
      equation: 'n₁ sin(i) = n₂ sin(r)',
      theory:
          'When light crosses a boundary between media of different optical densities, its speed changes and the ray bends toward or away from the normal. Plotting sin(i) against sin(r) gives a straight line whose gradient is the refractive index n = n₂/n₁.',
      apparatus: [
        'Rotatable laser ray box (draggable angle 5° – 80°)',
        'Optical semicircular block (Water / Glass / Diamond)',
        'Circular 360° degree protractor',
      ],
      procedure: [
        'Drag the laser pointer around the upper arc to vary angle of incidence i (15°, 30°, 45°, 60°, 75°).',
        'Observe the bent refracted ray and partial reflection along the boundary.',
        'Record sin(i) and sin(r) for at least 5 angles.',
        'Open Data & Graph to find the refractive index n from the gradient of sin(i) vs sin(r).',
      ],
      safetyAndAccuracyNotes: [
        'Angles of incidence and refraction are ALWAYS measured from the normal line, not the surface.',
      ],
      interactionHint: 'Drag the laser emitter along the top semicircle to change angle of incidence.',
      controls: [
        LabControlSpec(
          key: 'angleI',
          label: 'Angle of Incidence (i)',
          unit: '°',
          min: 5,
          max: 80,
          initial: 40,
          divisions: 15,
          decimals: 0,
        ),
        LabControlSpec(
          key: 'n2',
          label: 'Lower Medium',
          min: 0,
          max: 2,
          initial: 1,
          divisions: 2,
          discreteLabels: ['Water (1.33)', 'Glass (1.50)', 'Diamond (2.42)'],
        ),
      ],
      columns: [
        LabDataColumn(key: 'angleI', label: 'i', unit: '°', decimals: 1),
        LabDataColumn(key: 'angleR', label: 'r', unit: '°', decimals: 1),
        LabDataColumn(key: 'sinI', label: 'sin i', decimals: 4),
        LabDataColumn(key: 'sinR', label: 'sin r', decimals: 4),
      ],
      graphSpec: LabGraphSpec(
        title: 'sin(i) against sin(r) — Refractive Index',
        xKey: 'sinR',
        yKey: 'sinI',
        xLabel: 'sin(r)',
        yLabel: 'sin(i)',
        derivedConstantName: 'Refractive Index n',
        derivedConstantUnit: '',
        theoreticalConstant: 1.50,
        slopeFormulaId: 'snell_n',
      ),
      quiz: [
        LabQuizQuestion(
          question: 'When light enters glass (n = 1.5) from air (n = 1.0) at 30°, it bends:',
          options: [
            'Away from the normal',
            'Towards the normal',
            'Straight without bending',
            'Back into air completely',
          ],
          correctIndex: 1,
          explanation: 'Entering an optically denser medium slows light down, bending the ray towards the normal.',
        ),
        LabQuizQuestion(
          question: 'For which condition can Total Internal Reflection occur?',
          options: [
            'Light travels from air into glass',
            'Light travels from a denser medium to a less dense medium with i > critical angle',
            'Angle of incidence equals 0°',
            'Refractive indices are equal',
          ],
          correctIndex: 1,
          explanation: 'TIR requires n₁ > n₂ and i > arcsin(n₂/n₁).',
        ),
        LabQuizQuestion(
          question: 'What happens to the frequency of light when it refracts into glass?',
          options: [
            'It increases by factor n',
            'It decreases by factor n',
            'It stays constant while wavelength decreases',
            'It becomes zero',
          ],
          correctIndex: 2,
          explanation: 'Frequency is fixed by the source; speed and wavelength decrease proportionally.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'phys_boyle',
      discipline: LabDiscipline.physics,
      difficulty: LabDifficulty.oLevel,
      title: "Boyle's Law & Gas Piston Lab",
      subtitle: 'Compress trapped kinetic gas molecules and verify P ∝ 1/V',
      aim:
          'Verify Boyle\'s Law by compressing a fixed mass of dry air at constant temperature and plotting Pressure P against 1/V.',
      equation: 'P · V = constant   (at constant T)',
      theory:
          'According to kinetic theory, reducing the volume V of a sealed cylinder increases the frequency of molecular collisions per unit area of the walls, raising pressure P inversely: P = k·(1/V).',
      apparatus: [
        'Graduated gas syringe with draggable airtight piston',
        'Bourdon / digital pressure gauge (kPa)',
        'Constant-temperature thermal bath (300 K)',
      ],
      procedure: [
        'Drag the syringe piston inward/outward to set volumes 15, 20, 30, 40, and 50 cm³.',
        'Watch the kinetic gas particle collision rate rise as volume shrinks.',
        'Record Pressure P and 1/V at each volume while keeping temperature constant.',
        'Inspect the P vs 1/V linear graph to verify PV = constant.',
      ],
      safetyAndAccuracyNotes: [
        'Compress slowly so the gas remains in thermal equilibrium (isothermal).',
      ],
      interactionHint: 'Drag the piston handle left/right on the cylinder to compress or expand the gas.',
      controls: [
        LabControlSpec(
          key: 'volume',
          label: 'Gas Volume (V)',
          unit: 'cm³',
          min: 12,
          max: 55,
          initial: 30,
          divisions: 43,
          decimals: 1,
        ),
        LabControlSpec(
          key: 'tempK',
          label: 'Temperature (T)',
          unit: 'K',
          min: 273,
          max: 373,
          initial: 300,
          divisions: 20,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'volume', label: 'V', unit: 'cm³', decimals: 1),
        LabDataColumn(key: 'invVolume', label: '1/V', unit: 'cm⁻³', decimals: 4),
        LabDataColumn(key: 'pressure', label: 'P', unit: 'kPa', decimals: 1),
        LabDataColumn(key: 'pv', label: 'P·V', unit: 'kPa·cm³', decimals: 0),
      ],
      graphSpec: LabGraphSpec(
        title: 'Gas Pressure P against Reciprocal Volume 1/V',
        xKey: 'invVolume',
        yKey: 'pressure',
        xLabel: '1/V (cm⁻³)',
        yLabel: 'Pressure P (kPa)',
        derivedConstantName: 'Boyle Constant PV',
        derivedConstantUnit: 'kPa·cm³',
        theoreticalConstant: 3000.0,
        slopeFormulaId: 'boyle_pv',
      ),
      quiz: [
        LabQuizQuestion(
          question: 'If the volume of a fixed mass of gas at constant temperature is halved, its pressure:',
          options: ['Halves', 'Doubles', 'Stays constant', 'Quadruples'],
          correctIndex: 1,
          explanation: 'P₁V₁ = P₂V₂ ⇒ halving V doubles P.',
        ),
        LabQuizQuestion(
          question: 'Why must the piston be moved slowly during a Boyle\'s Law experiment?',
          options: [
            'To let gas leak out',
            'To keep temperature constant by allowing heat exchange',
            'To increase the number of moles',
            'To reduce atmospheric pressure',
          ],
          correctIndex: 1,
          explanation: 'Rapid compression heats the gas (adiabatic), violating constant-T Boyle\'s Law.',
        ),
        LabQuizQuestion(
          question: 'What shape is a graph of Pressure P plotted against 1/V?',
          options: [
            'A hyperbola',
            'A straight line passing through the origin',
            'A horizontal line',
            'A parabola',
          ],
          correctIndex: 1,
          explanation: 'Since P = k(1/V), P is directly proportional to 1/V.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'phys_archimedes',
      discipline: LabDiscipline.physics,
      difficulty: LabDifficulty.foundation,
      title: "Archimedes' Principle & Buoyancy",
      subtitle: 'Lower solids into an overflow can & measure upthrust vs displaced fluid',
      aim:
          'Verify that upward buoyant force (upthrust) equals the weight of fluid displaced by a submerged body.',
      equation: 'U = W_air - W_apparent = ρ_fluid · V_displaced · g',
      theory:
          'When a solid is partially or completely immersed in a fluid, fluid pressure increases with depth, producing a net upward force (upthrust) equal to the weight of the displaced liquid.',
      apparatus: [
        'Spring balance (Newton meter)',
        'Solid test block (draggable vertically into water)',
        'Eureka overflow can & graduated measuring cylinder',
      ],
      procedure: [
        'Drag the hanging test block vertically downward into the overflow can.',
        'Watch the spring balance reading drop as water spills into the measuring cylinder.',
        'Record Displaced Volume and Upthrust at several immersion depths.',
        'Verify from the graph that Upthrust is directly proportional to displaced volume.',
      ],
      safetyAndAccuracyNotes: [
        'Ensure the block does not touch the bottom or sides of the Eureka can.',
      ],
      interactionHint: 'Drag the suspended metal block up/down into the water beaker.',
      controls: [
        LabControlSpec(
          key: 'immersion',
          label: 'Immersion Depth',
          unit: '%',
          min: 0,
          max: 100,
          initial: 50,
          divisions: 20,
          decimals: 0,
        ),
        LabControlSpec(
          key: 'blockVolume',
          label: 'Block Volume',
          unit: 'cm³',
          min: 30,
          max: 120,
          initial: 80,
          divisions: 9,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'displacedCm3', label: 'V_disp', unit: 'cm³', decimals: 1),
        LabDataColumn(key: 'weightAir', label: 'W_air', unit: 'N', decimals: 2),
        LabDataColumn(key: 'apparentWeight', label: 'W_app', unit: 'N', decimals: 2),
        LabDataColumn(key: 'upthrust', label: 'Upthrust', unit: 'N', decimals: 3),
      ],
      graphSpec: LabGraphSpec(
        title: 'Upthrust against Displaced Fluid Volume',
        xKey: 'displacedCm3',
        yKey: 'upthrust',
        xLabel: 'Displaced Volume (cm³)',
        yLabel: 'Upthrust (N)',
        derivedConstantName: 'Fluid Density ρ (scaled)',
        derivedConstantUnit: 'g/cm³',
        theoreticalConstant: 1.0,
        slopeFormulaId: 'archimedes_rho',
      ),
      quiz: [
        LabQuizQuestion(
          question: 'A stone weighs 5.0 N in air and 3.2 N completely submerged in water. What is the upthrust?',
          options: ['8.2 N', '1.8 N', '3.2 N', '5.0 N'],
          correctIndex: 1,
          explanation: 'Upthrust = Weight in air - Apparent weight = 5.0 - 3.2 = 1.8 N.',
        ),
        LabQuizQuestion(
          question: 'A solid object floats in water if its average density is:',
          options: [
            'Greater than water',
            'Less than water (1000 kg/m³)',
            'Equal to iron',
            'Independent of volume',
          ],
          correctIndex: 1,
          explanation: 'Objects less dense than the fluid displace their own weight before fully submerging.',
        ),
        LabQuizQuestion(
          question: 'Does upthrust on a fully submerged block depend on the material of the block?',
          options: [
            'Yes, heavier metals get more upthrust',
            'No, it depends only on displaced fluid volume and fluid density',
            'Only in salt water',
            'Only when moving',
          ],
          correctIndex: 1,
          explanation: 'U = ρ_fluid · V · g depends solely on displaced fluid volume and fluid density.',
        ),
      ],
    ),

    // =========================================================================
    // CHEMISTRY (6 Experiments)
    // =========================================================================
    LabExperimentSpec(
      id: 'chem_titration',
      discipline: LabDiscipline.chemistry,
      difficulty: LabDifficulty.oLevel,
      title: 'Acid-Base Titration & pH Curve',
      subtitle: 'Dispense NaOH from a burette into HCl with live indicator endpoint',
      aim:
          'Perform a volumetric acid-base titration of 25.0 cm³ HCl with standard NaOH, observe the indicator endpoint, and plot the sigmoidal pH titration curve.',
      equation: 'HCl(aq) + NaOH(aq) → NaCl(aq) + H₂O(l)   |   cₐVₐ = c_bV_b',
      theory:
          'As strong alkali (NaOH) is added from the burette into strong acid (HCl), [H⁺] decreases gradually until near the equivalence point (V = 25.0 mL), where a single drop shifts pH steeply from ~3 to ~11. Phenolphthalein flips sharply from colourless to pink across this vertical jump.',
      apparatus: [
        '50 cm³ graduated burette with interactive stopcock',
        '250 cm³ conical flask containing 25.0 cm³ HCl + indicator',
        'White porcelain tile & digital pH meter',
      ],
      procedure: [
        'Tap the burette stopcock on the bench (or Add +2 mL / +0.5 mL) to dispense NaOH into the conical flask.',
        'Record Volume and pH every 5 mL initially, then every 0.5 mL between 23 and 27 mL.',
        'Watch the exact drop where phenolphthalein turns permanent pale pink.',
        'Open Data & Graph to inspect your sigmoidal pH titration curve and verify the equivalence volume.',
      ],
      safetyAndAccuracyNotes: [
        'Swirl the conical flask continuously and add drop-by-drop near the endpoint.',
        'Read the bottom of the aqueous meniscus at eye level.',
      ],
      interactionHint:
          'Tap the burette stopcock directly on the bench to release NaOH drops into the flask.',
      controls: [
        LabControlSpec(
          key: 'volBase',
          label: 'NaOH Added (V)',
          unit: 'mL',
          min: 0,
          max: 45,
          initial: 0,
          divisions: 90,
          decimals: 1,
        ),
        LabControlSpec(
          key: 'indicator',
          label: 'Indicator',
          min: 0,
          max: 2,
          initial: 0,
          divisions: 2,
          discreteLabels: ['Phenolphthalein', 'Methyl Orange', 'Bromothymol Blue'],
        ),
      ],
      columns: [
        LabDataColumn(key: 'volBase', label: 'V(NaOH)', unit: 'mL', decimals: 1),
        LabDataColumn(key: 'pH', label: 'pH', decimals: 2),
        LabDataColumn(key: 'eqVol', label: 'V_eq', unit: 'mL', decimals: 1),
      ],
      graphSpec: LabGraphSpec(
        title: 'Titration Curve: pH against Volume of NaOH',
        xKey: 'volBase',
        yKey: 'pH',
        xLabel: 'Volume of NaOH Added (mL)',
        yLabel: 'Solution pH',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'What colour does phenolphthalein show in acidic HCl before the endpoint?',
          options: ['Bright pink', 'Colourless', 'Blue', 'Orange'],
          correctIndex: 1,
          explanation: 'Phenolphthalein is colourless below pH 8.2 and turns pink/magenta in alkaline solution.',
        ),
        LabQuizQuestion(
          question: '25.0 mL of HCl is exactly neutralized by 25.0 mL of 0.10 M NaOH. What is [HCl]?',
          options: ['0.05 M', '0.10 M', '0.20 M', '0.25 M'],
          correctIndex: 1,
          explanation: '1:1 stoichiometry ⇒ cₐ = (0.10 × 25.0) / 25.0 = 0.10 M.',
        ),
        LabQuizQuestion(
          question: 'What is the exact pH at the equivalence point of a strong acid + strong base titration?',
          options: ['3.0', '7.0', '9.5', '12.0'],
          correctIndex: 1,
          explanation: 'Neutral NaCl + H₂O forms, giving pH = 7.0 at 25 °C.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'chem_flame_test',
      discipline: LabDiscipline.chemistry,
      difficulty: LabDifficulty.oLevel,
      title: 'Flame Test & Emission Spectra',
      subtitle: 'Identify metal cations by characteristic Bunsen flame colours',
      aim:
          'Identify metallic cations (Na⁺, K⁺, Cu²⁺, Ca²⁺, Li⁺, Ba²⁺) from their atomic emission flame colours and relate emission wavelength λ to photon energy E = hc/λ.',
      equation: 'E = h · c / λ',
      theory:
          'Thermal energy in the roaring non-luminous Bunsen flame excites outer-shell electrons to higher energy levels. As they fall back to ground states, they emit photons of discrete wavelengths characteristic of each metal ion.',
      apparatus: [
        'Bunsen burner (roaring blue non-luminous flame)',
        'Clean nichrome wire loop (draggable into flame)',
        '6 solid chloride salt samples (NaCl, KCl, CuCl₂, CaCl₂, LiCl, BaCl₂)',
      ],
      procedure: [
        'Select a metal salt sample below, then drag the nichrome wire loop directly into the hottest blue zone of the Bunsen flame.',
        'Observe the emitted flame colour and live wavelength spectrum (nm).',
        'Record each metal\'s wavelength and photon energy (eV) into your table.',
        'Compare how shorter wavelengths (like K⁺ lilac) carry higher photon energy than crimson Li⁺.',
      ],
      safetyAndAccuracyNotes: [
        'Clean the nichrome wire in concentrated HCl between tests to prevent Na⁺ yellow contamination.',
      ],
      interactionHint: 'Drag the nichrome wire loop into the Bunsen flame to excite the sample.',
      controls: [
        LabControlSpec(
          key: 'sample',
          label: 'Metal Salt Sample',
          min: 0,
          max: 5,
          initial: 0,
          divisions: 5,
          discreteLabels: ['NaCl', 'KCl', 'CuCl₂', 'CaCl₂', 'LiCl', 'BaCl₂'],
        ),
      ],
      columns: [
        LabDataColumn(key: 'sampleIdx', label: 'Salt #', decimals: 0),
        LabDataColumn(key: 'wavelength', label: 'λ', unit: 'nm', decimals: 1),
        LabDataColumn(key: 'energyEv', label: 'Energy', unit: 'eV', decimals: 2),
      ],
      graphSpec: LabGraphSpec(
        title: 'Photon Energy E against Emission Wavelength λ',
        xKey: 'wavelength',
        yKey: 'energyEv',
        xLabel: 'Wavelength λ (nm)',
        yLabel: 'Photon Energy E (eV)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Which metal ion produces a characteristic lilac (violet) flame colour?',
          options: ['Sodium (Na⁺)', 'Potassium (K⁺)', 'Copper(II) (Cu²⁺)', 'Calcium (Ca²⁺)'],
          correctIndex: 1,
          explanation: 'Potassium ions emit a lilac/violet flame (404.4 nm).',
        ),
        LabQuizQuestion(
          question: 'Which flame colour indicates Copper(II) ions (Cu²⁺)?',
          options: ['Golden yellow', 'Blue-green', 'Brick red', 'Colourless'],
          correctIndex: 1,
          explanation: 'Cu²⁺ salts produce a striking blue-green flame (~510 nm).',
        ),
        LabQuizQuestion(
          question: 'Why must the Bunsen burner air hole be open (blue flame) during flame tests?',
          options: [
            'To cool the wire',
            'So a luminous yellow soot flame does not mask the cation colour',
            'To create carbon dioxide',
            'To melt the nichrome loop',
          ],
          correctIndex: 1,
          explanation: 'A non-luminous blue flame is hotter and does not obscure subtle flame tints.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'chem_rates',
      discipline: LabDiscipline.chemistry,
      difficulty: LabDifficulty.oLevel,
      title: 'Reaction Rates & Collision Theory',
      subtitle: 'Measure CO₂ gas syringe evolution from CaCO₃ + HCl',
      aim:
          'Investigate how temperature, acid concentration, and marble-chip surface area control the rate of CO₂ production.',
      equation: 'CaCO₃(s) + 2HCl(aq) → CaCl₂(aq) + H₂O(l) + CO₂(g)',
      theory:
          'According to Collision Theory, reactions proceed faster when reactant particles collide more frequently and with kinetic energy greater than or equal to the activation energy Ea. Increasing temperature roughly doubles rate per 10 °C rise.',
      apparatus: [
        'Conical reaction flask with marble chips (CaCO₃) + HCl',
        'Graduated 60 cm³ gas syringe',
        'Thermostatic heater & digital timer',
      ],
      procedure: [
        'Choose Temperature (e.g. 20, 30, 40, 50 °C) and HCl concentration.',
        'Tap Start Reaction to drop marble chips into the acid and watch CO₂ push the gas syringe plunger.',
        'Tap Record Trial to log initial rate against temperature.',
        'Plot Initial Rate vs Temperature to confirm exponential Arrhenius acceleration.',
      ],
      safetyAndAccuracyNotes: [
        'Always wear goggles when handling hydrochloric acid.',
      ],
      interactionHint: 'Tap the flask on the bench (or Start Reaction) to run/pause gas evolution.',
      controls: [
        LabControlSpec(
          key: 'tempC',
          label: 'Temperature (T)',
          unit: '°C',
          min: 15,
          max: 60,
          initial: 25,
          divisions: 9,
          decimals: 0,
        ),
        LabControlSpec(
          key: 'conc',
          label: '[HCl] Conc.',
          unit: 'M',
          min: 0.5,
          max: 2.5,
          initial: 1.0,
          divisions: 8,
          decimals: 2,
        ),
        LabControlSpec(
          key: 'surface',
          label: 'Marble Size',
          min: 0,
          max: 2,
          initial: 1,
          divisions: 2,
          discreteLabels: ['Large Chips', 'Small Chips', 'Fine Powder'],
        ),
      ],
      columns: [
        LabDataColumn(key: 'tempC', label: 'T', unit: '°C', decimals: 0),
        LabDataColumn(key: 'conc', label: '[HCl]', unit: 'M', decimals: 2),
        LabDataColumn(key: 'gasVol', label: 'CO₂', unit: 'cm³', decimals: 1),
        LabDataColumn(key: 'initRate', label: 'Rate', unit: 'cm³/s', decimals: 2),
      ],
      graphSpec: LabGraphSpec(
        title: 'Initial Reaction Rate against Temperature',
        xKey: 'tempC',
        yKey: 'initRate',
        xLabel: 'Temperature (°C)',
        yLabel: 'Initial Rate (cm³/s)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Why does powdered CaCO₃ react faster than large marble chips of equal mass?',
          options: [
            'Powder has higher temperature',
            'Greater surface area exposes more particles to frequent acid collisions',
            'Powder changes the activation energy',
            'Powder produces double the total CO₂',
          ],
          correctIndex: 1,
          explanation: 'Larger exposed surface area increases collision frequency per second without changing final yield.',
        ),
        LabQuizQuestion(
          question: 'What happens to the final total volume of CO₂ when temperature increases (same moles of reactants)?',
          options: [
            'It doubles',
            'It stays the same, only reached sooner',
            'It halves',
            'It drops to zero',
          ],
          correctIndex: 1,
          explanation: 'Limiting reagent moles determine total yield; temperature only accelerates reaching completion.',
        ),
        LabQuizQuestion(
          question: 'Increasing temperature increases rate primarily because:',
          options: [
            'A far higher fraction of collisions exceed activation energy Ea',
            'Molecules become heavier',
            'Concentration increases',
            'Volume disappears',
          ],
          correctIndex: 0,
          explanation: 'Raising T shifts the Maxwell-Boltzmann distribution so many more collisions exceed Ea.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'chem_electrolysis',
      discipline: LabDiscipline.chemistry,
      difficulty: LabDifficulty.aLevel,
      title: "Electrolysis & Faraday's Law",
      subtitle: 'Copper electroplating in CuSO₄(aq) with live ion migration',
      aim:
          'Verify Faraday\'s First Law of Electrolysis (m ∝ Q = It) by measuring copper mass deposited on the cathode against electric charge passed.',
      equation: 'Cu²⁺ + 2e⁻ → Cu(s)   |   m = (M · I · t) / (n · F)',
      theory:
          'When DC current flows through aqueous copper(II) sulfate using copper electrodes, Cu²⁺ cations migrate to the cathode and gain electrons to plate solid copper. Deposited mass is strictly proportional to total charge Q = I·t.',
      apparatus: [
        'Electrolytic cell with aqueous CuSO₄',
        'Pure copper anode (+) and cathode (−)',
        'Variable DC supply & ammeter',
      ],
      procedure: [
        'Set current I (0.5 A – 2.5 A) and duration (5 – 25 min).',
        'Watch blue Cu²⁺ ions migrate toward the cathode and copper plating thicken.',
        'Record Charge Q (C) and Deposited Mass (mg) across 5 trials.',
        'Verify linearity on the Mass vs Charge graph.',
      ],
      safetyAndAccuracyNotes: [
        'Dry and weigh the cathode carefully before and after plating in physical labs.',
      ],
      interactionHint: 'Tap the DC power switch on the cell to start/stop ion migration.',
      controls: [
        LabControlSpec(
          key: 'current',
          label: 'Current (I)',
          unit: 'A',
          min: 0.4,
          max: 3.0,
          initial: 1.0,
          divisions: 13,
          decimals: 1,
        ),
        LabControlSpec(
          key: 'duration',
          label: 'Duration (t)',
          unit: 'min',
          min: 2,
          max: 25,
          initial: 10,
          divisions: 23,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'current', label: 'I', unit: 'A', decimals: 1),
        LabDataColumn(key: 'charge', label: 'Q', unit: 'C', decimals: 0),
        LabDataColumn(key: 'massMg', label: 'm(Cu)', unit: 'mg', decimals: 1),
      ],
      graphSpec: LabGraphSpec(
        title: 'Deposited Copper Mass against Electric Charge Q',
        xKey: 'charge',
        yKey: 'massMg',
        xLabel: 'Charge Q (C)',
        yLabel: 'Mass of Copper (mg)',
        derivedConstantName: 'Electrochemical Equiv. Z',
        derivedConstantUnit: 'mg/C',
        theoreticalConstant: 0.3293,
        slopeFormulaId: 'faraday_z',
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Which electrode gains mass during electrolysis of CuSO₄(aq) with copper electrodes?',
          options: ['The anode (+)', 'The cathode (−)', 'Neither', 'Both equally'],
          correctIndex: 1,
          explanation: 'Cu²⁺ ions are reduced at the negative cathode: Cu²⁺ + 2e⁻ → Cu(s).',
        ),
        LabQuizQuestion(
          question: 'What is the value of 1 Faraday (charge of 1 mole of electrons)?',
          options: ['9,650 C/mol', '96,485 C/mol', '6.02 × 10²³ C/mol', '1.6 × 10⁻¹⁹ C/mol'],
          correctIndex: 1,
          explanation: 'F = N_A × e ≈ 96,485 C/mol.',
        ),
        LabQuizQuestion(
          question: 'If current is doubled for the same duration, deposited mass of copper:',
          options: ['Halves', 'Doubles', 'Quadruples', 'Remains unchanged'],
          correctIndex: 1,
          explanation: 'By Faraday\'s First Law, m = ZIt, so doubling I doubles m.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'chem_calorimetry',
      discipline: LabDiscipline.chemistry,
      difficulty: LabDifficulty.aLevel,
      title: 'Thermochemistry & Calorimetry',
      subtitle: 'Measure exothermic & endothermic enthalpy change ΔH = -mcΔT/n',
      aim:
          'Determine molar enthalpy of neutralization (HCl + NaOH) and dissolution (NH₄NO₃) using an insulated polystyrene calorimeter.',
      equation: 'q = m · c · ΔT   |   ΔH = -q / n',
      theory:
          'An exothermic reaction releases heat into the surrounding aqueous solution, raising its temperature (ΔT > 0, ΔH < 0). An endothermic dissolution absorbs thermal energy from water, cooling the solution (ΔT < 0, ΔH > 0).',
      apparatus: [
        'Insulated polystyrene cup calorimeter with lid & stirrer',
        'Digital thermometer (±0.1 °C)',
        'Measured aqueous reagents (HCl/NaOH or NH₄NO₃)',
      ],
      procedure: [
        'Select Exothermic Neutralization or Endothermic NH₄NO₃ Dissolution.',
        'Vary moles of limiting reagent (0.02 – 0.12 mol) in 100 g water.',
        'Watch the thermometer mercury rise or fall and record ΔT and Heat q (kJ).',
        'Plot ΔT against moles n to verify proportionality.',
      ],
      safetyAndAccuracyNotes: [
        'Polystyrene reduces heat loss to the room compared with a glass beaker.',
      ],
      interactionHint: 'Adjust reagent moles or switch reaction type to watch the live thermometer.',
      controls: [
        LabControlSpec(
          key: 'moles',
          label: 'Reagent Moles (n)',
          unit: 'mol',
          min: 0.02,
          max: 0.14,
          initial: 0.05,
          divisions: 12,
          decimals: 2,
        ),
        LabControlSpec(
          key: 'reaction',
          label: 'Reaction',
          min: 0,
          max: 1,
          initial: 0,
          divisions: 1,
          discreteLabels: ['HCl + NaOH (Exo)', 'NH₄NO₃ + H₂O (Endo)'],
        ),
      ],
      columns: [
        LabDataColumn(key: 'moles', label: 'n', unit: 'mol', decimals: 2),
        LabDataColumn(key: 'deltaT', label: 'ΔT', unit: '°C', decimals: 2),
        LabDataColumn(key: 'finalT', label: 'T_final', unit: '°C', decimals: 1),
        LabDataColumn(key: 'heatKj', label: 'q', unit: 'kJ', decimals: 2),
      ],
      graphSpec: LabGraphSpec(
        title: 'Temperature Change ΔT against Moles Reacted',
        xKey: 'moles',
        yKey: 'deltaT',
        xLabel: 'Moles Reacted (mol)',
        yLabel: 'Temperature Change ΔT (°C)',
      ),
      quiz: [
        LabQuizQuestion(
          question: 'An exothermic reaction has:',
          options: ['ΔH > 0 and cooling', 'ΔH < 0 and temperature rise', 'ΔH = 0', 'No bond breaking'],
          correctIndex: 1,
          explanation: 'Exothermic reactions release energy to surroundings, so ΔH is negative and solution T rises.',
        ),
        LabQuizQuestion(
          question: 'What is the approximate specific heat capacity c of dilute aqueous solutions?',
          options: ['1.00 J/(g·°C)', '4.18 J/(g·°C)', '9.81 J/(g·°C)', '41.8 J/(g·°C)'],
          correctIndex: 1,
          explanation: 'Dilute aqueous solutions are approximated by pure water: c ≈ 4.184 J/(g·°C).',
        ),
        LabQuizQuestion(
          question: 'Why is a polystyrene cup preferred over a glass beaker for calorimetry?',
          options: [
            'It is heavier',
            'It is a thermal insulator that minimizes heat loss',
            'It reacts with acids',
            'It conducts heat rapidly',
          ],
          correctIndex: 1,
          explanation: 'Polystyrene foam has very low thermal conductivity and low heat capacity.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'chem_ph_dilution',
      discipline: LabDiscipline.chemistry,
      difficulty: LabDifficulty.foundation,
      title: 'pH Scale & Serial Dilution Lab',
      subtitle: 'Universal indicator colour transitions across 10× serial dilutions',
      aim:
          'Explore how tenfold serial dilution shifts the pH of strong acids and alkalis toward pH 7 while observing universal indicator colours.',
      equation: 'pH = -log₁₀[H⁺]',
      theory:
          'Because the pH scale is logarithmic (base 10), diluting a strong acid by a factor of 10 reduces [H⁺] tenfold and increases its pH by exactly +1.0 unit (approaching 7.0 as water auto-ionization dominates).',
      apparatus: [
        'Rack of 5 serial-dilution test tubes',
        'Universal indicator dropper & colour chart',
        'Digital pH probe',
      ],
      procedure: [
        'Set starting solution pH (e.g. pH 1.0 strong acid or pH 13.0 strong alkali).',
        'Increase dilution factor (1×, 10×, 100×, 1000×) and watch the test tube colour shift along the universal indicator spectrum.',
        'Record log₁₀(Dilution) and pH to confirm the linear ±1 pH per decade rule.',
      ],
      safetyAndAccuracyNotes: [
        'Always add concentrated acid to water — never water to concentrated acid.',
      ],
      interactionHint: 'Tap any test tube on the rack or slide Dilution Factor to observe pH shifts.',
      controls: [
        LabControlSpec(
          key: 'initPh',
          label: 'Initial pH',
          min: 1.0,
          max: 13.0,
          initial: 2.0,
          divisions: 24,
          decimals: 1,
        ),
        LabControlSpec(
          key: 'logDil',
          label: 'Serial Dilution',
          min: 0,
          max: 3,
          initial: 0,
          divisions: 3,
          discreteLabels: ['1× (Original)', '10×', '100×', '1000×'],
        ),
      ],
      columns: [
        LabDataColumn(key: 'dilution', label: 'Dilution', unit: '×', decimals: 0),
        LabDataColumn(key: 'logDilution', label: 'log₁₀(D)', decimals: 1),
        LabDataColumn(key: 'pH', label: 'pH', decimals: 2),
      ],
      graphSpec: LabGraphSpec(
        title: 'Solution pH against log₁₀(Dilution Factor)',
        xKey: 'logDilution',
        yKey: 'pH',
        xLabel: 'log₁₀(Dilution Factor)',
        yLabel: 'Measured pH',
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Diluting a strong acid of pH 2.0 by a factor of 10 gives a new pH of:',
          options: ['1.0', '3.0', '7.0', '20.0'],
          correctIndex: 1,
          explanation: 'Reducing [H⁺] by 10× raises pH by +1 unit: 2.0 → 3.0.',
        ),
        LabQuizQuestion(
          question: 'What colour does Universal Indicator show in a neutral (pH 7) solution?',
          options: ['Red', 'Green', 'Violet', 'Yellow'],
          correctIndex: 1,
          explanation: 'Universal indicator is green at neutral pH 7.',
        ),
        LabQuizQuestion(
          question: 'Can diluting a strong acid with pure water ever make it alkaline (pH > 7)?',
          options: [
            'Yes, after 1000× dilution',
            'No, pH approaches 7.0 asymptotically but stays acidic',
            'Yes, at high temperature',
            'Only for HCl',
          ],
          correctIndex: 1,
          explanation: 'Pure water contributes 10⁻⁷ M H⁺ and OH⁻, so acid dilution approaches pH 7 without crossing it.',
        ),
      ],
    ),

    // =========================================================================
    // BIOLOGY (5 Experiments)
    // =========================================================================
    LabExperimentSpec(
      id: 'bio_microscope',
      discipline: LabDiscipline.biology,
      difficulty: LabDifficulty.oLevel,
      title: 'Compound Light Microscope Lab',
      subtitle: 'Focus real cellular specimens across 40×–1000× with draggable stage',
      aim:
          'Operate a virtual compound microscope to focus plant and animal cells at multiple magnifications and relate magnification to Field of View diameter.',
      equation: 'Total Magnification = Ocular (10×) × Objective   |   M = Image / Actual',
      theory:
          'As objective power increases (4× → 10× → 40× → 100×), total magnification multiplies while the circular Field of View (FOV) diameter shrinks inversely and depth of field narrows, demanding careful fine-focus adjustment.',
      apparatus: [
        'Compound light microscope (10× eyepiece; 4×, 10×, 40×, 100× objectives)',
        'Mechanical X-Y draggable slide stage',
        '4 prepared slides: Onion, Human Cheek, Elodea, Blood Smear',
      ],
      procedure: [
        'Select a prepared biological slide and start on Low Power (4× objective = 40× total).',
        'Drag directly inside the circular eyepiece viewport to pan the slide stage.',
        'Adjust Focus Knob until the optical blur disappears and cellular organelles become crisp.',
        'Switch through 4×, 10×, 40×, 100× objectives and record Magnification vs Field of View (µm).',
      ],
      safetyAndAccuracyNotes: [
        'Always locate specimens on low power first before rotating to high power.',
      ],
      interactionHint: 'Drag inside the circular eyepiece to pan the glass slide • Adjust Focus until crisp.',
      controls: [
        LabControlSpec(
          key: 'specimen',
          label: 'Prepared Slide',
          min: 0,
          max: 3,
          initial: 0,
          divisions: 3,
          discreteLabels: ['Onion Cell', 'Cheek Cell', 'Elodea Leaf', 'Blood Smear'],
        ),
        LabControlSpec(
          key: 'objective',
          label: 'Objective Lens',
          min: 0,
          max: 3,
          initial: 1,
          divisions: 3,
          discreteLabels: ['4× (40×)', '10× (100×)', '40× (400×)', '100× (1000×)'],
        ),
        LabControlSpec(
          key: 'focus',
          label: 'Focus Knob',
          unit: '%',
          min: 0,
          max: 100,
          initial: 50,
          divisions: 100,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'magnification', label: 'Mag', unit: '×', decimals: 0),
        LabDataColumn(key: 'fovUm', label: 'FOV', unit: 'µm', decimals: 0),
        LabDataColumn(key: 'cellUm', label: 'Cell Size', unit: 'µm', decimals: 1),
        LabDataColumn(key: 'sharpness', label: 'Focus', unit: '%', decimals: 0),
      ],
      graphSpec: LabGraphSpec(
        title: 'Field of View (µm) against Total Magnification',
        xKey: 'magnification',
        yKey: 'fovUm',
        xLabel: 'Total Magnification (×)',
        yLabel: 'Field of View (µm)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Using a 10× eyepiece and a 40× objective lens, what is the total magnification?',
          options: ['50×', '400×', '4×', '4000×'],
          correctIndex: 1,
          explanation: 'Total magnification = 10 × 40 = 400×.',
        ),
        LabQuizQuestion(
          question: 'Which structure is visible in Elodea leaf cells but NOT in onion epidermis or cheek cells?',
          options: ['Nucleus', 'Cell membrane', 'Green chloroplasts', 'Cytoplasm'],
          correctIndex: 2,
          explanation: 'Elodea leaves perform photosynthesis and contain abundant green chloroplasts.',
        ),
        LabQuizQuestion(
          question: 'When switching from 10× to 40× objective, the Field of View diameter:',
          options: ['Increases 4×', 'Decreases to one-quarter', 'Stays identical', 'Doubles'],
          correctIndex: 1,
          explanation: 'FOV is inversely proportional to magnification.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'bio_osmosis',
      discipline: LabDiscipline.biology,
      difficulty: LabDifficulty.oLevel,
      title: 'Osmosis & Plasmolysis Lab',
      subtitle: 'Observe vacuole turgor & find isotonic sucrose molarity in plant cells',
      aim:
          'Measure percentage mass change of potato tissue across sucrose solutions (0.0 – 1.0 M) to determine the isotonic internal solute concentration.',
      equation: '% Change = ((m_final - m_initial) / m_initial) × 100',
      theory:
          'Water moves by osmosis across a partially permeable membrane from higher water potential (dilute/hypotonic) to lower water potential (concentrated/hypertonic). Where percentage mass change crosses 0%, external sucrose concentration equals the tissue\'s internal water potential.',
      apparatus: [
        'Plant cell turgor chamber & potato cylinder strips',
        'Sucrose solutions (0.0 M to 1.0 M)',
        'Electronic balance (±0.01 g)',
      ],
      procedure: [
        'Test sucrose molarities 0.0, 0.2, 0.4, 0.6, 0.8 and 1.0 M.',
        'Watch the plant vacuole swell (turgid) in pure water and pull away from the cell wall (plasmolysis) in concentrated sucrose.',
        'Record % Mass Change at each molarity.',
        'Find where the curve crosses 0% mass change (isotonic point ≈ 0.38 M).',
      ],
      safetyAndAccuracyNotes: [
        'Blot potato strips gently on filter paper before weighing to remove surface liquid.',
      ],
      interactionHint: 'Adjust Sucrose Molarity to observe real-time vacuole swelling or plasmolysis.',
      controls: [
        LabControlSpec(
          key: 'molarity',
          label: 'Sucrose Molarity',
          unit: 'M',
          min: 0.0,
          max: 1.0,
          initial: 0.0,
          divisions: 20,
          decimals: 2,
        ),
      ],
      columns: [
        LabDataColumn(key: 'molarity', label: '[Sucrose]', unit: 'M', decimals: 2),
        LabDataColumn(key: 'initialG', label: 'm₀', unit: 'g', decimals: 2),
        LabDataColumn(key: 'finalG', label: 'm₁', unit: 'g', decimals: 2),
        LabDataColumn(key: 'pctChange', label: '% Δm', unit: '%', decimals: 1),
      ],
      graphSpec: LabGraphSpec(
        title: '% Mass Change against Sucrose Molarity',
        xKey: 'molarity',
        yKey: 'pctChange',
        xLabel: 'Sucrose Concentration (M)',
        yLabel: 'Mass Change (%)',
      ),
      quiz: [
        LabQuizQuestion(
          question: 'In a strongly hypertonic sucrose solution (1.0 M), a plant cell loses water and becomes:',
          options: ['Turgid', 'Plasmolysed', 'Lysed (burst)', 'Isotonic'],
          correctIndex: 1,
          explanation: 'Water leaves the vacuole by osmosis, causing the plasma membrane to pull away from the cell wall.',
        ),
        LabQuizQuestion(
          question: 'Why do plant cells NOT burst in pure distilled water (0.0 M)?',
          options: [
            'They have no membrane',
            'The rigid cellulose cell wall resists expansion, creating turgor pressure',
            'Water cannot enter',
            'Chloroplasts pump water out',
          ],
          correctIndex: 1,
          explanation: 'The cellulose wall exerts inward wall pressure once fully turgid.',
        ),
        LabQuizQuestion(
          question: 'At the isotonic concentration, net water movement across the membrane is:',
          options: ['Rapidly inward', 'Rapidly outward', 'Zero (dynamic equilibrium)', 'Stopped permanently'],
          correctIndex: 2,
          explanation: 'Water enters and leaves at equal rates, so percentage mass change is 0%.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'bio_photosynthesis',
      discipline: LabDiscipline.biology,
      difficulty: LabDifficulty.oLevel,
      title: 'Photosynthesis & Limiting Factors',
      subtitle: 'Drag lamp distance on Elodea pondweed & count O₂ bubbles/min',
      aim:
          'Investigate how light intensity (I ∝ 1/d²), CO₂ concentration, and temperature affect the rate of oxygen production in aquatic Elodea pondweed.',
      equation: '6CO₂ + 6H₂O —(light)→ C₆H₁₂O₆ + 6O₂   |   I ∝ 1/d²',
      theory:
          'As the lamp moves closer to Elodea, light intensity rises inversely with distance squared, accelerating oxygen bubble evolution until either CO₂ availability or enzymatic temperature becomes the limiting factor.',
      apparatus: [
        'Elodea pondweed sprig inverted in NaHCO₃ water beaker',
        'Movable bench lamp (draggable 10 – 80 cm)',
        'Live oxygen bubble stream counter',
      ],
      procedure: [
        'Drag the lamp horizontally along the ruler to distances 15, 25, 35, 50, and 70 cm.',
        'Observe the live rising oxygen bubble stream rate change immediately.',
        'Record Light Intensity and Bubbles/min at each distance.',
        'Inspect the saturation curve in Data & Graph.',
      ],
      safetyAndAccuracyNotes: [
        'Use an LED lamp or heat shield so lamp heat does not confound light intensity.',
      ],
      interactionHint: 'Drag the glowing lamp left/right on the bench to vary light intensity.',
      controls: [
        LabControlSpec(
          key: 'distance',
          label: 'Lamp Distance (d)',
          unit: 'cm',
          min: 10,
          max: 80,
          initial: 20,
          divisions: 14,
          decimals: 0,
        ),
        LabControlSpec(
          key: 'co2',
          label: 'NaHCO₃ (CO₂)',
          unit: '%',
          min: 0.02,
          max: 0.40,
          initial: 0.15,
          divisions: 19,
          decimals: 2,
        ),
      ],
      columns: [
        LabDataColumn(key: 'distance', label: 'd', unit: 'cm', decimals: 0),
        LabDataColumn(key: 'intensity', label: '1000/d²', decimals: 2),
        LabDataColumn(key: 'bubbles', label: 'O₂ Rate', unit: '/min', decimals: 1),
      ],
      graphSpec: LabGraphSpec(
        title: 'Oxygen Bubble Rate against Light Intensity',
        xKey: 'intensity',
        yKey: 'bubbles',
        xLabel: 'Relative Light Intensity (1000/d²)',
        yLabel: 'O₂ Bubbles per Minute',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Which gas forms the bubbles released by Elodea in bright light?',
          options: ['Carbon dioxide', 'Oxygen', 'Nitrogen', 'Hydrogen'],
          correctIndex: 1,
          explanation: 'Photolysis of water releases O₂ gas during light-dependent photosynthesis.',
        ),
        LabQuizQuestion(
          question: 'Why is sodium hydrogencarbonate (NaHCO₃) added to the water?',
          options: [
            'To cool the water',
            'To supply dissolved carbon dioxide',
            'To stain chloroplasts',
            'To kill bacteria',
          ],
          correctIndex: 1,
          explanation: 'NaHCO₃ dissociates in water to provide abundant dissolved CO₂.',
        ),
        LabQuizQuestion(
          question: 'When the rate graph flattens at high light intensity, what has happened?',
          options: [
            'Chlorophyll was destroyed immediately',
            'Another factor (CO₂ or temperature) has become the limiting factor',
            'Photosynthesis stopped',
            'Light intensity became zero',
          ],
          correctIndex: 1,
          explanation: 'By Blackman\'s Law of Limiting Factors, once light is abundant, CO₂ or enzyme rate caps the plateau.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'bio_enzyme',
      discipline: LabDiscipline.biology,
      difficulty: LabDifficulty.aLevel,
      title: 'Enzyme Kinetics & Denaturation',
      subtitle: 'Test amylase starch digestion across temperature & pH',
      aim:
          'Determine the optimum temperature and pH of salivary amylase and observe irreversible active-site denaturation at high temperatures.',
      equation: 'Starch + H₂O —(amylase)→ Maltose',
      theory:
          'Enzyme activity increases with temperature up to the optimum (~37 °C) due to greater kinetic energy and enzyme-substrate collisions. Above ~45 °C, hydrogen bonds maintaining tertiary structure break, distorting the active site (denaturation).',
      apparatus: [
        'Thermostatic water bath (5 – 75 °C)',
        'Spotting tile with iodine-potassium iodide drops',
        'Buffer solutions (pH 2 – 12) & starch-amylase mixture',
      ],
      procedure: [
        'Keep pH at 7.0 and vary Temperature (10, 20, 30, 37, 45, 55, 65 °C).',
        'Observe the iodine spot plate change from blue-black (starch present) to amber-brown (starch digested).',
        'Record Activity Rate (%) at each temperature and plot the asymmetric enzyme bell curve.',
      ],
      safetyAndAccuracyNotes: [
        'Equilibrate enzyme and starch tubes separately in the water bath before mixing.',
      ],
      interactionHint: 'Adjust Temperature and pH to watch the iodine spot-plate clear or stay blue-black.',
      controls: [
        LabControlSpec(
          key: 'tempC',
          label: 'Water Bath Temp',
          unit: '°C',
          min: 5,
          max: 70,
          initial: 37,
          divisions: 13,
          decimals: 0,
        ),
        LabControlSpec(
          key: 'pH',
          label: 'Buffer pH',
          min: 2.0,
          max: 12.0,
          initial: 7.0,
          divisions: 20,
          decimals: 1,
        ),
      ],
      columns: [
        LabDataColumn(key: 'tempC', label: 'Temp', unit: '°C', decimals: 0),
        LabDataColumn(key: 'pH', label: 'pH', decimals: 1),
        LabDataColumn(key: 'rate', label: 'Activity', unit: '%', decimals: 1),
        LabDataColumn(key: 'clearSec', label: 'Clear t', unit: 's', decimals: 0),
      ],
      graphSpec: LabGraphSpec(
        title: 'Enzyme Activity (%) against Temperature',
        xKey: 'tempC',
        yKey: 'rate',
        xLabel: 'Temperature (°C)',
        yLabel: 'Relative Activity (%)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'What colour does iodine solution turn in the presence of undigested starch?',
          options: ['Brick red', 'Blue-black', 'Lilac', 'Colourless'],
          correctIndex: 1,
          explanation: 'Iodine complexes inside amylose helices produce a deep blue-black colour.',
        ),
        LabQuizQuestion(
          question: 'Why does enzyme activity plummet sharply above 50 °C?',
          options: [
            'Substrate evaporates',
            'Tertiary structure unfolds, denaturing the active site',
            'Enzymes freeze',
            'Water turns acidic',
          ],
          correctIndex: 1,
          explanation: 'Excess thermal vibration breaks hydrogen/ionic bonds, altering active-site geometry.',
        ),
        LabQuizQuestion(
          question: 'What happens to a human enzyme cooled to 5 °C?',
          options: [
            'It is permanently denatured',
            'It slows down reversibly due to low kinetic energy',
            'It digests itself',
            'Its optimum becomes 5 °C',
          ],
          correctIndex: 1,
          explanation: 'Low temperature slows collisions without destroying enzyme tertiary structure.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'bio_genetics',
      discipline: LabDiscipline.biology,
      difficulty: LabDifficulty.oLevel,
      title: 'Mendelian Genetics & Punnett Lab',
      subtitle: 'Simulate monohybrid crosses & test 3:1 ratios with χ² analysis',
      aim:
          'Perform simulated Mendelian monohybrid crosses (TT, Tt, tt), observe stochastic sampling variation, and test agreement with theoretical ratios using Chi-Square (χ²).',
      equation: 'χ² = Σ (O - E)² / E',
      theory:
          'By Mendel\'s Law of Segregation, gametes carry one allele from each parent. Crossing two heterozygotes (Tt × Tt) predicts a 1 TT : 2 Tt : 1 tt genotype ratio and 3 Tall : 1 Short phenotype ratio, which observed populations approach closely as sample size N grows.',
      apparatus: [
        'Live Punnett square allele board',
        'Stochastic pea-plant population generator (N = 20 – 400)',
        'Chi-Square (χ²) goodness-of-fit calculator',
      ],
      procedure: [
        'Choose Parent 1 and Parent 2 genotypes (start with Tt × Tt).',
        'Tap Run Cross on the bench to breed N offspring and observe the live tall/short population grid.',
        'Vary sample size N (20, 50, 100, 200, 400) and record Dominant % and χ².',
        'Notice how larger sample sizes converge tightly toward 75.0% dominant.',
      ],
      safetyAndAccuracyNotes: [
        'For 1 degree of freedom at p = 0.05, critical χ² = 3.84.',
      ],
      interactionHint: 'Tap Run Cross on the Punnett bench to generate a fresh offspring cohort.',
      controls: [
        LabControlSpec(
          key: 'p1',
          label: 'Parent 1',
          min: 0,
          max: 2,
          initial: 1,
          divisions: 2,
          discreteLabels: ['TT (Tall)', 'Tt (Tall)', 'tt (Short)'],
        ),
        LabControlSpec(
          key: 'p2',
          label: 'Parent 2',
          min: 0,
          max: 2,
          initial: 1,
          divisions: 2,
          discreteLabels: ['TT (Tall)', 'Tt (Tall)', 'tt (Short)'],
        ),
        LabControlSpec(
          key: 'sampleN',
          label: 'Offspring (N)',
          min: 20,
          max: 400,
          initial: 100,
          divisions: 19,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'sampleN', label: 'N', decimals: 0),
        LabDataColumn(key: 'dominantPct', label: 'Dom %', unit: '%', decimals: 1),
        LabDataColumn(key: 'recessivePct', label: 'Rec %', unit: '%', decimals: 1),
        LabDataColumn(key: 'chiSq', label: 'χ²', decimals: 2),
      ],
      graphSpec: LabGraphSpec(
        title: 'Observed Dominant Phenotype (%) vs Sample Size N',
        xKey: 'sampleN',
        yKey: 'dominantPct',
        xLabel: 'Sample Size N',
        yLabel: 'Dominant Phenotype (%)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'What phenotype ratio is expected from a heterozygous monohybrid cross (Tt × Tt)?',
          options: ['1 : 1', '3 : 1', '2 : 1', '9 : 3 : 3 : 1'],
          correctIndex: 1,
          explanation: 'Genotypes TT, Tt, Tt express dominant tall (3); tt expresses recessive short (1).',
        ),
        LabQuizQuestion(
          question: 'Which cross is a classic Test Cross used to identify an unknown dominant genotype?',
          options: ['TT × TT', 'Unknown × tt', 'Tt × TT', 'tt × tt'],
          correctIndex: 1,
          explanation: 'Crossing with a homozygous recessive (tt) reveals any hidden recessive allele in offspring.',
        ),
        LabQuizQuestion(
          question: 'Why do larger offspring sample sizes match Mendelian ratios more closely?',
          options: [
            'Alleles mutate less',
            'Random sampling fluctuations average out by the Law of Large Numbers',
            'Dominance gets stronger',
            'Chi-square becomes negative',
          ],
          correctIndex: 1,
          explanation: 'Relative random variance shrinks proportional to 1/√N.',
        ),
      ],
    ),

    // =========================================================================
    // COMPUTER SCIENCE (5 Experiments)
    // =========================================================================
    LabExperimentSpec(
      id: 'cs_logic_gates',
      discipline: LabDiscipline.computerScience,
      difficulty: LabDifficulty.oLevel,
      title: 'Digital Logic Gates & Half-Adder',
      subtitle: 'Toggle binary switches with live wire signals & truth-table capture',
      aim:
          'Construct and verify truth tables for fundamental Boolean logic gates (AND, OR, NAND, NOR, XOR, XNOR) and a 1-bit Binary Half-Adder.',
      equation: 'Half-Adder:  Sum = A ⊕ B,   Carry = A · B',
      theory:
          'Digital processors compute exclusively using voltage states representing binary 0 (LOW) and 1 (HIGH). Combining an XOR gate (Sum) with an AND gate (Carry) creates a Half-Adder capable of binary addition.',
      apparatus: [
        'Two interactive binary toggle switches (A, B)',
        'Selectable IC gate module (AND / OR / NAND / NOR / XOR / XNOR / Half-Adder)',
        'Animated logic-signal traces & output LEDs',
      ],
      procedure: [
        'Select a logic gate (start with XOR or Half-Adder).',
        'Tap Input A and Input B directly on the Flame circuit board to cycle all 4 combinations: (0,0), (0,1), (1,0), (1,1).',
        'Tap Record Trial after each combination to build the complete 4-row Truth Table.',
        'Verify your recorded Truth Table against the Boolean identity.',
      ],
      safetyAndAccuracyNotes: [
        'NAND and NOR are universal gates — every other gate can be built from them alone.',
      ],
      interactionHint: 'Tap the A and B input switches directly on the circuit board to toggle 0/1.',
      controls: [
        LabControlSpec(
          key: 'gate',
          label: 'Logic Gate IC',
          min: 0,
          max: 6,
          initial: 4,
          divisions: 6,
          discreteLabels: ['AND', 'OR', 'NAND', 'NOR', 'XOR', 'XNOR', 'Half-Adder'],
        ),
      ],
      columns: [
        LabDataColumn(key: 'inA', label: 'A', decimals: 0),
        LabDataColumn(key: 'inB', label: 'B', decimals: 0),
        LabDataColumn(key: 'outQ', label: 'Q / Sum', decimals: 0),
        LabDataColumn(key: 'carry', label: 'Carry', decimals: 0),
      ],
      graphSpec: LabGraphSpec(
        title: 'Output Logic State vs Input A',
        xKey: 'inA',
        yKey: 'outQ',
        xLabel: 'Input A (0 or 1)',
        yLabel: 'Output Q (0 or 1)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'When does an XOR gate output 1?',
          options: [
            'When both inputs are 1',
            'When the two inputs are different (one 0, one 1)',
            'When both inputs are 0',
            'Always',
          ],
          correctIndex: 1,
          explanation: 'Exclusive-OR outputs HIGH only when inputs differ.',
        ),
        LabQuizQuestion(
          question: 'In a Half-Adder with A = 1 and B = 1, what are Sum and Carry?',
          options: [
            'Sum = 1, Carry = 0',
            'Sum = 0, Carry = 1',
            'Sum = 1, Carry = 1',
            'Sum = 0, Carry = 0',
          ],
          correctIndex: 1,
          explanation: '1 + 1 = 10₂, so Sum bit = 0 and Carry bit = 1.',
        ),
        LabQuizQuestion(
          question: 'Which two gates are known as universal gates?',
          options: ['AND & OR', 'NAND & NOR', 'XOR & NOT', 'AND & XOR'],
          correctIndex: 1,
          explanation: 'Any Boolean function can be synthesized exclusively from NAND gates or exclusively from NOR gates.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'cs_sorting',
      discipline: LabDiscipline.computerScience,
      difficulty: LabDifficulty.aLevel,
      title: 'Sorting Algorithms & Big-O Lab',
      subtitle: 'Visualize Bubble, Insertion, Selection & Quick Sort comparisons vs N',
      aim:
          'Empirically compare comparison and swap counts of O(n²) sorting algorithms against O(n log n) Quick Sort across increasing array sizes N.',
      equation: 'Bubble: O(n²)   |   Quick Sort avg: O(n log₂ n)',
      theory:
          'Quadratic algorithms compare pairs across nested loops (~n²/2 operations), causing rapid growth as input size doubles. Divide-and-conquer partitioning (Quick Sort) dramatically cuts comparisons to O(n log n).',
      apparatus: [
        'Animated bar-array visualizer',
        'Live comparison & swap telemetry counters',
        'Algorithm & array-size selector',
      ],
      procedure: [
        'Select Bubble Sort and test array sizes N = 6, 10, 14, 18, 22.',
        'Tap Run Sort to animate comparisons & swaps, then Record Trial.',
        'Switch to Quick Sort and compare total comparisons at N = 22.',
        'Inspect the Comparisons vs N growth curve in Data & Graph.',
      ],
      safetyAndAccuracyNotes: [
        'Notice how doubling N roughly quadruples Bubble Sort comparisons!',
      ],
      interactionHint: 'Tap Run Sort to animate step-by-step swaps directly on the bar array.',
      controls: [
        LabControlSpec(
          key: 'algo',
          label: 'Algorithm',
          min: 0,
          max: 3,
          initial: 0,
          divisions: 3,
          discreteLabels: ['Bubble', 'Insertion', 'Selection', 'Quick Sort'],
        ),
        LabControlSpec(
          key: 'size',
          label: 'Array Size (N)',
          min: 6,
          max: 24,
          initial: 12,
          divisions: 9,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'n', label: 'N', decimals: 0),
        LabDataColumn(key: 'comparisons', label: 'Comps', decimals: 0),
        LabDataColumn(key: 'swaps', label: 'Swaps', decimals: 0),
      ],
      graphSpec: LabGraphSpec(
        title: 'Total Comparisons against Array Size N',
        xKey: 'n',
        yKey: 'comparisons',
        xLabel: 'Array Size N',
        yLabel: 'Comparisons',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'What is the worst-case time complexity of Bubble Sort?',
          options: ['O(1)', 'O(log n)', 'O(n log n)', 'O(n²)'],
          correctIndex: 3,
          explanation: 'Two nested loops execute up to n(n-1)/2 comparisons ⇒ O(n²).',
        ),
        LabQuizQuestion(
          question: 'What is the average-case time complexity of Quick Sort?',
          options: ['O(n)', 'O(n log n)', 'O(n³)', 'O(2ⁿ)'],
          correctIndex: 1,
          explanation: 'Balanced partitioning splits arrays logarithmically with linear work per level.',
        ),
        LabQuizQuestion(
          question: 'Which algorithm is fastest when an array is already nearly sorted?',
          options: ['Selection Sort', 'Insertion Sort', 'Bubble without early exit', 'Random shuffle'],
          correctIndex: 1,
          explanation: 'Insertion Sort approaches O(n) on nearly sorted inputs.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'cs_search',
      discipline: LabDiscipline.computerScience,
      difficulty: LabDifficulty.oLevel,
      title: 'Binary vs Linear Search Lab',
      subtitle: 'Probe sorted arrays and compare O(log₂ n) against O(n)',
      aim:
          'Demonstrate how Binary Search halves the search space on each probe and compare its probe count against Linear Search across array sizes N.',
      equation: 'Binary Max Probes = ⌈log₂(N)⌉   |   Linear Max = N',
      theory:
          'On a sorted array, Binary Search checks the midpoint and discards half of all remaining elements on every step. Even for 64 elements, Binary Search needs at most 6–7 comparisons compared to up to 64 for Linear Search.',
      apparatus: [
        'Sorted visual memory array (8 – 48 elements)',
        'Low / Mid / High pointer markers',
        'Step-by-step probe counter',
      ],
      procedure: [
        'Adjust Array Size N (8, 16, 24, 32, 48) and pick a target slot near the right end.',
        'Tap Step Probe on the bench to watch the Low–Mid–High window halve each step.',
        'Record Binary Probes vs Linear Probes for each size N.',
        'Plot Binary Probes vs N in Data & Graph to observe logarithmic growth.',
      ],
      safetyAndAccuracyNotes: [
        'Binary Search REQUIRES the input array to be sorted beforehand.',
      ],
      interactionHint: 'Tap Step Probe on the bench (or Step button) to halve the search interval.',
      controls: [
        LabControlSpec(
          key: 'size',
          label: 'Array Size (N)',
          min: 8,
          max: 48,
          initial: 16,
          divisions: 10,
          decimals: 0,
        ),
        LabControlSpec(
          key: 'targetPct',
          label: 'Target Position',
          unit: '%',
          min: 10,
          max: 95,
          initial: 75,
          divisions: 17,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'n', label: 'N', decimals: 0),
        LabDataColumn(key: 'binaryProbes', label: 'Binary', decimals: 0),
        LabDataColumn(key: 'linearProbes', label: 'Linear', decimals: 0),
      ],
      graphSpec: LabGraphSpec(
        title: 'Binary Search Probes against Array Size N',
        xKey: 'n',
        yKey: 'binaryProbes',
        xLabel: 'Array Size N',
        yLabel: 'Binary Search Probes',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'What prerequisite must hold before running Binary Search on a list?',
          options: [
            'All values must be even',
            'The list must be sorted',
            'Length must be odd',
            'Values must be strings',
          ],
          correctIndex: 1,
          explanation: 'Discarding the left or right half is valid only when elements are ordered.',
        ),
        LabQuizQuestion(
          question: 'At most how many comparisons does Binary Search need in a sorted list of 1,024 items?',
          options: ['10 or 11', '128', '512', '1024'],
          correctIndex: 0,
          explanation: 'log₂(1024) = 10, so at most 11 probes are needed.',
        ),
        LabQuizQuestion(
          question: 'What is the time complexity of Binary Search?',
          options: ['O(1)', 'O(log n)', 'O(n)', 'O(n²)'],
          correctIndex: 1,
          explanation: 'Halving the search space each step gives O(log n).',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'cs_cpu_cycle',
      discipline: LabDiscipline.computerScience,
      difficulty: LabDifficulty.aLevel,
      title: 'Fetch-Decode-Execute CPU Lab',
      subtitle: 'Step through PC, MAR, MDR, CIR & ACC registers with live bus animation',
      aim:
          'Trace a stored-program Von Neumann CPU executing LDA, ADD, STA, and HLT instructions across Fetch, Decode, and Execute cycles.',
      equation: 'PC → MAR → RAM[MAR] → MDR → CIR → ALU → ACC',
      theory:
          'In the Von Neumann architecture, instructions and data share main memory (RAM). On each instruction cycle, the Control Unit copies PC to MAR, fetches the instruction via MDR into CIR, increments PC, decodes the opcode, and executes via the ALU and Accumulator (ACC).',
      apparatus: [
        'CPU Register Bank (PC, MAR, MDR, CIR, ACC)',
        'Main Memory (RAM slots 0–6)',
        'Animated Address & Data Bus trace',
      ],
      procedure: [
        'Set Operand A (RAM[4]) and Operand B (RAM[5]).',
        'Tap Next Cycle Phase repeatedly to trace FETCH → DECODE → EXECUTE for LDA, ADD, STA, and HLT.',
        'Record Cycle count and Accumulator value after each completed instruction.',
      ],
      safetyAndAccuracyNotes: [
        'Notice PC increments automatically during the Decode phase to point at the next instruction.',
      ],
      interactionHint: 'Tap the CPU diagram (or Step Cycle) to advance Fetch → Decode → Execute.',
      controls: [
        LabControlSpec(
          key: 'opA',
          label: 'RAM[4] Value A',
          min: 1,
          max: 50,
          initial: 14,
          divisions: 49,
          decimals: 0,
        ),
        LabControlSpec(
          key: 'opB',
          label: 'RAM[5] Value B',
          min: 1,
          max: 50,
          initial: 28,
          divisions: 49,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'cycles', label: 'Cycles', decimals: 0),
        LabDataColumn(key: 'acc', label: 'ACC', decimals: 0),
        LabDataColumn(key: 'ramOut', label: 'RAM[6]', decimals: 0),
      ],
      graphSpec: LabGraphSpec(
        title: 'Accumulator Value across CPU Instruction Cycles',
        xKey: 'cycles',
        yKey: 'acc',
        xLabel: 'Completed Instructions',
        yLabel: 'Accumulator (ACC)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Which register holds the memory address of the next instruction to be fetched?',
          options: ['ACC', 'Program Counter (PC)', 'CIR', 'ALU'],
          correctIndex: 1,
          explanation: 'The Program Counter (PC) tracks the address of the next instruction.',
        ),
        LabQuizQuestion(
          question: 'Where are intermediate arithmetic results stored inside a single-accumulator CPU?',
          options: ['MAR', 'Accumulator (ACC)', 'PC', 'ROM'],
          correctIndex: 1,
          explanation: 'The Accumulator holds ALU inputs and outputs between instructions.',
        ),
        LabQuizQuestion(
          question: 'Which register receives the instruction directly from RAM before moving it to CIR?',
          options: ['Memory Data Register (MDR)', 'Program Counter', 'Status Register', 'Stack Pointer'],
          correctIndex: 0,
          explanation: 'MDR buffers data/instructions read from or written to main memory.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'cs_binary_alu',
      discipline: LabDiscipline.computerScience,
      difficulty: LabDifficulty.foundation,
      isSyllabusPrescribed: false,
      title: '8-Bit Binary & Bitwise ALU Lab',
      subtitle: 'Tap interactive 8-bit LED registers to explore Binary, Hex & ALU ops',
      aim:
          'Convert between 8-bit binary, hexadecimal, and decimal representations while testing bitwise AND, OR, XOR, and 8-bit addition inside an ALU.',
      equation: 'N = Σ bᵢ · 2ⁱ   (i = 0 .. 7)',
      theory:
          'Each bit position in an unsigned 8-bit byte carries a power-of-two weight (128, 64, 32, 16, 8, 4, 2, 1), spanning 0 to 255 (0x00 to 0xFF). Bitwise ALU operators act independently on matching bit columns.',
      apparatus: [
        '8-bit interactive LED Register A (tappable bits 128..1)',
        '8-bit interactive LED Register B',
        'Bitwise ALU (AND, OR, XOR, ADD) & Hex/Decimal decoder',
      ],
      procedure: [
        'Tap individual bit LEDs in Register A or B right on the Flame canvas to flip 0 ↔ 1.',
        'Switch the ALU operation between AND, OR, XOR, and ADD.',
        'Record Decimal A, Decimal B, and Output across 4–5 bit patterns.',
      ],
      safetyAndAccuracyNotes: [
        'In 8-bit unsigned addition, sums exceeding 255 wrap modulo 256 (overflow).',
      ],
      interactionHint: 'Tap any of the 8-bit LEDs on the bench to flip individual bits live.',
      controls: [
        LabControlSpec(
          key: 'aluOp',
          label: 'ALU Operation',
          min: 0,
          max: 3,
          initial: 2,
          divisions: 3,
          discreteLabels: ['AND (&)', 'OR (|)', 'XOR (^)', 'ADD (+)'],
        ),
        LabControlSpec(
          key: 'valA',
          label: 'Register A',
          min: 0,
          max: 255,
          initial: 42,
          divisions: 255,
          decimals: 0,
        ),
        LabControlSpec(
          key: 'valB',
          label: 'Register B',
          min: 0,
          max: 255,
          initial: 15,
          divisions: 255,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'decA', label: 'A (dec)', decimals: 0),
        LabDataColumn(key: 'decB', label: 'B (dec)', decimals: 0),
        LabDataColumn(key: 'decOut', label: 'Out (dec)', decimals: 0),
      ],
      graphSpec: LabGraphSpec(
        title: 'ALU Output against Register A',
        xKey: 'decA',
        yKey: 'decOut',
        xLabel: 'Register A (Decimal)',
        yLabel: 'ALU Output (Decimal)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'What is the decimal value of the 8-bit binary number 00101010₂?',
          options: ['34', '42', '50', '84'],
          correctIndex: 1,
          explanation: '32 + 8 + 2 = 42 (0x2A).',
        ),
        LabQuizQuestion(
          question: 'What is 0xFF in decimal?',
          options: ['127', '255', '256', '511'],
          correctIndex: 1,
          explanation: '15×16 + 15 = 255, the maximum unsigned 8-bit value.',
        ),
        LabQuizQuestion(
          question: 'What is the result of 1010₂ XOR 1100₂?',
          options: ['1000₂', '1110₂', '0110₂', '0010₂'],
          correctIndex: 2,
          explanation: 'Bitwise XOR gives 1 where bits differ: 0110₂ (decimal 6).',
        ),
      ],
    ),

    // =========================================================================
    // ADDITIONAL GENUINELY IMPLEMENTED GCE PRACTICALS (5 added -> 29 total)
    // =========================================================================
    LabExperimentSpec(
      id: 'chem_filtration_distillation',
      discipline: LabDiscipline.chemistry,
      difficulty: LabDifficulty.oLevel,
      title: 'Filtration & Simple Distillation',
      subtitle: 'Separate insoluble mixtures and recover pure solvent via boiling plateau',
      aim:
          'Separate an insoluble solid from a solution using gravity filtration and recover pure liquid distillate from a miscible/salt mixture by monitoring the boiling-point plateau during simple distillation.',
      equation: 'Mixture(l+s) —[filtration]→ Residue(s) + Filtrate(aq)   |   T_boil = constant plateau',
      theory:
          'Gravity filtration separates particles by size using porous filter paper, leaving insoluble solid as residue while dissolved solutes pass through in the filtrate. Simple distillation separates liquids from dissolved non-volatile solids (or liquids with distinct boiling points) by vaporisation followed by cooling in a water-jacketed Liebig condenser.',
      apparatus: [
        'Distillation flask with side-arm & anti-bumping granules',
        'Water-jacketed Liebig condenser & receiving beaker',
        'Bunsen burner & laboratory thermometer',
        'Filter funnel, folded filter paper & conical flask',
      ],
      procedure: [
        'Choose a mixture (Sand + CuSO₄(aq), Brine, or Ethanol + Water) and select Filtration or Simple Distillation.',
        'For filtration, pour gently and observe insoluble residue retained on the paper while clear filtrate collects below.',
        'For distillation, heat steadily and record temperature against time every minute to identify the flat boiling-point plateau.',
        'Inspect your temperature-time heating curve in Data & Curve and complete your Chemical Lab Record.',
      ],
      safetyAndAccuracyNotes: [
        'Position the thermometer bulb level with the condenser side-arm to measure vapour temperature accurately.',
        'Connect cold cooling water at the lowest inlet of the Liebig condenser so the jacket stays completely filled.',
      ],
      interactionHint:
          'Switch between Simple Distillation and Gravity Filtration, control burner heat, and log temperature-time readings.',
      controls: [
        LabControlSpec(
          key: 'heatWatts',
          label: 'Burner Power',
          unit: '%',
          min: 10,
          max: 100,
          initial: 60,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'timeMin', label: 'Time', unit: 'min', decimals: 2),
        LabDataColumn(key: 'tempC', label: 'Temp', unit: '°C', decimals: 1),
        LabDataColumn(key: 'volumeMl', label: 'Volume', unit: 'cm³', decimals: 1),
      ],
      graphSpec: LabGraphSpec(
        title: 'Distillation Temperature against Time',
        xKey: 'timeMin',
        yKey: 'tempC',
        xLabel: 'Time (min)',
        yLabel: 'Vapour Temperature (°C)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Why does cold water enter at the bottom of a Liebig condenser?',
          options: [
            'To keep the condenser jacket completely full and provide counter-current cooling',
            'To increase the boiling point of the flask mixture',
            'To dissolve insoluble sand particles',
            'To prevent air from entering the Bunsen burner',
          ],
          correctIndex: 0,
          explanation:
              'Entering at the bottom fills the jacket completely and establishes counter-current heat exchange with hot vapour.',
        ),
        LabQuizQuestion(
          question: 'What happens to the thermometer reading during the boiling of pure water at 1 atm?',
          options: [
            'It rises continuously above 120 °C',
            'It drops immediately to 50 °C',
            'It remains steady near 100 °C while latent heat of vaporisation is absorbed',
            'It fluctuates randomly between 0 °C and 100 °C',
          ],
          correctIndex: 2,
          explanation:
              'Energy supplied at the boiling point overcomes intermolecular forces rather than raising kinetic energy, giving a constant plateau.',
        ),
        LabQuizQuestion(
          question: 'Which separation method removes insoluble sand from aqueous copper(II) sulfate?',
          options: [
            'Gravity filtration',
            'Simple distillation alone',
            'Paper chromatography',
            'Sublimation',
          ],
          correctIndex: 0,
          explanation:
              'Sand is insoluble and retained as residue on filter paper, while dissolved CuSO₄ passes cleanly through as filtrate.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'bio_leaf_dissection',
      discipline: LabDiscipline.biology,
      difficulty: LabDifficulty.oLevel,
      title: 'Dicot Leaf Transverse Section & Stomata',
      subtitle: 'Inspect leaf tissue layers, stomatal aperture & produce a labelled biological drawing',
      aim:
          'Examine the transverse section of a dicotyledonous leaf under low and high magnification, relate each tissue layer to photosynthesis and transport, and produce a properly labelled biological drawing with calculated magnification.',
      equation: 'Magnification M = Drawing Size / Actual Size',
      theory:
          'A dicot leaf is structurally adapted for efficient photosynthesis and gas exchange: a transparent upper epidermis and waxy cuticle allow light transmission while limiting desiccation; columnar palisade mesophyll cells maximise light absorption; spongy mesophyll air spaces enable rapid CO₂ diffusion through lower-surface stomata controlled by guard cells.',
      apparatus: [
        'Compound light microscope (40×, 100×, 400×)',
        'Prepared transverse section of a dicot leaf',
        'Hand lens (10×) & sectioning kit',
        'Scientific drawing canvas & ruler for magnification calculation',
      ],
      procedure: [
        'Inspect each anatomical layer in the cross-section explorer from waxy cuticle down to lower epidermis.',
        'Vary light intensity to observe how guard-cell turgor changes stomatal aperture (µm) and record readings.',
        'Open the Drawing & Data tab to draw a clean continuous-line plan diagram, place anatomical callout labels, and compute M = Drawing / Actual.',
        'Complete your structured Biology Lab Report.',
      ],
      safetyAndAccuracyNotes: [
        'Use sharp continuous lines without sketchy shading when producing biological drawings.',
        'Label lines must be straight, horizontal, never cross each other, and carry no arrowheads.',
      ],
      interactionHint:
          'Tap tissue layers to inspect function and thickness, adjust illumination, then sketch and label on the Drawing tab.',
      controls: [
        LabControlSpec(
          key: 'lightPct',
          label: 'Illumination',
          unit: '%',
          min: 0,
          max: 100,
          initial: 70,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'lightPct', label: 'Light', unit: '%', decimals: 0),
        LabDataColumn(key: 'apertureUm', label: 'Aperture', unit: 'µm', decimals: 1),
        LabDataColumn(key: 'thicknessUm', label: 'Layer', unit: 'µm', decimals: 0),
      ],
      graphSpec: LabGraphSpec(
        title: 'Stomatal Aperture against Illumination',
        xKey: 'lightPct',
        yKey: 'apertureUm',
        xLabel: 'Illumination (%)',
        yLabel: 'Stomatal Aperture (µm)',
        showLinearRegression: true,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Which leaf tissue contains the highest density of chloroplasts for light absorption?',
          options: [
            'Waxy cuticle',
            'Palisade mesophyll',
            'Upper epidermis',
            'Xylem vessel',
          ],
          correctIndex: 1,
          explanation:
              'Palisade mesophyll cells are elongated, positioned near the upper surface, and packed with chloroplasts.',
        ),
        LabQuizQuestion(
          question: 'A biological drawing of a palisade cell measures 45 mm long while its actual length is 0.09 mm. What is its magnification?',
          options: ['×50', '×500', '×4.05', '×200'],
          correctIndex: 1,
          explanation: 'M = Drawing / Actual = 45 mm / 0.09 mm = ×500.',
        ),
        LabQuizQuestion(
          question: 'What is the primary role of air spaces in the spongy mesophyll?',
          options: [
            'Transporting sucrose down the stem',
            'Allowing rapid gaseous diffusion of CO₂ and O₂ between stomata and photosynthesising cells',
            'Producing waxy cuticle lipids',
            'Storing mineral salts',
          ],
          correctIndex: 1,
          explanation:
              'Interconnected air spaces create a large moist internal surface area for efficient gas exchange.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'bio_respiration',
      discipline: LabDiscipline.biology,
      difficulty: LabDifficulty.aLevel,
      title: 'Respirometer & Aerobic Respiration Rate',
      subtitle: 'Measure oxygen uptake of germinating seeds across temperatures',
      aim:
          'Investigate the effect of temperature on the rate of aerobic respiration in germinating seeds using a simple respirometer containing soda lime.',
      equation: 'C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O + Energy (ATP)',
      theory:
          'During aerobic respiration, seeds consume oxygen and release carbon dioxide. Soda lime absorbs the released CO₂ so that the net decrease in gas volume inside the sealed tube equals the volume of O₂ consumed, pulling a coloured manometer droplet toward the organism. Rate roughly doubles per 10 °C rise (Q₁₀ ≈ 2) until respiratory enzymes denature above ~38–40 °C.',
      apparatus: [
        'Simple respirometer with 1 mm bore capillary scale',
        'Germinating bean seeds & gauze platform',
        'Soda lime granules (CO₂ absorber)',
        'Thermostatic water bath & stopwatch',
      ],
      procedure: [
        'Set the water bath temperature (e.g. 15 °C, 20 °C, 25 °C, 30 °C, 35 °C, 42 °C) with soda lime present.',
        'Start the timer to measure capillary droplet displacement and O₂ uptake rate (mm³/min).',
        'Record at least 5 temperatures across both rising and denaturing ranges, plus one control without soda lime.',
        'Plot O₂ uptake rate against temperature and evaluate enzyme denaturation in your report.',
      ],
      safetyAndAccuracyNotes: [
        'Soda lime is corrosive — keep seeds separated from soda lime by wire gauze.',
        'Allow 5 minutes of thermal equilibration before closing the syringe tap so thermal expansion does not distort readings.',
      ],
      interactionHint:
          'Adjust water bath temperature, toggle soda lime control, run uptake timer, and log trials.',
      controls: [
        LabControlSpec(
          key: 'tempC',
          label: 'Water Bath Temp',
          unit: '°C',
          min: 10,
          max: 45,
          initial: 25,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'tempC', label: 'Temp', unit: '°C', decimals: 0),
        LabDataColumn(key: 'shiftMm', label: 'Shift', unit: 'mm', decimals: 1),
        LabDataColumn(key: 'rate', label: 'O₂ Rate', unit: 'mm³/min', decimals: 1),
      ],
      graphSpec: LabGraphSpec(
        title: 'Aerobic Respiration Rate against Temperature',
        xKey: 'tempC',
        yKey: 'rate',
        xLabel: 'Temperature (°C)',
        yLabel: 'O₂ Uptake Rate (mm³/min)',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Why is soda lime placed inside the respirometer chamber?',
          options: [
            'To supply extra oxygen to the seeds',
            'To absorb exhaled CO₂ so pressure decrease reflects O₂ uptake alone',
            'To cool the water bath',
            'To stain the capillary droplet',
          ],
          correctIndex: 1,
          explanation:
              'Without CO₂ absorption, equal volumes of CO₂ released and O₂ absorbed (RQ = 1) would cancel out any pressure change.',
        ),
        LabQuizQuestion(
          question: 'Why does the rate of oxygen uptake fall sharply above 40 °C?',
          options: [
            'Oxygen freezes at 40 °C',
            'Respiratory enzymes denature, losing their active-site shape',
            'Soda lime stops absorbing CO₂ at 40 °C',
            'Seeds immediately begin photosynthesis',
          ],
          correctIndex: 1,
          explanation:
              'High thermal agitation breaks hydrogen and ionic bonds maintaining enzyme tertiary structure.',
        ),
        LabQuizQuestion(
          question: 'What is the purpose of a control tube containing glass beads of identical volume?',
          options: [
            'To account for ambient temperature or atmospheric pressure fluctuations',
            'To double the oxygen uptake rate',
            'To calibrate the microscope objective',
            'To measure anaerobic ethanol production',
          ],
          correctIndex: 0,
          explanation:
              'Non-respiring beads reveal any movement caused solely by barometric or temperature drift.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'cs_spreadsheet_formulas',
      discipline: LabDiscipline.computerScience,
      difficulty: LabDifficulty.oLevel,
      title: 'Spreadsheet Modelling & Formula Engine',
      subtitle: 'Build live academic models using SUM, AVERAGE, MIN, MAX, COUNT & IF',
      aim:
          'Construct and modify a working spreadsheet model using relative cell references, range aggregates, and conditional IF logic, and verify automatic recalculation when input data changes.',
      equation: '=SUM(B2:B5)  |  =AVERAGE(B2:B5)  |  =IF(B2>=50,"Pass","Fail")',
      theory:
          'Spreadsheets separate raw input cells from formula cells that reference ranges dynamically. Changing any input score automatically propagates through dependent formulas without manual recalculation — a core GCE Computer Science practical skill.',
      apparatus: [
        'Offline Interactive Spreadsheet Formula Grid (A1–D7)',
        'Formula bar with live dependency evaluator',
        'Circular-reference & syntax error detector',
      ],
      procedure: [
        'Tap cell B2 (Physics score) and modify its numeric value, then observe Total (B6), Average (B7), and Status (D2) recalculate immediately.',
        'Select cell D2 and inspect its conditional formula =IF(B2>=50,"Pass","Fail"); test a failing score (<50) to verify the branch flips to Fail.',
        'Experiment with editing formulas in row 6 and row 7 (e.g. =MAX(B2:B5), =MIN(B2:B5), or weighted score =B2*C2).',
        'Review logged recalculation trials in Trace & Data and write your practical summary.',
      ],
      safetyAndAccuracyNotes: [
        'Every formula must begin with an equals sign (=); otherwise it is treated as plain text.',
        'Avoid circular references (e.g. placing =SUM(B2:B6) inside cell B6 itself).',
      ],
      interactionHint:
          'Tap any cell in the grid, edit its value or formula in the bar above, and press Apply to watch live recalculation.',
      controls: [
        LabControlSpec(
          key: 'passMark',
          label: 'Pass Threshold',
          unit: '%',
          min: 30,
          max: 70,
          initial: 50,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'total', label: 'Total', decimals: 1),
        LabDataColumn(key: 'average', label: 'Average', decimals: 2),
      ],
      graphSpec: LabGraphSpec(
        title: 'Recalculated Average vs Total Score',
        xKey: 'total',
        yKey: 'average',
        xLabel: 'Total Score',
        yLabel: 'Class Average',
        showLinearRegression: true,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Which formula correctly computes the mean of cells B2 through B5?',
          options: [
            'AVERAGE(B2:B5)',
            '=AVERAGE(B2:B5)',
            '=MEAN(B2-B5)',
            '=SUM(B2:B5)/B5',
          ],
          correctIndex: 1,
          explanation: 'Spreadsheet formulas must start with = and use standard AVERAGE with a colon range.',
        ),
        LabQuizQuestion(
          question: 'What does =IF(B2>=50,"Pass","Fail") return when B2 contains 48?',
          options: ['Pass', 'Fail', '48', '#ERR!'],
          correctIndex: 1,
          explanation: 'Since 48 >= 50 is false, the IF function evaluates and returns the third argument ("Fail").',
        ),
        LabQuizQuestion(
          question: 'What happens if cell B6 contains =SUM(B2:B6)?',
          options: [
            'It doubles the sum cleanly',
            'It triggers a circular reference error because B6 depends on itself',
            'It deletes rows 2 to 5',
            'It converts the column to text',
          ],
          correctIndex: 1,
          explanation: 'A cell referencing its own address forms an infinite dependency cycle.',
        ),
      ],
    ),

    LabExperimentSpec(
      id: 'cs_sql_database',
      discipline: LabDiscipline.computerScience,
      difficulty: LabDifficulty.aLevel,
      title: 'Relational Database & SQL Query Lab',
      subtitle: 'Filter, sort, and aggregate relational tables with offline SQL',
      aim:
          'Write and execute structured SQL queries (SELECT, WHERE, ORDER BY, LIMIT, COUNT, AVG) against relational school tables to extract and summarise structured records accurately.',
      equation: 'SELECT col1, col2 FROM table WHERE condition ORDER BY col DESC',
      theory:
          'Relational databases store entities as tables of tuples (rows) and attributes (columns). SQL is a declarative query language allowing students to project columns (SELECT), filter rows (WHERE), sort outputs (ORDER BY), and compute summary aggregates (COUNT, AVG, MAX, MIN).',
      apparatus: [
        'Offline Relational SQL Query Engine',
        'Preloaded tables: students & subjects',
        'Tabular result grid & execution timer',
      ],
      procedure: [
        'Run the default query to list all Science-stream students ordered from highest to lowest average.',
        'Modify the WHERE clause (e.g. WHERE average >= 80 or WHERE department = \'Sciences\') and execute.',
        'Test aggregate queries such as SELECT AVG(average) FROM students and SELECT COUNT(*) FROM subjects.',
        'Inspect returned row counts and document your query verification in the Lab Report.',
      ],
      safetyAndAccuracyNotes: [
        'Enclose text string literals in single quotes (e.g. WHERE stream = \'Science\').',
        'Check exact column names from the schema bar above the query editor.',
      ],
      interactionHint:
          'Edit the SQL query or tap a preset query button, then tap Execute SQL Query to inspect live results.',
      controls: [
        LabControlSpec(
          key: 'minAvg',
          label: 'Filter Cutoff',
          unit: '%',
          min: 50,
          max: 95,
          initial: 80,
          decimals: 0,
        ),
      ],
      columns: [
        LabDataColumn(key: 'rows', label: 'Rows', decimals: 0),
        LabDataColumn(key: 'cols', label: 'Cols', decimals: 0),
      ],
      graphSpec: LabGraphSpec(
        title: 'Returned Rows vs Projected Columns',
        xKey: 'cols',
        yKey: 'rows',
        xLabel: 'Projected Columns',
        yLabel: 'Returned Rows',
        showLinearRegression: false,
      ),
      quiz: [
        LabQuizQuestion(
          question: 'Which SQL clause filters rows before sorting or returning results?',
          options: ['ORDER BY', 'WHERE', 'LIMIT', 'FROM'],
          correctIndex: 1,
          explanation: 'WHERE evaluates a predicate on each row to keep only matching tuples.',
        ),
        LabQuizQuestion(
          question: 'How do you sort student records from highest average to lowest average?',
          options: [
            'SORT BY average HIGH',
            'ORDER BY average DESC',
            'GROUP BY average MAX',
            'WHERE average DESC',
          ],
          correctIndex: 1,
          explanation: 'ORDER BY <column> DESC sorts values in descending order.',
        ),
        LabQuizQuestion(
          question: 'What does SELECT COUNT(*) FROM students return?',
          options: [
            'The sum of all student IDs',
            'The total number of rows in the students table',
            'Only students with scores above 50',
            'The column names of the table',
          ],
          correctIndex: 1,
          explanation: 'COUNT(*) counts every tuple present in the queried table.',
        ),
      ],
    ),
  ];

  static LabExperimentSpec? byId(String id) {
    for (final spec in all) {
      if (spec.id == id) return spec;
    }
    return null;
  }

  static List<LabExperimentSpec> byDiscipline(LabDiscipline? discipline) {
    if (discipline == null) return all;
    return all.where((e) => e.discipline == discipline).toList();
  }
}
