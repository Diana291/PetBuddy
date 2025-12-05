// test/pet_age_utils_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:dpsp_petbuddy/utils/pet_age_utils.dart';

void main() {
  group('calculatePetAgeInHumanYears', () {
    test('perro de 1 año equivale a 15 años humanos', () {
      final result = calculatePetAgeInHumanYears('perro', 1);
      expect(result, 15);
    });

    test('perro de 3 años equivale a 29 años humanos', () {
      final result = calculatePetAgeInHumanYears('dog', 3);
      // 1: 15, 2: 24, 3: 24 + 5 = 29
      expect(result, 29);
    });

    test('gato de 2 años equivale a 24 años humanos', () {
      final result = calculatePetAgeInHumanYears('gato', 2);
      expect(result, 24);
    });

    test('gato de 4 años equivale a 32 años humanos', () {
      final result = calculatePetAgeInHumanYears('cat', 4);
      // 1:15, 2:24, 3:28, 4:32
      expect(result, 32);
    });

    test('otra mascota usa la regla genérica 1 año = 7 humanos', () {
      final result = calculatePetAgeInHumanYears('conejo', 2);
      expect(result, 14);
    });

    test('lanza error si la edad es negativa', () {
      expect(
        () => calculatePetAgeInHumanYears('perro', -1),
        throwsArgumentError,
      );
    });
  });
}
