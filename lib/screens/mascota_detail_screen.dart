import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/mascota_model.dart';
import 'agregar_mascota_screen.dart';

class MascotaDetailScreen extends StatefulWidget {
  final Mascota mascota;

  const MascotaDetailScreen({super.key, required this.mascota});

  @override
  State<MascotaDetailScreen> createState() => _MascotaDetailScreenState();
}

class _MascotaDetailScreenState extends State<MascotaDetailScreen> {
  final TextEditingController _notasCtrl = TextEditingController();

  SharedPreferences? _prefs;
  late String _notasKey;

  @override
  void initState() {
    super.initState();
    _initNotas();
  }

  Future<void> _initNotas() async {
    // Clave única por mascota (si no hay id, usamos el nombre)
    _notasKey = 'notas_mascota_${widget.mascota.id ?? widget.mascota.nombre}';

    _prefs = await SharedPreferences.getInstance();
    final textoGuardado = _prefs!.getString(_notasKey) ?? '';

    setState(() {
      _notasCtrl.text = textoGuardado;
    });
  }

  @override
  void dispose() {
    _notasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mascota = widget.mascota;

    final bgColor = const Color(0xFFFFE4C7); // durazno suave
    final cardColor = const Color(0xFFFFF7E9); // crema
    const accent = Colors.redAccent;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: accent,
        title: const Text('Detalle de mascota'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar mascota',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AgregarMascotaScreen(mascotaParaEditar: mascota),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- ENCABEZADO BONITO ----------
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFA726), Color(0xFFFF7043)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 6,
                      offset: Offset(0, 3),
                      color: Colors.black26,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      child: const Icon(
                        Icons.pets,
                        size: 40,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mascota.nombre,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            mascota.especie,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.tag,
                                      size: 16,
                                      color: Colors.black87,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'ID: ${mascota.id ?? "-"}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // ---------- FICHA GENERAL ----------
              const Text(
                'Ficha general',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.black87, width: 1),
                ),
                child: Column(
                  children: [
                    _infoRowIcon(
                      icon: Icons.pets,
                      label: 'Nombre',
                      value: mascota.nombre,
                    ),
                    const SizedBox(height: 10),
                    _infoRowIcon(
                      icon: Icons.category,
                      label: 'Especie',
                      value: mascota.especie,
                    ),
                    const SizedBox(height: 10),
                    _infoRowIcon(
                      icon: Icons.badge,
                      label: 'Raza',
                      value: mascota.raza,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ---------- MINI TARJETAS: EDAD Y SEXO ----------
              Row(
                children: [
                  Expanded(
                    child: _miniStatCard(
                      color: const Color(0xFFFFF3E0),
                      icon: Icons.cake,
                      title: 'Edad',
                      value: mascota.edad,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _miniStatCard(
                      color: const Color(0xFFE8F5E9),
                      icon: Icons.male,
                      title: 'Sexo',
                      value: mascota.sexo,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // ---------- SECCIÓN NOTAS (EDITABLE + PERSISTENTE) ----------
              const Text(
                'Notas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black54, width: 0.8),
                ),
                child: TextField(
                  controller: _notasCtrl,
                  maxLines: 4,
                  onChanged: (value) {
                    if (_prefs != null) {
                      _prefs!.setString(_notasKey, value);
                    }
                  },
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText:
                        'Escribe aquí notas importantes sobre la mascota.\n'
                        'Por ejemplo: comportamiento, alimentación, cuidados, etc.',
                  ),
                ),
              ),

              const SizedBox(height: 26),

              // ---------- BOTÓN EDITAR GRANDE ----------
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AgregarMascotaScreen(mascotaParaEditar: mascota),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar información'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------- WIDGETS AUXILIARES -------

  Widget _infoRowIcon({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 22, color: Colors.redAccent),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 15))),
      ],
    );
  }

  Widget _miniStatCard({
    required Color color,
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black54, width: 0.8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            child: Icon(icon, size: 20, color: Colors.black87),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
