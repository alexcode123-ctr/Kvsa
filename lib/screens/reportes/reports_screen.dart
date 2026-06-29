import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/jugador.dart';
import '../../widgets/glass_card.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Jugador? _selectedPlayer;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppProvider>(context);
    final jugadoresList = appState.jugadores;

    if (jugadoresList.isNotEmpty && _selectedPlayer == null) {
      _selectedPlayer = jugadoresList.first;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Exportador de Reportes', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Generar Reportes Oficiales (PDF)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 6),
            const Text(
              'Genere reportes listos para imprimir y compartir.',
              style: TextStyle(fontSize: 12, color: Color(0xFFFFFFFF)),
            ),
            const SizedBox(height: 25),

            // 1. Reporte de Jugador
            const Text('1. Reporte de Rendimiento Individual', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Seleccionar Jugador', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 11)),
                  const SizedBox(height: 8),
                  if (jugadoresList.isEmpty)
                    const Text('No hay jugadores registrados', style: TextStyle(color: Colors.white54))
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF111111),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Jugador>(
                          dropdownColor: const Color(0xFF2B2B2B),
                          value: _selectedPlayer,
                          isExpanded: true,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          items: jugadoresList.map((j) {
                            return DropdownMenuItem<Jugador>(
                              value: j,
                              child: Text('${j.nombreCompleto} (#${j.numero})'),
                            );
                          }).toList(),
                          onChanged: (j) {
                            setState(() {
                              _selectedPlayer = j;
                            });
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00FF88),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                    label: const Text('Exportar Reporte de Jugador', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: jugadoresList.isEmpty
                        ? null
                        : () {
                            _showPdfPreview(context, _generatePlayerPdf(_selectedPlayer!));
                          },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 2. Reporte de Equipo
            const Text('2. Reporte General del Club / Equipo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Genera un análisis agregado de todo el plantel deportivo, incluyendo total de goles, partidos disputados y porcentajes de asistencias.', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 12)),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6), // Morado
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.analytics, color: Colors.white),
                    label: const Text('Exportar Reporte de Equipo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      _showPdfPreview(context, _generateTeamPdf(appState));
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPdfPreview(BuildContext context, Future<Uint8List> Function(PdfPageFormat) pdfGenerator) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: const Color(0xFF111111),
          appBar: AppBar(
            backgroundColor: const Color(0xFF2B2B2B),
            title: const Text('Vista Previa del Reporte', style: TextStyle(color: Colors.white)),
          ),
          body: PdfPreview(
            build: pdfGenerator,
            allowSharing: true,
            allowPrinting: true,
            pdfPreviewPageDecoration: const BoxDecoration(
              color: Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }

  // --- GENERACIÓN PDF DE JUGADOR ---
  Future<Uint8List> Function(PdfPageFormat) _generatePlayerPdf(Jugador jugador) {
    return (PdfPageFormat format) async {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: format,
          build: (pw.Context context) {
            return pw.Container(
              padding: const pw.EdgeInsets.all(24),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Encabezado
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('REPORTE DE RENDIMIENTO', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#10B981'))),
                          pw.Text('vskafutbol - Club Deportivo Universitario', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
                        ],
                      ),
                      pw.Text('#${jugador.numero}', style: pw.TextStyle(fontSize: 32, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#F59E0B'))),
                    ],
                  ),
                  pw.Divider(thickness: 2, color: PdfColors.grey300),
                  pw.SizedBox(height: 20),

                  // Perfil Básico
                  pw.Text('DATOS GENERALES', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 6),
                  _buildPdfRow('Nombre Completo', jugador.nombreCompleto),
                  _buildPdfRow('Posición Principal', jugador.posicionPrincipal),
                  _buildPdfRow('Posición Secundaria', jugador.posicionSecundaria),
                  _buildPdfRow('Estado Actual del Jugador', jugador.estado),
                  pw.SizedBox(height: 20),

                  // Estadísticas
                  pw.Text('ESTADÍSTICAS DEL JUGADOR', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 6),
                  _buildPdfRow('Partidos Jugados', '${jugador.jugados} encuentros'),
                  _buildPdfRow('Partidos Ausentes', '${jugador.ausentes} encuentros'),
                  _buildPdfRow('Porcentaje de Asistencia', '${jugador.porcentajeAsistencia.toStringAsFixed(1)}%'),
                  _buildPdfRow('⚽ Goles Marcados', '${jugador.goles} goles'),
                  _buildPdfRow('🎯 Asistencias Registradas', '${jugador.asistencias} asistencias'),
                  _buildPdfRow('🟨 Tarjetas Amarillas', '${jugador.amarillas}'),
                  _buildPdfRow('🟥 Tarjetas Rojas', '${jugador.rojas}'),
                  pw.SizedBox(height: 30),

                  // Conclusión del análisis
                  pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      color: PdfColor.fromHex('#F3F4F6'),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Análisis Técnico Integrado:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'El jugador ${jugador.nombreCompleto} presenta un porcentaje de asistencia de ${jugador.porcentajeAsistencia.toStringAsFixed(1)}% '
                          'durante los encuentros evaluados, sumando un aporte directo de ${jugador.goles} goles y ${jugador.asistencias} asistencias. '
                          'Recomendado para mantener en la pizarra táctica activa en su rol de ${jugador.posicionPrincipal}.',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ),

                  pw.Spacer(),
                  // Firma
                  pw.Divider(thickness: 1, color: PdfColors.grey300),
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Column(
                      children: [
                        pw.SizedBox(height: 10),
                        pw.Text('Firma del Director Técnico / Coach', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                        pw.Text('vskafutbol Sistema de Gestión', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      return pdf.save();
    };
  }

  // --- GENERACIÓN PDF DE EQUIPO ---
  Future<Uint8List> Function(PdfPageFormat) _generateTeamPdf(AppProvider appState) {
    return (PdfPageFormat format) async {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: format,
          build: (pw.Context context) {
            return pw.Container(
              padding: const pw.EdgeInsets.all(24),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Encabezado
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('REPORTE GENERAL DEL CLUB', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#8B5CF6'))),
                          pw.Text('vskafutbol - Plantel Consolidado', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
                        ],
                      ),
                      pw.Icon(pw.IconData(0xe0e2), size: 40, color: PdfColor.fromHex('#8B5CF6')),
                    ],
                  ),
                  pw.Divider(thickness: 2, color: PdfColors.grey300),
                  pw.SizedBox(height: 20),

                  // Datos del Club
                  pw.Text('METRICAS DE RENDIMIENTO AGREGADAS', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 6),
                  _buildPdfRow('Total Jugadores Registrados', '${appState.jugadores.length} atletas'),
                  _buildPdfRow('Partidos Finalizados', '${appState.totalPartidosFinalizados} partidos'),
                  _buildPdfRow('Goles Totales Anotados', '${appState.totalGolesEquipo} goles'),
                  _buildPdfRow('Promedio de Asistencia de Escuadra', '${appState.promedioAsistenciaEquipo.toStringAsFixed(1)}%'),
                  pw.SizedBox(height: 25),

                  // Lista simplificada de Plantel
                  pw.Text('PLANTEL DEPORTIVO', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 6),
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.grey300, width: 1),
                    columnWidths: {
                      0: const pw.FixedColumnWidth(40),
                      1: const pw.FlexColumnWidth(3),
                      2: const pw.FlexColumnWidth(2),
                      3: const pw.FlexColumnWidth(2),
                      4: const pw.FlexColumnWidth(2),
                    },
                    children: [
                      // Encabezados Tabla
                      pw.TableRow(
                        decoration: pw.BoxDecoration(color: PdfColor.fromHex('#F3F4F6')),
                        children: [
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Dorsal', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Jugador', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Posición', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Goles', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Asistencia %', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                        ],
                      ),
                      // Filas Tabla
                      ...appState.jugadores.map((j) {
                        return pw.TableRow(
                          children: [
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${j.numero}', style: const pw.TextStyle(fontSize: 9))),
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(j.nombreCompleto, style: const pw.TextStyle(fontSize: 9))),
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(j.posicionPrincipal, style: const pw.TextStyle(fontSize: 9))),
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${j.goles}', style: const pw.TextStyle(fontSize: 9))),
                            pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${j.porcentajeAsistencia.toStringAsFixed(1)}%', style: const pw.TextStyle(fontSize: 9))),
                          ],
                        );
                      }),
                    ],
                  ),

                  pw.Spacer(),
                  pw.Divider(thickness: 1, color: PdfColors.grey300),
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Column(
                      children: [
                        pw.SizedBox(height: 10),
                        pw.Text('Firma del Director Técnico / Coach', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                        pw.Text('vskafutbol Sistema de Gestión', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      return pdf.save();
    };
  }

  pw.Widget _buildPdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
          pw.Text(value, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}
