import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as excel;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/app_provider.dart';
import '../../models/jugador.dart';
import '../../widgets/glass_card.dart';
import 'form_jugador.dart';

class ListJugadoresScreen extends StatefulWidget {
  const ListJugadoresScreen({super.key});

  @override
  State<ListJugadoresScreen> createState() => _ListJugadoresScreenState();
}

class _ListJugadoresScreenState extends State<ListJugadoresScreen> {
  String _searchQuery = '';
  String _posFilter = 'Todos';
  String _stateFilter = 'Todos';
  bool _selectionMode = false;
  Set<int> _selectedIds = {};  // ✅ Para rastrear jugadores seleccionados

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppProvider>(context);
    
    // Lista filtrada
    final listFiltered = appState.jugadores.where((j) {
      final matchesSearch = '${j.nombre} ${j.apellido}'.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          j.numero.toString().contains(_searchQuery);
      final matchesPos = _posFilter == 'Todos' || j.posicionPrincipal == _posFilter;
      final matchesState = _stateFilter == 'Todos' || j.estado == _stateFilter;
      return matchesSearch && matchesPos && matchesState;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        title: _selectionMode
            ? Text('${_selectedIds.length} seleccionados', style: const TextStyle(color: Colors.white))
            : const Text('Catálogo de Jugadores', style: TextStyle(color: Colors.white)),
        leading: _selectionMode
            ? IconButton(
                icon: const Icon(Icons.close, color: Colors.white70),
                onPressed: () {
                  setState(() {
                    _selectionMode = false;
                    _selectedIds.clear();
                  });
                },
              )
            : null,
        actions: [
          // ✅ Botón para activar modo selección
          if (!_selectionMode)
            IconButton(
              icon: const Icon(Icons.check_circle_outline, color: Colors.amber),
              tooltip: 'Modo selección múltiple',
              onPressed: () {
                setState(() {
                  _selectionMode = true;
                  _selectedIds.clear();
                });
              },
            ),
          
          // ✅ Botón para borrar seleccionados (solo en modo selección)
          if (_selectionMode && _selectedIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete, color: Color(0xFFEF4444)),
              tooltip: 'Borrar seleccionados',
              onPressed: () {
                _deleteSelectedPlayers();
              },
            ),
          
          if (!_selectionMode) ...[
            IconButton(
              icon: const Icon(Icons.table_view, color: Color(0xFF00FF88)),
              tooltip: 'Exportar jugadores a Excel',
              onPressed: () {
                Provider.of<AppProvider>(context, listen: false).playClickSound();
                _exportPlayersToExcel(appState.jugadores);
              },
            ),
            IconButton(
              icon: const Icon(Icons.picture_as_pdf, color: Color(0xFF00FF88)),
              tooltip: 'Exportar jugadores a PDF',
              onPressed: () {
                Provider.of<AppProvider>(context, listen: false).playClickSound();
                _exportPlayersToPdf(appState.jugadores);
              },
            ),
            IconButton(
              icon: const Icon(Icons.upload_file, color: Colors.amber),
              tooltip: 'Importar desde Excel/CSV',
              onPressed: () {
                Provider.of<AppProvider>(context, listen: false).playClickSound();
                _importCSV();
              },
            ),
            IconButton(
              icon: const Icon(Icons.add, color: Color(0xFF00FF88)),
              onPressed: () {
                Provider.of<AppProvider>(context, listen: false).playClickSound();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FormJugadorScreen()),
                );
              },
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // Filtros
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFF2B2B2B),
            child: Column(
              children: [
                // Barra de Búsqueda
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre o número...',
                    hintStyle: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 13),
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF00FF88), size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF111111),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                ),
                const SizedBox(height: 10),
                // Dropdowns de Filtro
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111111),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            dropdownColor: const Color(0xFF2B2B2B),
                            value: _posFilter,
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                            items: ['Todos', 'POR', 'DFC', 'LD', 'LI', 'MC', 'MCO', 'EI', 'ED', 'DEL']
                                .map((pos) => DropdownMenuItem(value: pos, child: Text('Pos: $pos')))
                                .toList(),
                            onChanged: (val) {
                              setState(() {
                                _posFilter = val!;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111111),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            dropdownColor: const Color(0xFF2B2B2B),
                            value: _stateFilter,
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                            items: ['Todos', 'Activo', 'Lesionado', 'Suspendido', 'Inactivo']
                                .map((state) => DropdownMenuItem(value: state, child: Text('Estado: $state')))
                                .toList(),
                            onChanged: (val) {
                              setState(() {
                                _stateFilter = val!;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Lista de Jugadores
          Expanded(
            child: listFiltered.isEmpty
                ? const Center(
                    child: Text(
                      'No se encontraron jugadores.',
                      style: TextStyle(color: Color(0xFFFFFFFF)),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: listFiltered.length,
                    itemBuilder: (context, idx) {
                      final j = listFiltered[idx];
                      return _buildPlayerListItem(j, _selectionMode, _selectedIds);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _importCSV() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xlsx'],
      );

      if (result == null || result.files.single.path == null) return;

      final filePath = result.files.single.path!;
      final ext = filePath.split('.').last.toLowerCase();
      final appState = Provider.of<AppProvider>(context, listen: false);
      int importedCount = 0;
      int duplicadosCount = 0;

      List<List<dynamic>> rows = [];

      if (ext == 'xlsx') {
        // Leer archivo Excel
        final bytes = await File(filePath).readAsBytes();
        final excelData = excel.Excel.decodeBytes(bytes);
        final sheetName = excelData.tables.keys.first;
        final sheet = excelData.tables[sheetName];
        if (sheet == null) return;

        for (final row in sheet.rows) {
          rows.add(row.map((cell) => cell?.value?.toString() ?? '').toList());
        }
      } else {
        // Leer CSV
        final input = await File(filePath).readAsString();
        rows = const CsvToListConverter().convert(input);
      }

      if (rows.isEmpty) return;

      // Omitir encabezados
      int startIndex = 0;
      if (rows[0].isNotEmpty && rows[0][0].toString().toLowerCase().contains('nombre')) {
        startIndex = 1;
      }

      // Posiciones válidas
      const validPositions = ['POR', 'DFC', 'LD', 'LI', 'MC', 'MCO', 'EI', 'ED', 'DEL'];

      for (int i = startIndex; i < rows.length; i++) {
        final row = rows[i];
        if (row.isEmpty) continue;

        final nombre = row.isNotEmpty ? row[0].toString() : 'Jugador';
        final apellido = row.length > 1 ? row[1].toString() : '';
        final numero = row.length > 2 ? int.tryParse(row[2].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0 : 0;
        final pos1Raw = row.length > 3 ? row[3].toString().trim().toUpperCase() : '';
        final pos2Raw = row.length > 4 ? row[4].toString().trim().toUpperCase() : '';
        final telefono = row.length > 5 ? row[5].toString() : '';
        final juvenilValue = row.length > 6 ? row[6].toString().trim().toLowerCase() : '';
        final juvenil = juvenilValue == 'sí' || juvenilValue == 'si' || juvenilValue == '1' || juvenilValue == 'true';

        if (nombre.trim().isEmpty) continue;

        // ✅ VALIDACIÓN: Evitar duplicados por número
        if (numero > 0) {
          final existeJugador = appState.jugadores.any((j) => j.numero == numero);
          if (existeJugador) {
            // Contar este jugador como duplicado
            duplicadosCount++;
            continue;
          }
        }

        // Validar posiciones
        final pos1 = (pos1Raw.isNotEmpty && validPositions.contains(pos1Raw)) ? pos1Raw : 'DEL';
        final pos2 = (pos2Raw.isNotEmpty && validPositions.contains(pos2Raw)) ? pos2Raw : pos1;

        final nuevoJugador = Jugador(
          nombre: nombre.trim(),
          apellido: apellido.trim(),
          numero: numero,
          posicionPrincipal: pos1,
          posicionSecundaria: pos2,
          foto: '',
          goles: 0,
          asistencias: 0,
          amarillas: 0,
          rojas: 0,
          estado: 'Activo',
          jugados: 0,
          ausentes: 0,
          telefono: telefono.trim(),
          juvenil: juvenil,
        );

        await appState.addJugador(nuevoJugador);
        importedCount++;
      }

      if (mounted) {
        String mensaje = '✅ $importedCount jugadores importados desde ${ext.toUpperCase()}.';
        if (duplicadosCount > 0) {
          mensaje += '\n⚠️ $duplicadosCount jugadores no fueron importados (ya existen con el mismo número).';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensaje),
            backgroundColor: duplicadosCount > 0 ? const Color(0xFF4A5D3A) : const Color(0xFF1A472A),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al importar archivo: $e')),
        );
      }
    }
  }

  Future<void> _shareExcelTemplate() async {
    try {
      final excelFile = excel.Excel.createExcel();
      final sheet = excelFile['Jugadores'];

      // Eliminar hoja por defecto si se llama diferente
      excelFile.delete('Sheet1');

      // Encabezados con estilo
      final headers = ['Nombre', 'Apellido', 'Numero', 'PosicionPrincipal', 'PosicionSecundaria', 'Telefono', 'Juvenil'];
      for (int i = 0; i < headers.length; i++) {
        final cell = sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = excel.TextCellValue(headers[i]);
        cell.cellStyle = excel.CellStyle(
          bold: true,
          backgroundColorHex: excel.ExcelColor.fromHexString('#1A472A'),
          fontColorHex: excel.ExcelColor.fromHexString('#00FF88'),
        );
      }

      // Filas de ejemplo
      final examples = [
        ['Juan', 'Pérez', '10', 'DEL', 'MCO', '+593987654321', 'Sí'],
        ['Pedro', 'Gómez', '1',  'POR', 'POR', '+593987650123', 'No'],
      ];
      for (int r = 0; r < examples.length; r++) {
        for (int c = 0; c < examples[r].length; c++) {
          sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1)).value =
              excel.TextCellValue(examples[r][c]);
        }
      }

      // Ajustar anchos de columna
      for (int i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, 18.0);
      }

      // Guardar archivo
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/plantilla_jugadores.xlsx';
      final fileBytes = excelFile.save();
      if (fileBytes == null) throw Exception('No se pudo generar el archivo Excel');
      await File(path).writeAsBytes(fileBytes);

      await SharePlus.instance.share(ShareParams(
        files: [XFile(path)],
        text: '📋 Plantilla Excel para importar jugadores en KVS Football Manager.\n\nInstrucciones:\n1. Llena los datos de cada jugador en una fila.\n2. El campo Numero puede ser cualquier valor numérico.\n3. Posiciones válidas: POR, DFC, LD, LI, MC, MCO, EI, ED, DEL.\n4. El Telefono debe incluir el código de país (ej: +593XXXXXXXXX para Ecuador).\n5. El campo Juvenil debe ser Sí o No.\n6. Importa este archivo desde la app con el botón ⬆.',
      ));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al generar plantilla Excel: $e')),
        );
      }
    }
  }

  Future<void> _sharePdfTemplate() async {
    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Plantilla de Jugadores - KVS Football Manager', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 12),
                pw.Text('Completa esta plantilla para registrar tu equipo con los campos requeridos.', style: pw.TextStyle(fontSize: 12)),
                pw.SizedBox(height: 10),
                pw.Bullet(text: 'Nombre', style: pw.TextStyle(fontSize: 10)),
                pw.Bullet(text: 'Apellido', style: pw.TextStyle(fontSize: 10)),
                pw.Bullet(text: 'Numero (0-99)', style: pw.TextStyle(fontSize: 10)),
                pw.Bullet(text: 'PosicionPrincipal', style: pw.TextStyle(fontSize: 10)),
                pw.Bullet(text: 'PosicionSecundaria', style: pw.TextStyle(fontSize: 10)),
                pw.Bullet(text: 'Telefono con código de país (ej: +593987654321)', style: pw.TextStyle(fontSize: 10)),
                pw.Bullet(text: 'Juvenil: Sí o No', style: pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 18),
                pw.Table.fromTextArray(
                  headers: ['Nombre', 'Apellido', 'Numero', 'PosicionPrincipal', 'PosicionSecundaria', 'Telefono', 'Juvenil'],
                  data: [
                    ['Juan', 'Pérez', '10', 'DEL', 'MCO', '+593987654321', 'Sí'],
                    ['Pedro', 'Gómez', '1', 'POR', 'POR', '+593987650123', 'No'],
                  ],
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                  cellStyle: pw.TextStyle(fontSize: 10),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  cellAlignment: pw.Alignment.centerLeft,
                ),
              ],
            );
          },
        ),
      );

      final bytes = await pdf.save();
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/plantilla_jugadores.pdf';
      await File(path).writeAsBytes(bytes);

      await SharePlus.instance.share(ShareParams(
        files: [XFile(path)],
        text: '📋 Plantilla PDF para registrar jugadores en KVS Football Manager. Llena los datos y utiliza el Excel o el PDF como referencia para tu equipo.',
      ));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al generar plantilla PDF: $e')),
        );
      }
    }
  }

  Future<void> _launchWhatsApp(String phone) async {
    String cleaned = phone.trim();
    if (cleaned.isEmpty) return;
    
    // Check if it doesn't start with '+' and is 10 digits
    String digitsOnly = cleaned.replaceAll(RegExp(r'[^0-9]'), '');
    if (!cleaned.startsWith('+') && !cleaned.startsWith('52') && digitsOnly.length == 10) {
      digitsOnly = '52$digitsOnly';
    }
    
    final uri = Uri.parse('https://wa.me/$digitsOnly');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // ✅ Función para borrar múltiples jugadores seleccionados
  Future<void> _deleteSelectedPlayers() async {
    if (_selectedIds.isEmpty) return;

    final count = _selectedIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text(
          '¿Borrar jugadores?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '¿Estás seguro de que deseas borrar $count jugador(es)? Esta acción no se puede deshacer.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar', style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final appState = Provider.of<AppProvider>(context, listen: false);
      
      // Borrar cada jugador seleccionado
      for (final id in _selectedIds) {
        await appState.removeJugador(id);
      }

      setState(() {
        _selectionMode = false;
        _selectedIds.clear();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ $count jugador(es) borrado(s) correctamente.'),
            backgroundColor: const Color(0xFF1A472A),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al borrar jugadores: $e')),
        );
      }
    }
  }

  Future<void> _exportPlayersToExcel(List<Jugador> jugadores) async {
    if (jugadores.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No hay jugadores para exportar.')),
        );
      }
      return;
    }

    try {
      final excelFile = excel.Excel.createExcel();
      final sheet = excelFile['Jugadores'];
      excelFile.delete('Sheet1');

      final headers = ['Nombre', 'Apellido', 'Numero', 'PosicionPrincipal', 'PosicionSecundaria', 'Telefono', 'Juvenil'];
      for (int i = 0; i < headers.length; i++) {
        final cell = sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = excel.TextCellValue(headers[i]);
        cell.cellStyle = excel.CellStyle(
          bold: true,
          backgroundColorHex: excel.ExcelColor.fromHexString('#1A472A'),
          fontColorHex: excel.ExcelColor.fromHexString('#00FF88'),
        );
      }

      for (int r = 0; r < jugadores.length; r++) {
        final jugador = jugadores[r];
        final row = [
          jugador.nombre,
          jugador.apellido,
          jugador.numero.toString(),
          jugador.posicionPrincipal,
          jugador.posicionSecundaria,
          jugador.telefono,
          jugador.juvenil ? 'Sí' : 'No',
        ];
        for (int c = 0; c < row.length; c++) {
          sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1)).value = excel.TextCellValue(row[c]);
        }
      }

      for (int i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, 20.0);
      }

      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/jugadores_exportados.xlsx';
      final fileBytes = excelFile.save();
      if (fileBytes == null) throw Exception('No se pudo generar el archivo Excel.');
      await File(path).writeAsBytes(fileBytes);

      await SharePlus.instance.share(ShareParams(
        files: [XFile(path)],
        text: '📋 Exportación de jugadores desde KVS Football Manager.',
      ));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al exportar jugadores a Excel: $e')),
        );
      }
    }
  }

  Future<void> _exportPlayersToPdf(List<Jugador> jugadores) async {
    if (jugadores.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No hay jugadores para exportar.')),
        );
      }
      return;
    }

    try {
      final pdf = pw.Document();
      final headers = ['Nombre', 'Apellido', 'Numero', 'Posición', 'Teléfono', 'Juvenil'];
      final data = jugadores.map((jugador) => [
        jugador.nombre,
        jugador.apellido,
        jugador.numero.toString(),
        '${jugador.posicionPrincipal}${jugador.posicionSecundaria != jugador.posicionPrincipal ? ' / ${jugador.posicionSecundaria}' : ''}',
        jugador.telefono,
        jugador.juvenil ? 'Sí' : 'No',
      ]).toList();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (context) {
            return [
              pw.Text('Jugadores exportados', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Equipo con ${jugadores.length} jugadores registrados.', style: pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 18),
              pw.Table.fromTextArray(
                headers: headers,
                data: data,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                cellStyle: pw.TextStyle(fontSize: 10),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                cellAlignment: pw.Alignment.centerLeft,
                headerAlignment: pw.Alignment.centerLeft,
                columnWidths: {
                  0: const pw.FlexColumnWidth(2),
                  1: const pw.FlexColumnWidth(2),
                  2: const pw.FlexColumnWidth(1),
                  3: const pw.FlexColumnWidth(2),
                  4: const pw.FlexColumnWidth(2),
                  5: const pw.FlexColumnWidth(1),
                },
              ),
            ];
          },
        ),
      );

      final bytes = await pdf.save();
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/jugadores_exportados.pdf';
      await File(path).writeAsBytes(bytes);

      await SharePlus.instance.share(ShareParams(
        files: [XFile(path)],
        text: '📄 Exportación de jugadores desde KVS Football Manager.',
      ));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al exportar jugadores a PDF: $e')),
        );
      }
    }
  }

  Widget _buildPlayerListItem(Jugador jugador, bool selectionMode, Set<int> selectedIds) {
    Color stateColor;
    switch (jugador.estado) {
      case 'Activo':
        stateColor = const Color(0xFF00FF88);
        break;
      case 'Lesionado':
        stateColor = const Color(0xFF00FF88);
        break;
      case 'Suspendido':
        stateColor = const Color(0xFFEF4444);
        break;
      default:
        stateColor = const Color(0xFFFFFFFF);
    }

    final hasLocalPhoto = jugador.foto.isNotEmpty && File(jugador.foto).existsSync();
    final isSelected = selectedIds.contains(jugador.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          if (selectionMode) {
            // En modo selección: toggle selection
            setState(() {
              if (isSelected) {
                selectedIds.remove(jugador.id!);
              } else {
                selectedIds.add(jugador.id!);
              }
            });
          } else {
            // En modo normal: mostrar detalles
            _showPlayerDetails(jugador);
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: GlassCard(
          padding: const EdgeInsets.all(12),
          gradientColors: isSelected
              ? [
                  const Color(0xFF2B2B2B).withValues(alpha: 0.15),
                  const Color(0xFF2B2B2B).withValues(alpha: 0.08),
                ]
              : null,
          child: Row(
            children: [
              // ✅ Checkbox en modo selección
              if (selectionMode)
                Checkbox(
                  value: isSelected,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        selectedIds.add(jugador.id!);
                      } else {
                        selectedIds.remove(jugador.id!);
                      }
                    });
                  },
                  activeColor: const Color(0xFF00FF88),
                  checkColor: const Color(0xFF111111),
                ),
              
              // Foto / Círculo Dorsal
              Stack(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: const Color(0xFF2B2B2B),
                    backgroundImage: hasLocalPhoto ? FileImage(File(jugador.foto)) : null,
                    child: !hasLocalPhoto
                        ? Text(
                            '${jugador.numero}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: stateColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF111111), width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              // Datos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jugador.nombreCompleto,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00FF88).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                jugador.posicionPrincipal,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00FF88),
                                ),
                              ),
                            ),
                            if (jugador.posicionSecundaria.isNotEmpty && jugador.posicionSecundaria != jugador.posicionPrincipal) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  jugador.posicionSecundaria,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF3B82F6),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (jugador.juvenil) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'JUVENIL',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Resumen Deportivo
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '⚽ ${jugador.goles}',
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '🎯 ${jugador.asistencias}',
                    style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Color(0xFFFFFFFF)),
                  color: const Color(0xFF2B2B2B),
                  style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  onSelected: (action) async {
                    Provider.of<AppProvider>(context, listen: false).playClickSound();
                    if (action == 'editar') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => FormJugadorScreen(jugador: jugador)),
                      );
                    } else if (action == 'eliminar') {
                      _confirmDelete(jugador);
                    } else if (action == 'llamar' && jugador.telefono.isNotEmpty) {
                      final uri = Uri(scheme: 'tel', path: jugador.telefono);
                      if (await canLaunchUrl(uri)) await launchUrl(uri);
                    } else if (action == 'whatsapp' && jugador.telefono.isNotEmpty) {
                      await _launchWhatsApp(jugador.telefono);
                    }
                  },
                  itemBuilder: (context) => [
                    if (jugador.telefono.isNotEmpty) ...[
                      const PopupMenuItem(value: 'llamar', child: Row(children: [Icon(Icons.call, color: Color(0xFF00FF88), size: 18), SizedBox(width: 8), Text('Llamar', style: TextStyle(color: Colors.white))])),
                      const PopupMenuItem(value: 'whatsapp', child: Row(children: [Icon(Icons.message, color: Color(0xFF00FF88), size: 18), SizedBox(width: 8), Text('WhatsApp', style: TextStyle(color: Colors.white))])),
                      const PopupMenuDivider(),
                    ],
                    const PopupMenuItem(value: 'editar', child: Row(children: [Icon(Icons.edit, color: Colors.amber, size: 18), SizedBox(width: 8), Text('Editar', style: TextStyle(color: Colors.white))])),
                    const PopupMenuItem(value: 'eliminar', child: Row(children: [Icon(Icons.delete, color: Colors.redAccent, size: 18), SizedBox(width: 8), Text('Eliminar', style: TextStyle(color: Colors.redAccent))])),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPlayerDetails(Jugador jugador) {
    showDialog(
      context: context,
      builder: (context) {
        final hasPhoto = jugador.foto.isNotEmpty && File(jugador.foto).existsSync();
        return Dialog(
          backgroundColor: const Color(0xFF2B2B2B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Deportivo
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Color(0xFF111111),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: const Color(0xFF2B2B2B),
                        backgroundImage: hasPhoto ? FileImage(File(jugador.foto)) : null,
                        child: !hasPhoto
                            ? Text('${jugador.numero}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white))
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              jugador.nombreCompleto,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Camiseta #${jugador.numero} • ${jugador.estado}',
                              style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 13),
                            ),
                            if (jugador.juvenil) ...[
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text('Juvenil', style: TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            ],
                            if (jugador.telefono.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () async {
                                      Provider.of<AppProvider>(context, listen: false).playClickSound();
                                      final uri = Uri(scheme: 'tel', path: jugador.telefono);
                                      if (await canLaunchUrl(uri)) await launchUrl(uri);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(color: const Color(0xFF00FF88).withValues(alpha: 0.2), shape: BoxShape.circle),
                                      child: const Icon(Icons.call, color: Color(0xFF00FF88), size: 20),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  InkWell(
                                    onTap: () async {
                                      Provider.of<AppProvider>(context, listen: false).playClickSound();
                                      await _launchWhatsApp(jugador.telefono);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(color: const Color(0xFF00FF88).withValues(alpha: 0.2), shape: BoxShape.circle),
                                      child: const Icon(Icons.message, color: Color(0xFF00FF88), size: 20),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Estadísticas detalladas
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Datos Deportivos',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                      ),
                      const Divider(color: Colors.white10),
                      const SizedBox(height: 10),
                      _buildDetailRow('Posición Principal', jugador.posicionPrincipal),
                      _buildDetailRow('Posición Secundaria', jugador.posicionSecundaria),
                      _buildDetailRow('Partidos Jugados', '${jugador.jugados} partidos'),
                      _buildDetailRow('Ausencias', '${jugador.ausentes} partidos'),
                      _buildDetailRow('Porcentaje Asistencia', '${jugador.porcentajeAsistencia.toStringAsFixed(1)}%'),
                      const SizedBox(height: 15),
                      
                      const Text(
                        'Rendimiento Histórico',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                      ),
                      const Divider(color: Colors.white10),
                      const SizedBox(height: 10),
                      _buildDetailRow('⚽ Goles', '${jugador.goles} goles'),
                      _buildDetailRow('🎯 Asistencias', '${jugador.asistencias} asistencias'),
                      _buildDetailRow('🟨 Tarjetas Amarillas', '${jugador.amarillas}'),
                      _buildDetailRow('🟥 Tarjetas Rojas', '${jugador.rojas}'),
                    ],
                  ),
                ),
                
                // Botón Cerrar
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: TextButton(
                    child: const Text('Cerrar', style: TextStyle(color: Color(0xFF00FF88))),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 13)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  void _confirmDelete(Jugador jugador) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Eliminar Jugador', style: TextStyle(color: Colors.white)),
        content: Text('¿Está seguro de que desea eliminar a ${jugador.nombreCompleto}? Esta acción borrará todas sus estadísticas históricas.', style: const TextStyle(color: Color(0xFFFFFFFF))),
        actions: [
          TextButton(
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            onPressed: () => Navigator.pop(dialogCtx),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            onPressed: () async {
              final success = await Provider.of<AppProvider>(context, listen: false).removeJugador(jugador.id!);
              if (dialogCtx.mounted) {
                Navigator.pop(dialogCtx);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Jugador eliminado correctamente.')),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
