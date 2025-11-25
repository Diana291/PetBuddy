import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/mascota_model.dart';

class BDMascotas {
  static Database? _database;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _nombreBD = 'mascotas.db';
  static const int _versionBD = 1;
  static const String _tablaMascotas = 'mascotas';

  // Inicializar la base de datos local
  static Future<Database> _inicializarBD() async {
    final rutaBD = await getDatabasesPath();
    String path = join(rutaBD, _nombreBD);

    return await openDatabase(
      path,
      version: _versionBD,
      onCreate: _crearTablas,
    );
  }

  // Crear tabla local
  static Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tablaMascotas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        especie TEXT NOT NULL,
        raza TEXT NOT NULL,
        edad TEXT NOT NULL,
        sexo TEXT NOT NULL
      )
    ''');
  }

  // Obtener la base de datos local
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _inicializarBD();
    return _database!;
  }

  // Insertar mascota (local + Firestore)
  static Future<int> insertarMascota(Mascota mascota) async {
    final db = await database;
    int id = await db.insert(
      _tablaMascotas,
      mascota.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Guardar también en Firestore
    await _firestore.collection('mascotas').add(mascota.toMap());

    return id;
  }

  // Obtener todas las mascotas (solo local)
  static Future<List<Mascota>> obtenerMascotas() async {
    final db = await database;
    final List<Map<String, dynamic>> datos = await db.query(_tablaMascotas);
    return List.generate(datos.length, (i) => Mascota.fromMap(datos[i]));
  }

  //  Actualizar mascota (local + Firestore)
  static Future<int> actualizarMascota(Mascota mascota) async {
    final db = await database;
    int result = await db.update(
      _tablaMascotas,
      mascota.toMap(),
      where: 'id = ?',
      whereArgs: [mascota.id],
    );

    // Buscar en Firestore y actualizar también
    final query = await _firestore
        .collection('mascotas')
        .where('nombre', isEqualTo: mascota.nombre)
        .get();
    for (var doc in query.docs) {
      await doc.reference.update(mascota.toMap());
    }

    return result;
  }

  // Eliminar mascota (local + Firestore)
  static Future<int> eliminarMascota(int id, String nombre) async {
    final db = await database;
    int result = await db.delete(
      _tablaMascotas,
      where: 'id = ?',
      whereArgs: [id],
    );

    // Eliminar también de Firestore
    final query = await _firestore
        .collection('mascotas')
        .where('nombre', isEqualTo: nombre)
        .get();
    for (var doc in query.docs) {
      await doc.reference.delete();
    }

    return result;
  }

  // Sincronizar Firestore → Local
  static Future<void> sincronizarDesdeFirestore() async {
    final snapshot = await _firestore.collection('mascotas').get();
    final db = await database;

    for (var doc in snapshot.docs) {
      await db.insert(
        _tablaMascotas,
        doc.data(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // ========= EXPORTACIÓN (solo local) =========
  /// Obtiene todas las mascotas como Map<String,dynamic> listo para exportar.
  static Future<List<Map<String, dynamic>>> fetchAllMascotasRaw() async {
    final db = await database;
    return db.query(_tablaMascotas, orderBy: 'id ASC');
  }

  // ========= RESTAURACIÓN (solo local, SIN Firestore) =========
  /// Inserta en lote usando transacción/batch. No toca Firestore.
  static Future<void> insertMascotasBatch(
    List<Map<String, dynamic>> rows,
  ) async {
    if (rows.isEmpty) return;
    final db = await database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final r in rows) {
        final data = Map<String, dynamic>.from(r);
        data.remove('id');
        data['nombre'] = data['nombre']?.toString();
        data['especie'] = data['especie']?.toString();
        data['raza'] = data['raza']?.toString();
        data['edad'] = data['edad']?.toString();
        data['sexo'] = data['sexo']?.toString();

        batch.insert(
          _tablaMascotas,
          data,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  // =========  conteo para validación =========
  static Future<int> countMascotas() async {
    final db = await database;
    final res = await db.rawQuery('SELECT COUNT(*) AS c FROM $_tablaMascotas');
    final value = res.first['c'];
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }
}
