import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:translator/translator.dart';

import '../database/bd_mascotas.dart';
import '../models/mascota_model.dart';

import 'agregar_mascota_screen.dart';
import 'login_screen.dart';
import 'mascota_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _dato =
      'Presiona el botón para obtener un dato curioso sobre animales 🐱';
  final translator = GoogleTranslator();
  final List<String> _listaDatos = [];

  // Lista de mascotas desde la BD
  List<Mascota> _mascotas = [];

  @override
  void initState() {
    super.initState();
    _cargarMascotas();
  }

  Future<void> _cargarMascotas() async {
    final mascotasBD = await BDMascotas.obtenerMascotas();
    if (!mounted) return;
    setState(() {
      _mascotas = mascotasBD;
    });
  }

  Future<void> _consultarDatos() async {
    final url = Uri.parse('https://catfact.ninja/fact');
    try {
      final respuesta = await http.get(url);

      if (respuesta.statusCode == 200) {
        final data = jsonDecode(respuesta.body);
        final fact = data['fact'];

        final traducido = await translator.translate(fact, to: 'es');

        setState(() {
          _dato = traducido.text;
          _listaDatos.insert(0, traducido.text);
        });
      } else {
        setState(() {
          _dato = 'Error al obtener datos. Código: ${respuesta.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _dato = 'Error de conexión: $e';
      });
    }
  }

  // Tarjeta de una mascota (clicable para ver detalle)
  Widget _buildMascotaCard(Mascota mascota) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MascotaDetailScreen(mascota: mascota),
          ),
        );
      },
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              blurRadius: 4,
              offset: Offset(0, 2),
              color: Colors.black26,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Container(
                height: 80,
                color: Colors.orange[200],
                child: const Icon(Icons.pets, size: 40, color: Colors.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 6.0,
              ),
              child: Text(
                mascota.nombre,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tarjeta para agregar nueva mascota
  Widget _buildAgregarMascotaCard() {
    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AgregarMascotaScreen()),
        );
        _cargarMascotas(); // recargar al regresar
      },
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.orange[200],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.redAccent, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.add_circle, size: 40, color: Colors.redAccent),
            SizedBox(height: 6),
            Text(
              'Agregar\nnuevo',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[100],
      appBar: AppBar(
        title: const Text("Inicio"),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- SECCIÓN MASCOTAS ----------
            const Text(
              'MASCOTAS',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 130,
              child: _mascotas.isEmpty
                  ? Row(
                      children: [
                        _buildAgregarMascotaCard(),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Aún no tienes mascotas registradas.\nAgrega la primera.',
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount:
                          _mascotas.length + 1, // +1 para la tarjeta "Agregar"
                      itemBuilder: (context, index) {
                        if (index == _mascotas.length) {
                          return _buildAgregarMascotaCard();
                        }
                        final mascota = _mascotas[index];
                        return _buildMascotaCard(mascota);
                      },
                    ),
            ),

            const SizedBox(height: 24),

            // ---------- DATO CURIOSO ----------
            const Text(
              'Dato curioso',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                _dato,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                onPressed: _consultarDatos,
                icon: const Icon(Icons.cloud_download),
                label: const Text("Consultar Dato"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              "Datos consultados:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // ---------- LISTA DE DATOS ----------
            Expanded(
              child: _listaDatos.isEmpty
                  ? const Center(
                      child: Text(
                        "Aquí aparecerán los datos consultados",
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _listaDatos.length,
                      itemBuilder: (context, index) {
                        return Card(
                          color: Colors.white,
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.pets,
                              color: Colors.redAccent,
                            ),
                            title: Text(_listaDatos[index]),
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
}
