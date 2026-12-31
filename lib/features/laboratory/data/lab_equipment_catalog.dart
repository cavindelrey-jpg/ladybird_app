// lib/features/laboratory/data/lab_equipment_catalog.dart
// Complete offline Equipment Library for Physics, Chemistry, Biology, and
// Computer Science. Every item is linked to real prepared experiments and
// can be placed and manipulated directly inside the Open Laboratory workbench.

import '../models/lab_equipment_model.dart';
import '../models/lab_models.dart';

class LabEquipmentCatalog {
  LabEquipmentCatalog._();

  static const List<LabEquipmentItem> all = [
    // =========================================================================
    // PHYSICS EQUIPMENT (14 items)
    // =========================================================================
    LabEquipmentItem(
      id: 'eq_metre_rule',
      discipline: LabDiscipline.physics,
      name: 'Metre Rule',
      category: 'Measurement',
      illustrationId: 'metre_rule',
      purpose: 'Measures linear distances, extensions, heights, and focal lengths up to 1.00 m.',
      howToUse:
          'Place the scale flat against the object, align the zero mark cleanly (or subtract a non-zero starting mark), and read strictly perpendicular at eye level to eliminate parallax error.',
      specification: 'Range: 0–100 cm • Least count: 1 mm (0.1 cm)',
      experimentIds: ['phys_pendulum', 'phys_hooke', 'phys_lens', 'phys_projectile'],
      params: [
        LabEquipmentParamSpec(
          key: 'lengthM',
          label: 'Measured Length',
          unit: 'm',
          min: 0.10,
          max: 1.50,
          defaultValue: 0.80,
          decimals: 2,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_stopwatch',
      discipline: LabDiscipline.physics,
      name: 'Digital Stopwatch',
      category: 'Measurement',
      illustrationId: 'stopwatch',
      purpose: 'Measures elapsed time intervals and oscillation periods with hundredth-second resolution.',
      howToUse:
          'Start and stop the timer at a clear fiducial mark (such as the centre of a pendulum swing). Time 10–20 oscillations and divide to reduce human reaction-time uncertainty.',
      specification: 'Resolution: 0.01 s • Typical reaction uncertainty: ±0.2 s',
      experimentIds: ['phys_pendulum', 'phys_projectile'],
    ),
    LabEquipmentItem(
      id: 'eq_slotted_masses',
      discipline: LabDiscipline.physics,
      name: 'Slotted Masses & Hanger',
      category: 'Mechanics',
      illustrationId: 'slotted_masses',
      purpose: 'Applies known gravitational loads (F = mg) for spring extension, pendulum, and buoyancy investigations.',
      howToUse:
          'Suspend masses gently onto the hanger without dropping them. Compute applied force using F = (mass in kg) × 9.81 m/s².',
      specification: 'Increments: 50 g • Total set: 50 g – 500 g',
      experimentIds: ['phys_pendulum', 'phys_hooke', 'phys_archimedes'],
      params: [
        LabEquipmentParamSpec(
          key: 'massG',
          label: 'Total Mass',
          unit: 'g',
          min: 50,
          max: 500,
          defaultValue: 200,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_helical_spring',
      discipline: LabDiscipline.physics,
      name: 'Helical Steel Spring',
      category: 'Mechanics',
      illustrationId: 'spring',
      purpose: 'Demonstrates elastic deformation and Hooke\'s law (F = ke) within its elastic limit.',
      howToUse:
          'Suspend vertically from a clamped retort stand, record the unloaded pointer reading L₀, then add known masses and record extension e = L − L₀ once stationary.',
      specification: 'Spring constant k: 10–50 N/m • Linear elastic region',
      experimentIds: ['phys_hooke'],
      params: [
        LabEquipmentParamSpec(
          key: 'springK',
          label: 'Spring Constant k',
          unit: 'N/m',
          min: 10,
          max: 60,
          defaultValue: 25,
          decimals: 1,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_retort_stand',
      discipline: LabDiscipline.physics,
      name: 'Retort Stand & Clamp',
      category: 'Mechanics',
      illustrationId: 'retort_stand',
      purpose: 'Provides rigid vertical support for pendulums, springs, optical benches, and glassware.',
      howToUse:
          'Position the clamp directly over the heavy base to prevent tipping. Tighten the bosshead securely before hanging loads.',
      specification: 'Rod height: 60 cm • Weighted cast base',
      experimentIds: ['phys_pendulum', 'phys_hooke', 'phys_archimedes'],
      params: [
        LabEquipmentParamSpec(
          key: 'clampHeightCm',
          label: 'Clamp Height',
          unit: 'cm',
          min: 20,
          max: 120,
          defaultValue: 80,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_pulley',
      discipline: LabDiscipline.physics,
      name: 'Low-Friction Pulley',
      category: 'Mechanics',
      illustrationId: 'pulley',
      purpose: 'Redirects tensile force along a string to study mechanical advantage and Atwood dynamics.',
      howToUse:
          'Mount the pulley cleanly on a retort clamp, run a light inextensible string over the grooved wheel, and ensure loads move freely without rubbing.',
      specification: 'Wheel diameter: 50 mm • Low-friction bearing',
      experimentIds: ['phys_hooke'],
      params: [
        LabEquipmentParamSpec(
          key: 'efficiencyPct',
          label: 'Efficiency',
          unit: '%',
          min: 70,
          max: 100,
          defaultValue: 95,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_balance',
      discipline: LabDiscipline.physics,
      name: 'Electronic Top-Pan Balance',
      category: 'Measurement',
      illustrationId: 'balance',
      purpose: 'Determines accurate mass of solid bodies and liquid samples for density and calorimetry calculations.',
      howToUse:
          'Place on a level vibration-free surface, press Tare to zero the display before placing the object or empty container, and read once stable.',
      specification: 'Capacity: 2000 g • Resolution: 0.01 g',
      experimentIds: ['phys_archimedes', 'phys_pendulum'],
      params: [
        LabEquipmentParamSpec(
          key: 'sampleMassG',
          label: 'Sample Mass',
          unit: 'g',
          min: 10,
          max: 1000,
          defaultValue: 150,
          decimals: 1,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_thermometer',
      discipline: LabDiscipline.physics,
      name: 'Laboratory Thermometer',
      category: 'Thermal',
      illustrationId: 'thermometer',
      purpose: 'Measures liquid and ambient temperature changes during thermal and gas-law experiments.',
      howToUse:
          'Immerse the bulb fully in the stirred liquid without touching the vessel walls or base. Wait for thermal equilibrium before reading at eye level.',
      specification: 'Range: −10 °C to 110 °C • Least count: 0.5 °C',
      experimentIds: ['phys_boyle'],
      params: [
        LabEquipmentParamSpec(
          key: 'tempC',
          label: 'Temperature',
          unit: '°C',
          min: 0,
          max: 100,
          defaultValue: 25,
          decimals: 1,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_convex_lens',
      discipline: LabDiscipline.physics,
      name: 'Converging Convex Lens',
      category: 'Optics',
      illustrationId: 'convex_lens',
      purpose: 'Focuses parallel rays to a real principal focus and forms magnified or diminished images.',
      howToUse:
          'Mount vertically in a lens holder along the principal axis between an illuminated object and screen. Adjust positions until a sharp image forms and measure u and v.',
      specification: 'Focal length f: 10–30 cm • Optical glass',
      experimentIds: ['phys_lens'],
      params: [
        LabEquipmentParamSpec(
          key: 'focalCm',
          label: 'Focal Length f',
          unit: 'cm',
          min: 5,
          max: 35,
          defaultValue: 15,
          decimals: 1,
        ),
        LabEquipmentParamSpec(
          key: 'objectDistCm',
          label: 'Object Distance u',
          unit: 'cm',
          min: 8,
          max: 80,
          defaultValue: 30,
          decimals: 1,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_plane_mirror',
      discipline: LabDiscipline.physics,
      name: 'Glass Block & Optical Mirror',
      category: 'Optics',
      illustrationId: 'mirror',
      purpose: 'Investigates laws of reflection and Snell\'s law of refraction across media boundaries.',
      howToUse:
          'Trace the block outline on plain paper, align incident ray pins or laser beam at known angle of incidence i, and measure refracted angle r relative to the normal.',
      specification: 'Refractive index n: 1.33–1.75 • Polished optical faces',
      experimentIds: ['phys_snell'],
      params: [
        LabEquipmentParamSpec(
          key: 'angleDeg',
          label: 'Incidence Angle i',
          unit: '°',
          min: 5,
          max: 80,
          defaultValue: 35,
          decimals: 0,
        ),
        LabEquipmentParamSpec(
          key: 'refractiveIndex',
          label: 'Refractive Index n',
          unit: '',
          min: 1.2,
          max: 1.8,
          defaultValue: 1.5,
          decimals: 2,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_power_supply',
      discipline: LabDiscipline.physics,
      name: 'DC Power Supply',
      category: 'Electricity',
      illustrationId: 'power_supply',
      purpose: 'Supplies regulated low-voltage direct current for circuit and Ohm\'s law investigations.',
      howToUse:
          'Start at minimum voltage before closing the switch. Increase EMF gradually while monitoring current so resistors do not overheat.',
      specification: 'Output: 0–12 V DC • Current limited',
      experimentIds: ['phys_ohm'],
      params: [
        LabEquipmentParamSpec(
          key: 'voltage',
          label: 'Supply EMF (V)',
          unit: 'V',
          min: 1,
          max: 12,
          defaultValue: 6,
          decimals: 1,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_resistor',
      discipline: LabDiscipline.physics,
      name: 'Standard Resistor / Rheostat',
      category: 'Electricity',
      illustrationId: 'resistor',
      purpose: 'Provides known electrical resistance to verify V = IR and control circuit current.',
      howToUse:
          'Connect in series with the power supply and ammeter. Connect a voltmeter in parallel across the resistor terminals to measure potential difference.',
      specification: 'Resistance: 1–100 Ω • Tolerance: ±1%',
      experimentIds: ['phys_ohm'],
      params: [
        LabEquipmentParamSpec(
          key: 'resistance',
          label: 'Resistance (R)',
          unit: 'Ω',
          min: 2,
          max: 100,
          defaultValue: 10,
          decimals: 1,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_ammeter',
      discipline: LabDiscipline.physics,
      name: 'Digital Ammeter',
      category: 'Electricity',
      illustrationId: 'ammeter',
      purpose: 'Measures electric current flowing through a circuit branch in amperes (A).',
      howToUse:
          'Always connect strictly in SERIES with the component being tested, matching positive (+) and negative (−) polarity. Never connect directly across a battery.',
      specification: 'Range: 0–5.00 A • Very low internal resistance',
      experimentIds: ['phys_ohm'],
    ),
    LabEquipmentItem(
      id: 'eq_voltmeter',
      discipline: LabDiscipline.physics,
      name: 'Digital Voltmeter',
      category: 'Electricity',
      illustrationId: 'voltmeter',
      purpose: 'Measures potential difference across two points in a circuit in volts (V).',
      howToUse:
          'Always connect in PARALLEL across the component whose voltage drop you want to measure. Its very high resistance avoids drawing significant current.',
      specification: 'Range: 0–20.0 V • High input impedance (>10 MΩ)',
      experimentIds: ['phys_ohm'],
    ),

    // =========================================================================
    // CHEMISTRY EQUIPMENT (12 items)
    // =========================================================================
    LabEquipmentItem(
      id: 'eq_burette',
      discipline: LabDiscipline.chemistry,
      name: 'Graduated Burette (50 cm³)',
      category: 'Volumetric',
      illustrationId: 'burette',
      purpose: 'Delivers precise, variable volumes of titrant solution during acid-base titrations.',
      howToUse:
          'Rinse with titrant, fill above zero, open tap briefly to expel air from the jet, and read the bottom of the meniscus at eye level to ±0.05 cm³.',
      specification: 'Capacity: 50.0 cm³ • Graduation: 0.1 cm³',
      experimentIds: ['chem_titration'],
      params: [
        LabEquipmentParamSpec(
          key: 'volumeMl',
          label: 'Volume Delivered',
          unit: 'cm³',
          min: 0,
          max: 50,
          defaultValue: 20,
          decimals: 1,
        ),
        LabEquipmentParamSpec(
          key: 'molarity',
          label: 'Titrant Conc.',
          unit: 'mol/dm³',
          min: 0.05,
          max: 1.0,
          defaultValue: 0.10,
          decimals: 2,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_pipette',
      discipline: LabDiscipline.chemistry,
      name: 'Volumetric Pipette (25 cm³)',
      category: 'Volumetric',
      illustrationId: 'pipette',
      purpose: 'Transfers a fixed, high-accuracy volume of analyte into a conical flask.',
      howToUse:
          'Use a pipette filler (never mouth-pipette), draw solution up to the calibration mark with the meniscus resting on the line, and allow gravity drainage.',
      specification: 'Fixed volume: 25.00 cm³ • Tolerance: ±0.03 cm³',
      experimentIds: ['chem_titration', 'chem_ph_dilution'],
      params: [
        LabEquipmentParamSpec(
          key: 'volumeMl',
          label: 'Aliquot Volume',
          unit: 'cm³',
          min: 5,
          max: 50,
          defaultValue: 25,
          decimals: 1,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_conical_flask',
      discipline: LabDiscipline.chemistry,
      name: 'Conical (Erlenmeyer) Flask',
      category: 'Glassware',
      illustrationId: 'conical_flask',
      purpose: 'Holds reaction mixtures during titration and swirling without splashing.',
      howToUse:
          'Place over a white tile during titration to detect faint colour endpoints clearly. Swirl gently with a steady wrist motion after each titrant addition.',
      specification: 'Capacity: 250 cm³ • Borosilicate glass',
      experimentIds: ['chem_titration', 'chem_rates', 'chem_filtration_distillation'],
    ),
    LabEquipmentItem(
      id: 'eq_beaker',
      discipline: LabDiscipline.chemistry,
      name: 'Borosilicate Beaker (250 cm³)',
      category: 'Glassware',
      illustrationId: 'beaker',
      purpose: 'Mixes, heats, and holds bulk liquid solutions and precipitates.',
      howToUse:
          'Use approximate volume marks only for rough mixing; use a measuring cylinder, pipette, or burette when quantitative accuracy is required.',
      specification: 'Capacity: 250 cm³ • Heat-resistant glass',
      experimentIds: ['chem_electrolysis', 'chem_calorimetry', 'chem_ph_dilution', 'chem_filtration_distillation'],
      params: [
        LabEquipmentParamSpec(
          key: 'volumeMl',
          label: 'Liquid Volume',
          unit: 'cm³',
          min: 20,
          max: 250,
          defaultValue: 100,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_bunsen_burner',
      discipline: LabDiscipline.chemistry,
      name: 'Bunsen Burner',
      category: 'Heating',
      illustrationId: 'bunsen_burner',
      purpose: 'Provides controllable thermal energy for flame tests, boiling, distillation, and rate studies.',
      howToUse:
          'Close the air hole before lighting for a visible yellow safety flame; open the collar to obtain a hot, non-luminous blue heating flame.',
      specification: 'Flame temperature: 300 °C (safety) – 1100 °C (roaring)',
      experimentIds: ['chem_flame_test', 'chem_rates', 'chem_filtration_distillation'],
      params: [
        LabEquipmentParamSpec(
          key: 'heatLevel',
          label: 'Burner Heat',
          unit: '°C',
          min: 25,
          max: 120,
          defaultValue: 75,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_filter_funnel',
      discipline: LabDiscipline.chemistry,
      name: 'Filter Funnel & Filter Paper',
      category: 'Separation',
      illustrationId: 'filter_funnel',
      purpose: 'Separates an insoluble solid residue from a liquid filtrate by gravity filtration.',
      howToUse:
          'Fold filter paper into quarters to form a cone, moisten slightly with distilled water so it adheres to the funnel, and pour mixture gently down a glass rod.',
      specification: 'Funnel diameter: 75 mm • Qualitative filter paper',
      experimentIds: ['chem_filtration_distillation'],
    ),
    LabEquipmentItem(
      id: 'eq_distillation_set',
      discipline: LabDiscipline.chemistry,
      name: 'Distillation Flask & Condenser',
      category: 'Separation',
      illustrationId: 'distillation',
      purpose: 'Separates a solvent from a solution or miscible liquids with different boiling points.',
      howToUse:
          'Add anti-bumping granules to the flask, position the thermometer bulb level with the side-arm, and run cold water in at the bottom of the Liebig condenser.',
      specification: 'Borosilicate flask + water-jacketed Liebig condenser',
      experimentIds: ['chem_filtration_distillation'],
    ),
    LabEquipmentItem(
      id: 'eq_ph_meter',
      discipline: LabDiscipline.chemistry,
      name: 'Digital pH Meter & Probe',
      category: 'Measurement',
      illustrationId: 'ph_meter',
      purpose: 'Directly measures hydrogen-ion activity (pH 0.00 – 14.00) of aqueous solutions.',
      howToUse:
          'Rinse the glass electrode with distilled water between readings, immerse completely into the stirred sample, and allow the digital reading to stabilise.',
      specification: 'Range: 0.00–14.00 pH • Accuracy: ±0.02 pH',
      experimentIds: ['chem_titration', 'chem_ph_dilution'],
    ),
    LabEquipmentItem(
      id: 'eq_reagent_hcl',
      discipline: LabDiscipline.chemistry,
      name: 'Hydrochloric Acid (HCl)',
      category: 'Reagents',
      illustrationId: 'reagent_bottle',
      purpose: 'Strong monoprotic acid used in neutralisation titrations, pH dilution, and reaction rate kinetics.',
      howToUse:
          'Handle with care. Always add acid slowly to water (never water to concentrated acid) and record molarity accurately before titration.',
      specification: 'Aqueous HCl • 0.05 – 2.00 mol/dm³',
      experimentIds: ['chem_titration', 'chem_rates', 'chem_calorimetry', 'chem_ph_dilution'],
      params: [
        LabEquipmentParamSpec(
          key: 'molarity',
          label: 'Concentration',
          unit: 'mol/dm³',
          min: 0.05,
          max: 2.0,
          defaultValue: 0.10,
          decimals: 2,
        ),
        LabEquipmentParamSpec(
          key: 'volumeMl',
          label: 'Volume',
          unit: 'cm³',
          min: 5,
          max: 100,
          defaultValue: 25,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_reagent_naoh',
      discipline: LabDiscipline.chemistry,
      name: 'Sodium Hydroxide (NaOH)',
      category: 'Reagents',
      illustrationId: 'reagent_bottle',
      purpose: 'Strong alkali used as standard titrant, neutralisation reactant, and cation precipitation reagent.',
      howToUse:
          'Store tightly stoppered to prevent CO₂ absorption from air. Add drop-by-drop when testing metal cations or approaching a titration endpoint.',
      specification: 'Aqueous NaOH • 0.05 – 2.00 mol/dm³',
      experimentIds: ['chem_titration', 'chem_calorimetry'],
      params: [
        LabEquipmentParamSpec(
          key: 'molarity',
          label: 'Concentration',
          unit: 'mol/dm³',
          min: 0.05,
          max: 2.0,
          defaultValue: 0.10,
          decimals: 2,
        ),
        LabEquipmentParamSpec(
          key: 'volumeMl',
          label: 'Volume',
          unit: 'cm³',
          min: 5,
          max: 100,
          defaultValue: 25,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_reagent_cuso4',
      discipline: LabDiscipline.chemistry,
      name: 'Copper(II) Sulfate (CuSO₄)',
      category: 'Reagents',
      illustrationId: 'reagent_bottle',
      purpose: 'Blue aqueous salt solution used in electrolysis, crystallisation, and hydroxide precipitation tests.',
      howToUse:
          'Use as electrolyte with copper/carbon electrodes or mix with aqueous NaOH to observe pale blue Cu(OH)₂ precipitate.',
      specification: 'Aqueous CuSO₄ • 0.10 – 1.00 mol/dm³',
      experimentIds: ['chem_electrolysis', 'chem_filtration_distillation'],
      params: [
        LabEquipmentParamSpec(
          key: 'molarity',
          label: 'Concentration',
          unit: 'mol/dm³',
          min: 0.1,
          max: 1.0,
          defaultValue: 0.5,
          decimals: 2,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_indicator',
      discipline: LabDiscipline.chemistry,
      name: 'Phenolphthalein / Universal Indicator',
      category: 'Reagents',
      illustrationId: 'reagent_bottle',
      purpose: 'Signals pH transitions visually during titrations and acidity tests.',
      howToUse:
          'Add 2–3 drops only to the analyte flask; excess indicator is a weak acid and can shift the observed endpoint.',
      specification: 'Phenolphthalein transitions pH 8.2–10.0 • Universal pH 1–14',
      experimentIds: ['chem_titration', 'chem_ph_dilution'],
    ),

    // =========================================================================
    // BIOLOGY EQUIPMENT (10 items)
    // =========================================================================
    LabEquipmentItem(
      id: 'eq_microscope',
      discipline: LabDiscipline.biology,
      name: 'Compound Light Microscope',
      category: 'Microscopy',
      illustrationId: 'microscope',
      purpose: 'Magnifies translucent cellular and tissue specimens from 40× up to 1000× total magnification.',
      howToUse:
          'Always start on the lowest power objective (4×), focus using the coarse knob first, centre the specimen, then rotate to higher power and adjust ONLY with the fine focus knob.',
      specification: 'Eyepiece: 10× • Objectives: 4×, 10×, 40×, 100×',
      experimentIds: ['bio_microscope', 'bio_leaf_dissection'],
      params: [
        LabEquipmentParamSpec(
          key: 'objectiveIdx',
          label: 'Objective Lens',
          min: 0,
          max: 3,
          defaultValue: 1,
          decimals: 0,
          discreteOptions: ['4× (40×)', '10× (100×)', '40× (400×)', '100× (1000×)'],
        ),
        LabEquipmentParamSpec(
          key: 'focus',
          label: 'Fine Focus',
          unit: '%',
          min: 0,
          max: 100,
          defaultValue: 50,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_specimen_onion',
      discipline: LabDiscipline.biology,
      name: 'Onion Epidermis Slide',
      category: 'Specimens',
      illustrationId: 'specimen',
      purpose: 'Standard plant tissue specimen displaying cell walls, nuclei, and cytoplasm clearly.',
      howToUse:
          'Peel a single transparent epidermal layer, mount flat in a drop of water or iodine on a clean glass slide, and lower the coverslip at 45° to avoid trapping air bubbles.',
      specification: 'Allium cepa single-cell epidermal layer',
      experimentIds: ['bio_microscope', 'bio_osmosis'],
    ),
    LabEquipmentItem(
      id: 'eq_specimen_leaf',
      discipline: LabDiscipline.biology,
      name: 'Dicot Leaf Transverse Section',
      category: 'Specimens',
      illustrationId: 'specimen',
      purpose: 'Reveals cuticle, upper epidermis, palisade mesophyll, spongy mesophyll, xylem, phloem, and stomata.',
      howToUse:
          'Mount under low power (40×) to sketch the tissue distribution plan, then switch to high power (400×) to examine guard cells and chloroplasts.',
      specification: 'Prepared transverse section • 20 µm thickness',
      experimentIds: ['bio_leaf_dissection', 'bio_photosynthesis'],
    ),
    LabEquipmentItem(
      id: 'eq_iodine_stain',
      discipline: LabDiscipline.biology,
      name: 'Iodine & Methylene Blue Stain',
      category: 'Reagents',
      illustrationId: 'reagent_bottle',
      purpose: 'Enhances contrast of plant nuclei/starch (iodine) and animal cell membranes/nuclei (methylene blue).',
      howToUse:
          'Place one drop beside the edge of the coverslip and draw it across the specimen by touching absorbent tissue paper to the opposite edge.',
      specification: '0.1% aqueous I₂/KI solution • Dropping bottle',
      experimentIds: ['bio_microscope', 'bio_enzyme', 'bio_leaf_dissection'],
    ),
    LabEquipmentItem(
      id: 'eq_dissection_kit',
      discipline: LabDiscipline.biology,
      name: 'Dissection & Sectioning Kit',
      category: 'Specimens',
      illustrationId: 'dissection_kit',
      purpose: 'Contains mounted needle, fine forceps, and sectioning blade for preparing thin biological specimens.',
      howToUse:
          'Always cut away from fingers on a dissecting tile, transfer delicate tissue strips using fine forceps, and lower coverslips gently with a mounted needle.',
      specification: 'Stainless steel forceps, mounted needle, hand microtome',
      experimentIds: ['bio_leaf_dissection', 'bio_osmosis'],
    ),
    LabEquipmentItem(
      id: 'eq_respirometer',
      discipline: LabDiscipline.biology,
      name: 'Simple Respirometer',
      category: 'Physiology',
      illustrationId: 'respirometer',
      purpose: 'Measures rate of oxygen uptake during aerobic respiration by tracking a coloured manometer droplet.',
      howToUse:
          'Place soda lime in the tube to absorb exhaled CO₂ so pressure decrease directly reflects O₂ consumption. Equilibrate in a water bath before recording meniscus movement.',
      specification: 'Capillary bore: 1.0 mm • Soda lime CO₂ absorber',
      experimentIds: ['bio_respiration'],
      params: [
        LabEquipmentParamSpec(
          key: 'tempC',
          label: 'Water Bath Temp',
          unit: '°C',
          min: 10,
          max: 45,
          defaultValue: 25,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_water_bath',
      discipline: LabDiscipline.biology,
      name: 'Thermostatic Water Bath',
      category: 'Physiology',
      illustrationId: 'beaker',
      purpose: 'Maintains constant temperature for enzyme catalysis, photosynthesis, and respiration investigations.',
      howToUse:
          'Pre-incubate enzyme and substrate test tubes separately in the water bath for 5 minutes so both reach target temperature before mixing.',
      specification: 'Range: 10 °C – 70 °C • Stability: ±0.5 °C',
      experimentIds: ['bio_enzyme', 'bio_respiration', 'bio_photosynthesis'],
      params: [
        LabEquipmentParamSpec(
          key: 'tempC',
          label: 'Bath Temperature',
          unit: '°C',
          min: 10,
          max: 70,
          defaultValue: 37,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_light_lamp',
      discipline: LabDiscipline.biology,
      name: 'Adjustable Bench Lamp',
      category: 'Physiology',
      illustrationId: 'power_supply',
      purpose: 'Controls light intensity (I ∝ 1/d²) when investigating limiting factors in photosynthesis.',
      howToUse:
          'Vary distance d along a metre rule from an aquatic plant shoot (Elodea). Use a water heat shield between lamp and plant so temperature stays constant.',
      specification: 'Distance: 10–100 cm • LED cool-spectrum source',
      experimentIds: ['bio_photosynthesis'],
      params: [
        LabEquipmentParamSpec(
          key: 'distanceCm',
          label: 'Lamp Distance d',
          unit: 'cm',
          min: 10,
          max: 100,
          defaultValue: 30,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_quadrat',
      discipline: LabDiscipline.biology,
      name: 'Sampling Quadrat (0.5 m × 0.5 m)',
      category: 'Ecology',
      illustrationId: 'quadrat',
      purpose: 'Estimates plant population density and percentage cover using random or transect sampling.',
      howToUse:
          'Generate random coordinates across the study plot, count individuals inside the frame (using a consistent boundary rule), and scale mean count per m² to total habitat area.',
      specification: 'Area: 0.25 m² • 5×5 internal grid',
      experimentIds: ['bio_genetics'],
      params: [
        LabEquipmentParamSpec(
          key: 'sampleCount',
          label: 'Count in Quadrat',
          unit: 'org',
          min: 0,
          max: 60,
          defaultValue: 14,
          decimals: 0,
        ),
        LabEquipmentParamSpec(
          key: 'plotAreaM2',
          label: 'Habitat Area',
          unit: 'm²',
          min: 10,
          max: 500,
          defaultValue: 100,
          decimals: 0,
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_hand_lens',
      discipline: LabDiscipline.biology,
      name: 'Hand Lens (10× Magnifier)',
      category: 'Microscopy',
      illustrationId: 'convex_lens',
      purpose: 'Examines external morphology of leaves, flowers, and macroscopic specimens before biological drawing.',
      howToUse:
          'Hold the lens close to your eye and bring the specimen upward until it comes into sharp focus, then sketch clean continuous outline lines.',
      specification: 'Magnification: 10× • Aplanatic glass doublet',
      experimentIds: ['bio_leaf_dissection'],
    ),

    // =========================================================================
    // COMPUTER SCIENCE EQUIPMENT / WORKSTATION MODULES (10 items)
    // =========================================================================
    LabEquipmentItem(
      id: 'eq_input_switch',
      discipline: LabDiscipline.computerScience,
      name: 'Binary Input Switch (0 / 1)',
      category: 'Digital Logic',
      illustrationId: 'input_switch',
      purpose: 'Provides a controllable Boolean logic level (LOW = 0 or HIGH = 1) to digital gates and circuits.',
      howToUse:
          'Place on the canvas, toggle its state between 0 and 1 in the inspector, and connect its output wire to any logic gate input.',
      specification: 'Boolean domain: {0, 1} • TTL logic level',
      experimentIds: ['cs_logic_gates', 'cs_binary_alu'],
      params: [
        LabEquipmentParamSpec(
          key: 'state',
          label: 'Logic State',
          min: 0,
          max: 1,
          defaultValue: 1,
          decimals: 0,
          discreteOptions: ['0 (LOW)', '1 (HIGH)'],
        ),
      ],
    ),
    LabEquipmentItem(
      id: 'eq_gate_and',
      discipline: LabDiscipline.computerScience,
      name: 'AND Logic Gate',
      category: 'Digital Logic',
      illustrationId: 'logic_gate',
      purpose: 'Outputs HIGH (1) if and only if ALL connected inputs are HIGH (1).',
      howToUse:
          'Connect two or more input switches or upstream gates to this gate, then connect its output to an LED probe or next stage.',
      specification: 'Boolean expression: Q = A · B',
      experimentIds: ['cs_logic_gates', 'cs_binary_alu'],
    ),
    LabEquipmentItem(
      id: 'eq_gate_or',
      discipline: LabDiscipline.computerScience,
      name: 'OR Logic Gate',
      category: 'Digital Logic',
      illustrationId: 'logic_gate',
      purpose: 'Outputs HIGH (1) whenever at least ONE connected input is HIGH (1).',
      howToUse:
          'Connect inputs to test logical disjunction and combine with NOT/AND gates to build multiplexers and adders.',
      specification: 'Boolean expression: Q = A + B',
      experimentIds: ['cs_logic_gates'],
    ),
    LabEquipmentItem(
      id: 'eq_gate_not',
      discipline: LabDiscipline.computerScience,
      name: 'NOT Inverter Gate',
      category: 'Digital Logic',
      illustrationId: 'logic_gate',
      purpose: 'Inverts its input signal: 0 becomes 1 and 1 becomes 0.',
      howToUse:
          'Connect a single input switch or upstream gate output to produce its logical complement.',
      specification: 'Boolean expression: Q = ¬A',
      experimentIds: ['cs_logic_gates'],
    ),
    LabEquipmentItem(
      id: 'eq_gate_xor',
      discipline: LabDiscipline.computerScience,
      name: 'XOR Logic Gate',
      category: 'Digital Logic',
      illustrationId: 'logic_gate',
      purpose: 'Outputs HIGH (1) when inputs differ — essential for binary half-adders and parity checks.',
      howToUse:
          'Pair an XOR gate (sum bit) with an AND gate (carry bit) sharing the same two input switches to construct a working Half-Adder.',
      specification: 'Boolean expression: Q = A ⊕ B',
      experimentIds: ['cs_logic_gates', 'cs_binary_alu'],
    ),
    LabEquipmentItem(
      id: 'eq_led_probe',
      discipline: LabDiscipline.computerScience,
      name: 'Logic Output LED Probe',
      category: 'Digital Logic',
      illustrationId: 'led_probe',
      purpose: 'Displays the resolved Boolean output (0 or 1) of a digital logic circuit in real time.',
      howToUse:
          'Connect the output of any logic gate to this probe to observe live circuit evaluation as inputs toggle.',
      specification: 'Visual indicator: LOW (0) / HIGH (1)',
      experimentIds: ['cs_logic_gates', 'cs_binary_alu'],
    ),
    LabEquipmentItem(
      id: 'eq_pseudocode_unit',
      discipline: LabDiscipline.computerScience,
      name: 'Pseudocode Execution Unit',
      category: 'Programming',
      illustrationId: 'code_unit',
      purpose: 'Executes structured algorithms step-by-step and records a live variable trace table.',
      howToUse:
          'Write assignment, FOR/WHILE loops, IF/THEN conditions, and PRINT statements in the CS Workstation to inspect output and step counts.',
      specification: 'Offline interpreter • Variable trace & step counter',
      experimentIds: ['cs_sorting', 'cs_search', 'cs_cpu_cycle'],
    ),
    LabEquipmentItem(
      id: 'eq_spreadsheet_engine',
      discipline: LabDiscipline.computerScience,
      name: 'Spreadsheet Formula Grid',
      category: 'Data & Modelling',
      illustrationId: 'spreadsheet',
      purpose: 'Models tabular datasets using live cell references and aggregate formulas.',
      howToUse:
          'Enter raw numbers or formulas starting with = (such as =SUM(B2:B6), =AVERAGE(B2:B6), =IF(B2>=50,"Pass","Fail")) and inspect live recalculation.',
      specification: 'Functions: SUM, AVERAGE, MIN, MAX, COUNT, IF',
      experimentIds: ['cs_spreadsheet_formulas'],
    ),
    LabEquipmentItem(
      id: 'eq_sql_database',
      discipline: LabDiscipline.computerScience,
      name: 'Relational SQL Engine',
      category: 'Databases',
      illustrationId: 'database',
      purpose: 'Executes offline SQL queries against sample academic relational tables.',
      howToUse:
          'Run SELECT, WHERE, ORDER BY, LIMIT, and aggregate queries to practise relational filtering and reporting without a remote server.',
      specification: 'Tables: students, exams, subjects • Standard SQL subset',
      experimentIds: ['cs_sql_database'],
    ),
    LabEquipmentItem(
      id: 'eq_flowchart_node',
      discipline: LabDiscipline.computerScience,
      name: 'Flowchart Decision / Process Block',
      category: 'Algorithms',
      illustrationId: 'flowchart',
      purpose: 'Models algorithm control flow (Start/End, Process, Decision branches) visually on the drafting canvas.',
      howToUse:
          'Place sequential blocks on the Open Lab grid and connect them in execution order to plan algorithms before coding.',
      specification: 'ISO 5807 symbols • Connectable control flow',
      experimentIds: ['cs_sorting', 'cs_search', 'cs_cpu_cycle'],
    ),
  ];

  static List<LabEquipmentItem> byDiscipline(LabDiscipline discipline) =>
      all.where((e) => e.discipline == discipline).toList();

  static LabEquipmentItem? byId(String id) {
    for (final item in all) {
      if (item.id == id) return item;
    }
    return null;
  }

  static List<String> categoriesFor(LabDiscipline discipline) {
    final seen = <String>{};
    final out = <String>[];
    for (final item in byDiscipline(discipline)) {
      if (seen.add(item.category)) out.add(item.category);
    }
    return out;
  }
}
