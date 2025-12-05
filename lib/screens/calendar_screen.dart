import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  // fecha -> lista de citas
  final Map<DateTime, List<String>> _events = {};

  int? _selectedCitaIndex;

  DateTime _normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  List<String> get _citasDelDia {
    final key = _normalizeDate(_selectedDay ?? _focusedDay);
    return _events[key] ?? <String>[];
  }

  void _mostrarSnackBar(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _agregarCitaDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Agregar nueva cita'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Ej. Vacunación – 6 Septiembre 12:00 PM',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final texto = controller.text.trim();
                if (texto.isEmpty) return;

                final key = _normalizeDate(_selectedDay ?? _focusedDay);
                setState(() {
                  final lista = _events[key] ?? <String>[];
                  lista.add(texto);
                  _events[key] = lista;
                  _selectedCitaIndex = null;
                });

                Navigator.of(ctx).pop();
                _mostrarSnackBar('Cita agregada');
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void _modificarCitaDialog() {
    if (_selectedCitaIndex == null) {
      _mostrarSnackBar('Selecciona primero una cita para modificarla');
      return;
    }

    final key = _normalizeDate(_selectedDay ?? _focusedDay);
    final lista = _events[key];
    if (lista == null || lista.isEmpty) return;

    final controller = TextEditingController(text: lista[_selectedCitaIndex!]);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Modificar cita'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Editar descripción de la cita',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final texto = controller.text.trim();
                if (texto.isEmpty) return;

                setState(() {
                  lista[_selectedCitaIndex!] = texto;
                  _events[key] = lista;
                });

                Navigator.of(ctx).pop();
                _mostrarSnackBar('Cita modificada');
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void _eliminarCita(int index) {
    final key = _normalizeDate(_selectedDay ?? _focusedDay);
    final lista = _events[key];
    if (lista == null || lista.isEmpty) return;

    final citaEliminada = lista[index];

    setState(() {
      lista.removeAt(index);
      if (lista.isEmpty) {
        _events.remove(key);
      } else {
        _events[key] = lista;
      }
      _selectedCitaIndex = null;
    });

    _mostrarSnackBar('Cita eliminada: $citaEliminada');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[100],
      body: SafeArea(
        child: Padding(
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
                          backgroundColor: Colors.black,
                          radius: 20,
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Calendario',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const Icon(
                    Icons.calendar_month,
                    size: 32,
                    color: Colors.redAccent,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ---------- CALENDARIO ----------
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 6,
                      offset: Offset(0, 3),
                      color: Colors.black26,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(8),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2035, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  calendarFormat: CalendarFormat.month,
                  headerStyle: const HeaderStyle(
                    titleCentered: true,
                    formatButtonVisible: false,
                  ),
                  calendarStyle: CalendarStyle(
                    todayDecoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                    markerDecoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                  ),
                  eventLoader: (day) {
                    final key = _normalizeDate(day);
                    return _events[key] ?? <String>[];
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                      _selectedCitaIndex = null;
                    });
                  },
                ),
              ),

              const SizedBox(height: 12),

              // ---------- BOTÓN AGREGAR ----------
              Center(
                child: ElevatedButton(
                  onPressed: _agregarCitaDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow[600],
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 12,
                    ),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  child: const Text('Agregar nueva cita'),
                ),
              ),

              const SizedBox(height: 16),

              // ---------- TÍTULO CITAS ----------
              Row(
                children: const [
                  Icon(Icons.event_note, size: 28, color: Colors.blueAccent),
                  SizedBox(width: 8),
                  Text(
                    'Citas',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // ---------- LISTA CITAS DEL DÍA ----------
              Expanded(
                child: _citasDelDia.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay citas para este día',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _citasDelDia.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final isSelected = _selectedCitaIndex == index;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedCitaIndex = index;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange[400],
                                borderRadius: BorderRadius.circular(20),
                                border: isSelected
                                    ? Border.all(color: Colors.black, width: 2)
                                    : null,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.pets, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _citasDelDia[index],
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.white,
                                    ),
                                    onPressed: () => _eliminarCita(index),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 6),

              // ---------- BOTÓN MODIFICAR ----------
              Center(
                child: ElevatedButton(
                  onPressed: _citasDelDia.isEmpty ? null : _modificarCitaDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow[600],
                    disabledBackgroundColor: Colors.yellow[200],
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 12,
                    ),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  child: const Text('Modificar cita'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
