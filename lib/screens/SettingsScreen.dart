import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  File? _profileImage;

  // 🔹 Datos de usuario editables
  String _nombre = 'Ingresa un nombre';
  String _edad = '';
  String _domicilio = '';

  late TextEditingController _nombreCtrl;
  late TextEditingController _edadCtrl;
  late TextEditingController _domicilioCtrl;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: _nombre);
    _edadCtrl = TextEditingController(text: _edad);
    _domicilioCtrl = TextEditingController(text: _domicilio);
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _edadCtrl.dispose();
    _domicilioCtrl.dispose();
    super.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
      _showSnack('Foto de perfil actualizada');
    }
  }

  // 🔹 Diálogo para editar la información del usuario
  Future<void> _editarInfoUsuario() async {
    _nombreCtrl.text = _nombre;
    _edadCtrl.text = _edad;
    _domicilioCtrl.text = _domicilio;

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Editar información'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nombreCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _edadCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Edad',
                    prefixIcon: Icon(Icons.cake),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _domicilioCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Domicilio',
                    prefixIcon: Icon(Icons.home),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _nombre = _nombreCtrl.text.trim().isEmpty
                      ? _nombre
                      : _nombreCtrl.text.trim();
                  _edad = _edadCtrl.text.trim().isEmpty
                      ? _edad
                      : _edadCtrl.text.trim();
                  _domicilio = _domicilioCtrl.text.trim().isEmpty
                      ? _domicilio
                      : _domicilioCtrl.text.trim();
                });
                Navigator.of(ctx).pop();
                _showSnack('Información actualizada');
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = const Color(0xFFFFE4C7); // durazno suave
    final cardColor = const Color(0xFFFFF7E9); // crema
    final accentColor = const Color(0xFFE53935); // rojo principal

    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          // 👈 ahora toda la pantalla hace scroll
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- ENCABEZADO ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).maybePop(),
                        borderRadius: BorderRadius.circular(30),
                        child: CircleAvatar(
                          backgroundColor: Colors.black87,
                          radius: 20,
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Configuración',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.settings, size: 30, color: Colors.black87),
                ],
              ),
              const SizedBox(height: 16),

              // ---------- PERFIL ----------
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickProfileImage,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 55,
                            backgroundColor: Colors.grey[300],
                            backgroundImage: _profileImage != null
                                ? FileImage(_profileImage!)
                                : null,
                            child: _profileImage == null
                                ? const Icon(
                                    Icons.pets,
                                    size: 48,
                                    color: Colors.grey,
                                  )
                                : null,
                          ),
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.edit,
                              size: 18,
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber[300],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _nombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _editarInfoUsuario,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD2B4FF),
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      child: const Text('Editar Perfil'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ---------- INFORMACIÓN DE USUARIO ----------
              Row(
                children: [
                  Icon(Icons.article, color: accentColor),
                  const SizedBox(width: 6),
                  const Text(
                    'Información de usuario',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black87, width: 1),
                ),
                child: Text(
                  'Nombre: $_nombre\n'
                  'Edad: $_edad\n'
                  'Domicilio: $_domicilio',
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // ---------- CUENTA (EMAIL) ----------
              Row(
                children: [
                  Icon(Icons.account_circle, color: accentColor),
                  const SizedBox(width: 6),
                  const Text(
                    'Cuenta',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black54, width: 1),
                ),
                child: Text(
                  'Correo: ${user?.email ?? "No disponible"}\n'
                  'Estado: Cuenta activa',
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ),

              const SizedBox(height: 18),

              // ---------- NOTIFICACIONES ----------
              const Text(
                'Notificaciones de la app',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black54, width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Permitir notificaciones',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Switch(
                      value: _notificationsEnabled,
                      activeColor: Colors.green,
                      onChanged: (value) {
                        setState(() => _notificationsEnabled = value);
                        _showSnack(
                          value
                              ? 'Notificaciones activadas'
                              : 'Notificaciones desactivadas',
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ---------- PREFERENCIAS GENERALES ----------
              const Text(
                'Preferencias generales',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black54, width: 1),
                ),
                child: Column(
                  children: const [
                    /*ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.language),
                      title: Text('Idioma de la app'),
                      subtitle: Text('Español (MX)'),
                    ),
                    Divider(),*/
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.info_outline),
                      title: Text('Acerca de PetBuddy'),
                      subtitle: Text('Versión 1.0.0 (prototipo académico)'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ---------- CERRAR SESIÓN ----------
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _logout(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: const Text('Cerrar Sesión'),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
