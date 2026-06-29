import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/partido.dart';

class FormPartidoScreen extends StatefulWidget {
  const FormPartidoScreen({super.key});

  @override
  State<FormPartidoScreen> createState() => _FormPartidoScreenState();
}

class _FormPartidoScreenState extends State<FormPartidoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _rivalController = TextEditingController();
  final _lugarController = TextEditingController();
  final _torneoController = TextEditingController();
  
  String? _selectedTorneo = 'Amistoso';
  bool _isOtroTorneo = false;

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 16, minute: 0);

  @override
  void dispose() {
    _rivalController.dispose();
    _lugarController.dispose();
    _torneoController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2026),
      lastDate: DateTime(2028),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00FF88),
              onPrimary: Colors.white,
              surface: Color(0xFF2B2B2B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00FF88),
              onPrimary: Colors.white,
              surface: Color(0xFF2B2B2B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _savePartido() async {
    if (_formKey.currentState!.validate()) {
      final appState = Provider.of<AppProvider>(context, listen: false);

      final dateStr = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
      final timeStr = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

      final nuevoPartido = Partido(
        rival: _rivalController.text.trim(),
        lugar: _lugarController.text.trim(),
        torneo: _isOtroTorneo ? _torneoController.text.trim() : _selectedTorneo!,
        fecha: dateStr,
        hora: timeStr,
        golesFavor: 0,
        golesContra: 0,
        finalizado: false,
      );

      final success = await appState.addPartido(nuevoPartido);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Partido programado correctamente.')),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error al programar el partido.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppProvider>(context);
    final dateText = '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';
    final timeText = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

    // Preparar lista de torneos
    final List<String> listTorneos = appState.campeonatos.map((c) => c.nombre).toList();
    if (!listTorneos.contains('Amistoso')) listTorneos.add('Amistoso');
    if (!listTorneos.contains('Otro')) listTorneos.add('Otro');

    if (!listTorneos.contains(_selectedTorneo)) {
      _selectedTorneo = 'Amistoso';
    }

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Programar Partido', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Detalles del Encuentro',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 20),

              // Oponente
              TextFormField(
                controller: _rivalController,
                style: const TextStyle(color: Colors.white),
                decoration: _buildInputDeco('Club Oponente / Rival', Icons.sports_soccer),
                validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese el rival' : null,
              ),
              const SizedBox(height: 20),

              // Torneo / Campeonato Dropdown
              DropdownButtonFormField<String>(
                value: _selectedTorneo,
                dropdownColor: const Color(0xFF2B2B2B),
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: _buildInputDeco('Campeonato / Torneo', Icons.emoji_events),
                items: listTorneos.map((torneoName) {
                  return DropdownMenuItem(
                    value: torneoName,
                    child: Text(torneoName),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedTorneo = val;
                    _isOtroTorneo = val == 'Otro';
                  });
                },
              ),
              const SizedBox(height: 20),

              // Si es Otro, mostrar campo de texto
              if (_isOtroTorneo) ...[
                TextFormField(
                  controller: _torneoController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _buildInputDeco('Especificar nombre del torneo', Icons.edit),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese el torneo' : null,
                ),
                const SizedBox(height: 20),
              ],

              // Lugar
              TextFormField(
                controller: _lugarController,
                style: const TextStyle(color: Colors.white),
                decoration: _buildInputDeco('Sede / Estadio / Cancha', Icons.pin_drop),
                validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese el lugar' : null,
              ),
              const SizedBox(height: 25),

              // Fecha & Hora Pickers
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B2B2B),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Fecha', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 11)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today, color: Color(0xFF00FF88), size: 16),
                                const SizedBox(width: 8),
                                Text(dateText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: _selectTime,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B2B2B),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Hora', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 11)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.access_time, color: Color(0xFF00FF88), size: 16),
                                const SizedBox(width: 8),
                                Text(timeText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Botón Guardar
              ElevatedButton(
                onPressed: _savePartido,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00FF88),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                ),
                child: const Text(
                  'PROGRAMAR ENCUENTRO',
                  style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFFFFFFFF)),
      prefixIcon: Icon(icon, color: const Color(0xFF00FF88)),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFF00FF88), width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      filled: true,
      fillColor: const Color(0xFF2B2B2B),
    );
  }
}
