// lib/math/physics_units.dart
// Offline SI Unit Converter & Physics Formula Reference (Mechanics, Electricity, Waves, Thermo).

class PhysicsUnitCategory {
  final String name;
  final Map<String, double> toBaseFactor;
  const PhysicsUnitCategory(this.name, this.toBaseFactor);
}

class PhysicsUnitsEngine {
  PhysicsUnitsEngine._();

  static const categories = <PhysicsUnitCategory>[
    PhysicsUnitCategory('Length (base: m)', {
      'mm': 1e-3,
      'cm': 1e-2,
      'm': 1.0,
      'km': 1e3,
      'in': 0.0254,
      'ft': 0.3048,
      'mi': 1609.344,
    }),
    PhysicsUnitCategory('Mass (base: kg)', {
      'mg': 1e-6,
      'g': 1e-3,
      'kg': 1.0,
      't': 1e3,
      'lb': 0.45359237,
    }),
    PhysicsUnitCategory('Energy (base: J)', {
      'J': 1.0,
      'kJ': 1e3,
      'MJ': 1e6,
      'cal': 4.184,
      'kcal': 4184.0,
      'Wh': 3600.0,
      'kWh': 3.6e6,
      'eV': 1.602176634e-19,
    }),
    PhysicsUnitCategory('Force (base: N)', {
      'mN': 1e-3,
      'N': 1.0,
      'kN': 1e3,
      'lbf': 4.4482216,
    }),
    PhysicsUnitCategory('Pressure (base: Pa)', {
      'Pa': 1.0,
      'kPa': 1e3,
      'bar': 1e5,
      'atm': 101325.0,
    }),
  ];

  static double convert(
      PhysicsUnitCategory cat, String from, String to, double value) {
    final f = cat.toBaseFactor[from] ?? 1.0;
    final t = cat.toBaseFactor[to] ?? 1.0;
    return value * f / t;
  }

  static double convertTemp(String from, String to, double v) {
    final kelvin = switch (from) {
      '°C' => v + 273.15,
      '°F' => (v - 32.0) * 5.0 / 9.0 + 273.15,
      _ => v,
    };
    return switch (to) {
      '°C' => kelvin - 273.15,
      '°F' => (kelvin - 273.15) * 9.0 / 5.0 + 32.0,
      _ => kelvin,
    };
  }
}
