import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/app_provider.dart';
import '../../models/jugador.dart';

class FormJugadorScreen extends StatefulWidget {
  final Jugador? jugador;

  const FormJugadorScreen({super.key, this.jugador});

  @override
  State<FormJugadorScreen> createState() => _FormJugadorScreenState();
}

class _FormJugadorScreenState extends State<FormJugadorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _apellidoController;
  late TextEditingController _numeroController;
  late TextEditingController _telefonoController;

  String _posPrincipal = 'DEL';
  String _posSecundaria = 'MCO';
  String _estado = 'Activo';
  String _fotoPath = '';
  String _countryCode = '+593'; // Ecuador por defecto
  bool _juvenil = false;

  // Códigos de país más usados en Latinoamérica y el mundo
  static const List<Map<String, String>> _countryCodes = [
    {'flag': '�🇨', 'name': 'Ecuador',     'code': '+593'},
    {'flag': '�🇲🇽', 'name': 'México',      'code': '+52'},
    {'flag': '🇺🇸', 'name': 'EE.UU.',      'code': '+1'},
    {'flag': '🇨🇴', 'name': 'Colombia',    'code': '+57'},
    {'flag': '🇦🇷', 'name': 'Argentina',   'code': '+54'},
    {'flag': '🇨🇱', 'name': 'Chile',       'code': '+56'},
    {'flag': '🇵🇪', 'name': 'Perú',        'code': '+51'},
    {'flag': '🇻🇪', 'name': 'Venezuela',   'code': '+58'},
    {'flag': '🇧🇷', 'name': 'Brasil',      'code': '+55'},
    {'flag': '🇨🇷', 'name': 'Costa Rica',  'code': '+506'},
    {'flag': '🇬🇹', 'name': 'Guatemala',   'code': '+502'},
    {'flag': '🇪🇸', 'name': 'España',      'code': '+34'},
    {'flag': '🇩🇪', 'name': 'Alemania',    'code': '+49'},
    {'flag': '🇫🇷', 'name': 'Francia',     'code': '+33'},
    {'flag': '🇮🇹', 'name': 'Italia',      'code': '+39'},
    {'flag': '🇬🇧', 'name': 'R. Unido',    'code': '+44'},
  ];

  final List<String> _posiciones = ['POR', 'DFC', 'LD', 'LI', 'MC', 'MCO', 'EI', 'ED', 'DEL'];
  final List<String> _estados = ['Activo', 'Lesionado', 'Suspendido', 'Inactivo'];

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final j = widget.jugador;
    _nombreController = TextEditingController(text: j?.nombre ?? '');
    _apellidoController = TextEditingController(text: j?.apellido ?? '');
    _numeroController = TextEditingController(text: j != null ? '${j.numero}' : '');
    // Separar el código de país del número si el teléfono ya existe
    String telefonoInicial = j?.telefono ?? '';
    if (telefonoInicial.startsWith('+')) {
      // Intentamos detectar el código de país guardado
      for (final cc in _countryCodes) {
        if (telefonoInicial.startsWith(cc['code']!)) {
          _countryCode = cc['code']!;
          telefonoInicial = telefonoInicial.substring(cc['code']!.length).trim();
          break;
        }
      }
    } else if (telefonoInicial.startsWith('52') && telefonoInicial.length == 12) {
      _countryCode = '+52';
      telefonoInicial = telefonoInicial.substring(2);
    }
    _telefonoController = TextEditingController(text: telefonoInicial);

    if (j != null) {
      _posPrincipal = _posiciones.contains(j.posicionPrincipal) ? j.posicionPrincipal : 'DEL';
      _posSecundaria = _posiciones.contains(j.posicionSecundaria) ? j.posicionSecundaria : _posPrincipal;
      _estado = j.estado;
      _fotoPath = j.foto;
      _juvenil = j.juvenil;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _numeroController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _pickAndCropImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source, imageQuality: 85);
      if (pickedFile == null) return;

      // Crop the image
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Recortar Foto del Jugador',
            toolbarColor: const Color(0xFF2B2B2B),
            toolbarWidgetColor: Colors.white,
            backgroundColor: const Color(0xFF111111),
            activeControlsWidgetColor: const Color(0xFF00FF88),
            cropStyle: CropStyle.circle,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Recortar Foto',
            cropStyle: CropStyle.circle,
            aspectRatioLockEnabled: true,
          ),
        ],
      );

      if (croppedFile == null) return;

      // Save the cropped image to app documents
      final appDocDir = await getApplicationDocumentsDirectory();
      final folderPath = p.join(appDocDir.path, 'jugadores');
      final playersFolder = Directory(folderPath);

      if (!await playersFolder.exists()) {
        await playersFolder.create(recursive: true);
      }

      final fileName = 'jugador_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedImageLocalPath = p.join(folderPath, fileName);

      final File croppedImageFile = File(croppedFile.path);
      await croppedImageFile.copy(savedImageLocalPath);

      setState(() {
        _fotoPath = savedImageLocalPath;
      });
    } catch (e) {
      debugPrint('Error al capturar/recortar imagen: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al procesar la imagen. Intente de nuevo.')),
        );
      }
    }
  }

  void _saveJugador() async {
    Provider.of<AppProvider>(context, listen: false).playClickSound();
    if (_formKey.currentState!.validate()) {
      final appState = Provider.of<AppProvider>(context, listen: false);

      final nuevoJugador = Jugador(
        id: widget.jugador?.id,
        nombre: _nombreController.text.trim(),
        apellido: _apellidoController.text.trim(),
        numero: int.parse(_numeroController.text.trim()),
        posicionPrincipal: _posPrincipal,
        posicionSecundaria: _posSecundaria,
        foto: _fotoPath,
        estado: _estado,
        telefono: _telefonoController.text.trim().isEmpty
            ? ''
            : '$_countryCode${_telefonoController.text.trim().replaceAll(RegExp(r'[\s\-]'), '')}',
        goles: widget.jugador?.goles ?? 0,
        asistencias: widget.jugador?.asistencias ?? 0,
        amarillas: widget.jugador?.amarillas ?? 0,
        rojas: widget.jugador?.rojas ?? 0,
        jugados: widget.jugador?.jugados ?? 0,
        ausentes: widget.jugador?.ausentes ?? 0,
        juvenil: _juvenil,
      );

      bool success;
      if (widget.jugador == null) {
        success = await appState.addJugador(nuevoJugador);
      } else {
        success = await appState.editJugador(nuevoJugador);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(widget.jugador == null ? 'Jugador registrado correctamente.' : 'Jugador actualizado correctamente.')),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error al guardar el jugador. Por favor intente de nuevo.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.jugador != null;
    final hasPhoto = _fotoPath.isNotEmpty && File(_fotoPath).existsSync();

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        title: Text(isEditing ? 'Editar Jugador' : 'Registrar Jugador', style: const TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Foto del Jugador (Interactive Avatar)
              Center(
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: hasPhoto ? const Color(0xFF00FF88) : Colors.white24,
                          width: 3,
                        ),
                        boxShadow: hasPhoto
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF00FF88).withValues(alpha: 0.3),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: const Color(0xFF2B2B2B),
                        backgroundImage: hasPhoto ? FileImage(File(_fotoPath)) : null,
                        child: !hasPhoto
                            ? const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.person, size: 40, color: Color(0xFFFFFFFF)),
                                  SizedBox(height: 4),
                                  Text('Agregar foto', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 9)),
                                ],
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF00FF88),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00FF88).withValues(alpha: 0.4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                          onPressed: _showPhotoOptions,
                        ),
                      ),
                    ),
                    if (hasPhoto)
                      Positioned(
                        left: 0,
                        bottom: 0,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.close, color: Colors.white, size: 16),
                            iconSize: 16,
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              setState(() {
                                _fotoPath = '';
                              });
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Nombre
              TextFormField(
                controller: _nombreController,
                style: const TextStyle(color: Colors.white),
                textCapitalization: TextCapitalization.words,
                decoration: _buildInputDeco('Nombre', Icons.person),
                validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese el nombre' : null,
                onChanged: (val) => Provider.of<AppProvider>(context, listen: false).playClickSound(),
              ),
              const SizedBox(height: 20),

              // Apellido
              TextFormField(
                controller: _apellidoController,
                style: const TextStyle(color: Colors.white),
                textCapitalization: TextCapitalization.words,
                decoration: _buildInputDeco('Apellido', Icons.badge),
                validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese el apellido' : null,
                onChanged: (val) => Provider.of<AppProvider>(context, listen: false).playClickSound(),
              ),
              const SizedBox(height: 20),

              // Número Camiseta
              TextFormField(
                controller: _numeroController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: _buildInputDeco('Número de Camiseta', Icons.numbers),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Ingrese el número';
                  final num = int.tryParse(val.trim());
                  if (num == null) return 'Ingrese un número válido';
                  if (num < 0) return 'El número no puede ser negativo';
                  return null;
                },
                onChanged: (val) => Provider.of<AppProvider>(context, listen: false).playClickSound(),
              ),
              const SizedBox(height: 20),

              // Teléfono con selector de código de país
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Teléfono (opcional)', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      // Selector de código de país
                      GestureDetector(
                        onTap: () {
                          Provider.of<AppProvider>(context, listen: false).playClickSound();
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: const Color(0xFF2B2B2B),
                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                            builder: (ctx) => ListView(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              children: [
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                  child: Text('Seleccionar código de país', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                ),
                                const Divider(color: Colors.white12),
                                ..._countryCodes.map((cc) => ListTile(
                                  leading: Text(cc['flag']!, style: const TextStyle(fontSize: 24)),
                                  title: Text('${cc["name"]} (${cc["code"]})', style: const TextStyle(color: Colors.white)),
                                  trailing: _countryCode == cc['code']
                                      ? const Icon(Icons.check_circle, color: Color(0xFF00FF88))
                                      : null,
                                  onTap: () {
                                    setState(() => _countryCode = cc['code']!);
                                    Navigator.pop(ctx);
                                  },
                                )),
                              ],
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2B2B2B),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF00FF88).withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _countryCodes.firstWhere((c) => c['code'] == _countryCode, orElse: () => _countryCodes[0])['flag']!,
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(width: 6),
                              Text(_countryCode, style: const TextStyle(color: Color(0xFF00FF88), fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_drop_down, color: Color(0xFF00FF88), size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Campo número local
                      Expanded(
                        child: TextFormField(
                          controller: _telefonoController,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9\s\-]'))],
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Número local',
                            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                            filled: true,
                            fillColor: const Color(0xFF2B2B2B),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFF00FF88)),
                            ),
                          ),
                          onChanged: (val) => Provider.of<AppProvider>(context, listen: false).playClickSound(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Botón llamar
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF00FF88).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF00FF88).withValues(alpha: 0.3)),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.call, color: Color(0xFF00FF88)),
                          tooltip: 'Llamar',
                          onPressed: () async {
                            Provider.of<AppProvider>(context, listen: false).playClickSound();
                            final num = _telefonoController.text.trim();
                            if (num.isEmpty) return;
                            final full = '$_countryCode${num.replaceAll(RegExp(r'[\s\-]'), '')}';
                            final uri = Uri(scheme: 'tel', path: full);
                            if (await canLaunchUrl(uri)) await launchUrl(uri);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Posición Principal', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 12)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2B2B2B),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              dropdownColor: const Color(0xFF2B2B2B),
                              value: _posPrincipal,
                              isExpanded: true,
                              style: const TextStyle(color: Colors.white),
                              items: _posiciones
                                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  _posPrincipal = val!;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Posición Secundaria', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 12)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2B2B2B),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              dropdownColor: const Color(0xFF2B2B2B),
                              value: _posSecundaria,
                              isExpanded: true,
                              style: const TextStyle(color: Colors.white),
                              items: _posiciones
                                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  _posSecundaria = val!;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Juvenil
              SwitchListTile(
                title: const Text('¿Es juvenil?', style: TextStyle(color: Colors.white, fontSize: 14)),
                subtitle: const Text('Marca si el jugador pertenece a la categoría juvenil', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 11)),
                value: _juvenil,
                activeColor: const Color(0xFF00FF88),
                activeTrackColor: const Color(0xFF00FF88).withValues(alpha: 0.35),
                contentPadding: EdgeInsets.zero,
                onChanged: (val) {
                  setState(() {
                    _juvenil = val;
                  });
                },
              ),
              const SizedBox(height: 10),

              // Estado
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Estado del Jugador', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 12)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B2B2B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: const Color(0xFF2B2B2B),
                        value: _estado,
                        isExpanded: true,
                        style: const TextStyle(color: Colors.white),
                        items: _estados
                            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            _estado = val!;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Botón Guardar
              ElevatedButton(
                onPressed: _saveJugador,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00FF88),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                ),
                child: Text(
                  isEditing ? 'GUARDAR CAMBIOS' : 'REGISTRAR JUGADOR',
                  style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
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
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      filled: true,
      fillColor: const Color(0xFF2B2B2B),
    );
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2B2B2B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Text(
                  'Seleccionar Foto',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'La imagen se recortará automáticamente',
                  style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 12),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.photo_library, color: Color(0xFF3B82F6)),
                  ),
                  title: const Text('Elegir de Galería', style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Selecciona una foto existente', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 11)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickAndCropImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00FF88).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.camera_alt, color: Color(0xFF00FF88)),
                  ),
                  title: const Text('Tomar Foto', style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Capturar con la cámara', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 11)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickAndCropImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}
