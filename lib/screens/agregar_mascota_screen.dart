import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'package:image_picker/image_picker.dart'; // 📌 AGREGADO

import '../database/bd_mascotas.dart';
import '../models/mascota_model.dart';
import '../utils/backup_utils.dart';

class AgregarMascotaScreen extends StatefulWidget {
  const AgregarMascotaScreen({super.key});

  @override
  State<AgregarMascotaScreen> createState() => _AgregarMascotaScreenState();
}

class _AgregarMascotaScreenState extends State<AgregarMascotaScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nombreCtrl = TextEditingController();
  final TextEditingController especieCtrl = TextEditingController();
  final TextEditingController razaCtrl = TextEditingController();
  final TextEditingController edadCtrl = TextEditingController();
  final TextEditingController sexoCtrl = TextEditingController();

  final List<Map<String, String>> _mascotas = [];
  int? _idMascotaEditando;

  bool _busy = false;

  // 📌 NUEVO: Imagen tomada con la cámara
  File? _imagenMascota;

  void _ok(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _err(Object e) async {
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Error'),
        content: Text(e.toString()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _cargarMascotas();
  }

  void _cargarMascotas() async {
    final mascotasBD = await BDMascotas.obtenerMascotas();
    if (!mounted) return;
    setState(() {
      _mascotas
        ..clear()
        ..addAll(
          mascotasBD.map(
            (m) => {
              "id": m.id.toString(),
              "nombre": m.nombre,
              "especie": m.especie,
              "raza": m.raza,
              "edad": m.edad,
              "sexo": m.sexo,
            },
          ),
        );
    });
  }

  void _guardarMascota() async {
    if (_formKey.currentState!.validate()) {
      final mascota = Mascota(
        id: _idMascotaEditando,
        nombre: nombreCtrl.text,
        especie: especieCtrl.text,
        raza: razaCtrl.text,
        edad: edadCtrl.text,
        sexo: sexoCtrl.text,
      );

      if (_idMascotaEditando == null) {
        await BDMascotas.insertarMascota(mascota);
        _ok('Mascota guardada correctamente');
      } else {
        await BDMascotas.actualizarMascota(mascota);
        _ok('Mascota actualizada correctamente');
        _idMascotaEditando = null;
      }

      nombreCtrl.clear();
      especieCtrl.clear();
      razaCtrl.clear();
      edadCtrl.clear();
      sexoCtrl.clear();

      _imagenMascota = null; // limpia la imagen

      _cargarMascotas();
    }
  }

  void _eliminarMascota(int id, String nombre) async {
    await BDMascotas.eliminarMascota(id, nombre);
    _ok('Mascota eliminada correctamente');
    _cargarMascotas();
  }

  void _editarMascota(Map<String, String> mascota) {
    setState(() {
      _idMascotaEditando = int.parse(mascota["id"]!);
      nombreCtrl.text = mascota["nombre"]!;
      especieCtrl.text = mascota["especie"]!;
      razaCtrl.text = mascota["raza"]!;
      edadCtrl.text = mascota["edad"]!;
      sexoCtrl.text = mascota["sexo"]!;
    });
  }

  // 📸 MÉTODO NUEVO PARA TOMAR FOTO
  Future<void> _tomarFoto() async {
    final picker = ImagePicker();
    final XFile? foto = await picker.pickImage(source: ImageSource.camera);

    if (foto != null) {
      setState(() {
        _imagenMascota = File(foto.path);
      });
    }
  }

  // ===== Exportación CSV =====
  Future<void> _exportCsv() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final rows = await BDMascotas.fetchAllMascotasRaw();
      final result = await BackupUtils.exportCsvAutoSave(
        rows: rows,
        baseName: 'respaldo_mascotas',
      );

      final file = result['shareFile'] as File;
      final exists = await file.exists();

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Respaldo CSV creado'),
          content: SelectableText(
            'Archivo: ${result['filename']}\n\n'
            'Externo App: ${result['external']}\n'
            'Interno: ${result['internal']}\n\n'
            'Archivo ${exists ? "creado correctamente" : "NO encontrado"} en:\n${file.path}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cerrar'),
            ),
            TextButton(
              onPressed: () async {
                try {
                  await BackupUtils.shareCsvFile(file);
                } catch (e) {
                  if (!mounted) return;
                  Navigator.of(ctx).pop();
                  await _err('No se pudo compartir el archivo: $e');
                }
              },
              child: const Text('Compartir CSV'),
            ),
          ],
        ),
      );
    } catch (e) {
      await _err(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ===== Restaurar CSV =====
  Future<void> _restoreFromCsv() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );
      if (picked == null || picked.files.isEmpty) {
        return;
      }

      final file = picked.files.single;
      final csvStr = file.bytes != null
          ? utf8.decode(file.bytes!)
          : await File(file.path!).readAsString();

      final rows = const CsvToListConverter().convert(
        csvStr,
        shouldParseNumbers: false,
      );

      if (rows.isEmpty) {
        await _err('El archivo CSV está vacío.');
        return;
      }

      final headers = rows.first.map((h) => h.toString()).toList();
      final dataMaps = <Map<String, dynamic>>[];

      for (final row in rows.skip(1)) {
        final map = <String, dynamic>{};
        for (int i = 0; i < headers.length && i < row.length; i++) {
          map[headers[i]] = row[i]?.toString();
        }
        map.remove('id');
        dataMaps.add(map);
      }

      if (dataMaps.isEmpty) {
        await _err('No se encontraron filas para importar.');
        return;
      }

      final antes = await BDMascotas.countMascotas();
      await BDMascotas.insertMascotasBatch(dataMaps);
      final despues = await BDMascotas.countMascotas();

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Restauración completada'),
          content: Text(
            'Registros: $antes → $despues\nFilas importadas: ${dataMaps.length}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      _cargarMascotas();
    } catch (e) {
      await _err('No se pudo restaurar desde CSV: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[100],
      appBar: AppBar(
        title: const Text("Agregar nueva mascota"),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            tooltip: 'Recuperar desde CSV',
            icon: const Icon(Icons.restore),
            onPressed: _busy ? null : _restoreFromCsv,
          ),
          IconButton(
            tooltip: 'Exportar a CSV',
            icon: const Icon(Icons.save_alt),
            onPressed: _busy ? null : _exportCsv,
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ⭐⭐⭐ FOTO EN CÍRCULO + BOTÓN ⭐⭐⭐
            Column(
              children: [
                // 🔵 FOTO CIRCULAR
                CircleAvatar(
                  radius: 70,
                  backgroundColor: Colors.orange[200],
                  backgroundImage: _imagenMascota != null
                      ? FileImage(_imagenMascota!)
                      : null,
                  child: _imagenMascota == null
                      ? const Icon(Icons.pets, size: 60, color: Colors.white)
                      : null,
                ),

                const SizedBox(height: 12),

                // BOTÓN PARA TOMAR FOTO
                ElevatedButton.icon(
                  onPressed: _tomarFoto,
                  icon: const Icon(Icons.camera_alt, color: Colors.white),
                  label: const Text(
                    "Tomar Foto",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // ------------------- FORMULARIO -------------------
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(nombreCtrl, "Nombre", Icons.pets),
                  _buildTextField(especieCtrl, "Especie", Icons.bug_report),
                  _buildTextField(razaCtrl, "Raza", Icons.all_inclusive),
                  _buildTextField(
                    edadCtrl,
                    "Edad",
                    Icons.calendar_today,
                    isNumber: true,
                  ),
                  _buildTextField(sexoCtrl, "Sexo", Icons.male),

                  const SizedBox(height: 12),

                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8.0),
                      child: LinearProgressIndicator(),
                    ),

                  ElevatedButton(
                    onPressed: _guardarMascota,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                    ),
                    child: Text(
                      _idMascotaEditando == null
                          ? "Guardar Mascota"
                          : "Actualizar Mascota",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ------------------- LISTA -------------------
            Expanded(
              child: _mascotas.isEmpty
                  ? const Center(child: Text("No hay mascotas registradas"))
                  : ListView.builder(
                      itemCount: _mascotas.length,
                      itemBuilder: (context, index) {
                        final mascota = _mascotas[index];
                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.pets,
                              color: Colors.redAccent,
                            ),
                            title: Text(mascota["nombre"]!),
                            subtitle: Text(
                              "Especie: ${mascota["especie"]}, Raza: ${mascota["raza"]}, Edad: ${mascota["edad"]}, Sexo: ${mascota["sexo"]}",
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blueAccent,
                                  ),
                                  onPressed: () => _editarMascota(mascota),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () => _eliminarMascota(
                                    int.parse(mascota["id"]!),
                                    mascota["nombre"]!,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.redAccent),
          filled: true,
          fillColor: Colors.orange[50],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
        validator: (value) =>
            value == null || value.isEmpty ? "Campo requerido" : null,
      ),
    );
  }
}
