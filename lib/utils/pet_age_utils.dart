int calculatePetAgeInHumanYears(String petType, int petYears) {
  if (petYears < 0) {
    throw ArgumentError('La edad de la mascota no puede ser negativa');
  }

  final type = petType.toLowerCase();

  if (petYears == 0) return 0;

  // Perros
  if (type == 'perro' || type == 'dog') {
    if (petYears == 1) return 15;
    if (petYears == 2) return 24;
    return 24 + (petYears - 2) * 5;
  }

  // Gatos
  if (type == 'gato' || type == 'cat') {
    if (petYears == 1) return 15;
    if (petYears == 2) return 24;
    return 24 + (petYears - 2) * 4;
  }

  // Otras mascotas: regla genérica
  return petYears * 7;
}
