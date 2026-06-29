import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/campeonato.dart';
import '../../widgets/glass_card.dart';

class CampeonatosScreen extends StatelessWidget {
  const CampeonatosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Campeonatos', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF00FF88)),
            onPressed: () => _showFormDialog(context, null),
          ),
        ],
      ),
      body: appState.campeonatos.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.emoji_events, size: 70, color: Colors.white24),
                  const SizedBox(height: 16),
                  const Text('No hay campeonatos registrados.',
                      style: TextStyle(color: Colors.white54, fontSize: 15)),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00FF88)),
                    icon: const Icon(Icons.add, color: Colors.black),
                    label: const Text('Agregar Campeonato', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    onPressed: () => _showFormDialog(context, null),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appState.campeonatos.length,
              itemBuilder: (context, idx) {
                final camp = appState.campeonatos[idx];
                return _CampeonatoCard(
                  campeonato: camp,
                  partidos: appState.partidos
                      .where((p) => p.torneo.toLowerCase() == camp.nombre.toLowerCase())
                      .toList(),
                  onEdit: () => _showFormDialog(context, camp),
                  onDelete: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: const Color(0xFF2B2B2B),
                        title: const Text('Eliminar Campeonato', style: TextStyle(color: Colors.white)),
                        content: Text('¿Eliminar "${camp.nombre}"?',
                            style: const TextStyle(color: Colors.white70)),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancelar', style: TextStyle(color: Colors.white54))),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Eliminar'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true && context.mounted) {
                      Provider.of<AppProvider>(context, listen: false).removeCampeonato(camp.id!);
                    }
                  },
                  onReport: () => _showReport(context, camp, appState),
                );
              },
            ),
    );
  }

  void _showFormDialog(BuildContext context, Campeonato? campeonato) {
    final nombreCtrl = TextEditingController(text: campeonato?.nombre ?? '');
    final descCtrl = TextEditingController(text: campeonato?.descripcion ?? '');
    String fechaInicio = campeonato?.fechaInicio ?? '';
    String fechaFin = campeonato?.fechaFin ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF2B2B2B),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setModal) {
          return Padding(
            padding: EdgeInsets.only(
                left: 24, right: 24, top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  campeonato == null ? 'Nuevo Campeonato' : 'Editar Campeonato',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nombreCtrl,
                  style: const TextStyle(color: Colors.white),
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDeco('Nombre del Campeonato', Icons.emoji_events),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: descCtrl,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 2,
                  decoration: _inputDeco('Descripción (opcional)', Icons.notes),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _DateButton(
                        label: fechaInicio.isEmpty ? 'Fecha Inicio' : fechaInicio,
                        icon: Icons.calendar_today,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                            builder: (context, child) => Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(primary: Color(0xFF00FF88)),
                              ),
                              child: child!,
                            ),
                          );
                          if (picked != null) {
                            setModal(() {
                              fechaInicio = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DateButton(
                        label: fechaFin.isEmpty ? 'Fecha Fin' : fechaFin,
                        icon: Icons.event_available,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                            builder: (context, child) => Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(primary: Color(0xFF00FF88)),
                              ),
                              child: child!,
                            ),
                          );
                          if (picked != null) {
                            setModal(() {
                              fechaFin = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    if (nombreCtrl.text.trim().isEmpty) return;
                    final appState = Provider.of<AppProvider>(ctx, listen: false);
                    final c = Campeonato(
                      id: campeonato?.id,
                      nombre: nombreCtrl.text.trim(),
                      fechaInicio: fechaInicio,
                      fechaFin: fechaFin,
                      descripcion: descCtrl.text.trim(),
                    );
                    if (campeonato == null) {
                      await appState.addCampeonato(c);
                    } else {
                      await appState.editCampeonato(c);
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00FF88),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    campeonato == null ? 'CREAR CAMPEONATO' : 'GUARDAR CAMBIOS',
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  void _showReport(BuildContext context, Campeonato camp, AppProvider appState) {
    final partidos = appState.partidos
        .where((p) => p.torneo.toLowerCase() == camp.nombre.toLowerCase())
        .toList();
    final finalizados = partidos.where((p) => p.finalizado).toList();
    final ganados = finalizados.where((p) => p.golesFavor > p.golesContra).length;
    final empatados = finalizados.where((p) => p.golesFavor == p.golesContra).length;
    final perdidos = finalizados.where((p) => p.golesFavor < p.golesContra).length;
    final golesF = finalizados.fold(0, (s, p) => s + p.golesFavor);
    final golesC = finalizados.fold(0, (s, p) => s + p.golesContra);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2B2B2B),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Row(children: [
                const Icon(Icons.emoji_events, color: Color(0xFF00FF88), size: 28),
                const SizedBox(width: 12),
                Expanded(child: Text(camp.nombre,
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
              ]),
              if (camp.fechaInicio.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('${camp.fechaInicio} → ${camp.fechaFin}',
                      style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ),
              const SizedBox(height: 20),
              _ReportStat('Total de Partidos', '${partidos.length}', Icons.sports_soccer),
              _ReportStat('Partidos Jugados', '${finalizados.length}', Icons.check_circle),
              _ReportStat('Ganados', '$ganados', Icons.emoji_events, color: const Color(0xFF00FF88)),
              _ReportStat('Empatados', '$empatados', Icons.horizontal_rule, color: Colors.amber),
              _ReportStat('Perdidos', '$perdidos', Icons.cancel, color: Colors.redAccent),
              _ReportStat('Goles a Favor', '$golesF', Icons.sports_soccer, color: const Color(0xFF00FF88)),
              _ReportStat('Goles en Contra', '$golesC', Icons.sports_soccer, color: Colors.redAccent),
              if (finalizados.isNotEmpty)
                _ReportStat('Diferencia de Goles', '${golesF - golesC > 0 ? '+' : ''}${golesF - golesC}',
                    Icons.trending_up,
                    color: golesF >= golesC ? const Color(0xFF00FF88) : Colors.redAccent),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54),
      prefixIcon: Icon(icon, color: const Color(0xFF00FF88)),
      filled: true,
      fillColor: const Color(0xFF111111),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF00FF88), width: 2),
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _DateButton({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF00FF88), size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12))),
          ],
        ),
      ),
    );
  }
}

class _CampeonatoCard extends StatelessWidget {
  final Campeonato campeonato;
  final List partidos;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReport;

  const _CampeonatoCard({
    required this.campeonato,
    required this.partidos,
    required this.onEdit,
    required this.onDelete,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final finalizados = partidos.where((p) => p.finalizado).toList();
    final ganados = finalizados.where((p) => p.golesFavor > p.golesContra).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.emoji_events, color: Color(0xFF00FF88), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(campeonato.nombre,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                PopupMenuButton<String>(
                  color: const Color(0xFF2B2B2B),
                  icon: const Icon(Icons.more_vert, color: Colors.white54),
                  onSelected: (v) {
                    if (v == 'edit') onEdit();
                    if (v == 'delete') onDelete();
                    if (v == 'report') onReport();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'report',
                        child: Row(children: [Icon(Icons.bar_chart, color: Color(0xFF00FF88), size: 18), SizedBox(width: 10), Text('Ver Reporte', style: TextStyle(color: Colors.white))])),
                    const PopupMenuItem(value: 'edit',
                        child: Row(children: [Icon(Icons.edit, color: Colors.amber, size: 18), SizedBox(width: 10), Text('Editar', style: TextStyle(color: Colors.white))])),
                    const PopupMenuItem(value: 'delete',
                        child: Row(children: [Icon(Icons.delete, color: Colors.redAccent, size: 18), SizedBox(width: 10), Text('Eliminar', style: TextStyle(color: Colors.redAccent))])),
                  ],
                ),
              ],
            ),
            if (campeonato.fechaInicio.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('${campeonato.fechaInicio} → ${campeonato.fechaFin}',
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
            if (campeonato.descripcion.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(campeonato.descripcion, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Stat('PJ', '${partidos.length}', Colors.white),
                _Stat('Jugados', '${finalizados.length}', Colors.white70),
                _Stat('Ganados', '$ganados', const Color(0xFF00FF88)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Stat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }
}

class _ReportStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _ReportStat(this.label, this.value, this.icon, {this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14))),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}
