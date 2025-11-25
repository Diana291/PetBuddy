class Mascota {
  final int? id; // se usará como clave primaria en la base de datos
  String nombre;
  String especie;
  String raza;
  String edad;
  String sexo;

  Mascota({
    this.id,
    required this.nombre,
    required this.especie,
    required this.raza,
    required this.edad,
    required this.sexo,
  });

  // Convertir objeto a mapa (para guardar en la BD)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'especie': especie,
      'raza': raza,
      'edad': edad,
      'sexo': sexo,
    };
  }

  // Convertir mapa a objeto (al leer desde la BD)
  factory Mascota.fromMap(Map<String, dynamic> map) {
    return Mascota(
      id: map['id'],
      nombre: map['nombre'],
      especie: map['especie'],
      raza: map['raza'],
      edad: map['edad'],
      sexo: map['sexo'],
    );
  }
}
