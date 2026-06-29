import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/alineacion.dart';
import '../../widgets/glass_card.dart';
import 'tactical_builder.dart';
import 'tactical_board.dart';

class ListAlineacionesScreen extends StatelessWidget {
  const ListAlineacionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Historial Táctico', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.gesture, color: Color(0xFF00FF88)),
            tooltip: 'Pizarra Libre',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TacticalBoardScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF00FF88)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TacticalBuilderScreen()),
                );
              },
            ),
        ],
      ),
      body: appState.alineaciones.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.map, size: 70, color: Colors.white24),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay alineaciones guardadas.',
                    style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 15),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00FF88)),
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text('Crear Primera Táctica', style: TextStyle(color: Colors.white)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const TacticalBuilderScreen()),
                        );
                      },
                    ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appState.alineaciones.length,
              itemBuilder: (context, idx) {
                final alineacion = appState.alineaciones[idx];
                return _buildAlineacionItem(context, alineacion);
              },
            ),
    );
  }

  Widget _buildAlineacionItem(BuildContext context, Alineacion alineacion) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TacticalBuilderScreen(alineacion: alineacion),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Badge de Formación
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const RadialGradient(
                    colors: [Color(0xFF00FF88), Color(0xFF047857)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  alineacion.formacion,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 16),
              // Datos de la táctica
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alineacion.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 12, color: Color(0xFFFFFFFF)),
                        const SizedBox(width: 6),
                        Text(
                          'Creado el: ${alineacion.fecha}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFFFFFFF),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white30),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.delete, color: Color(0xFFEF4444), size: 20),
                  onPressed: () {
                    _confirmDelete(context, alineacion);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Alineacion alineacion) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Eliminar Alineación', style: TextStyle(color: Colors.white)),
        content: Text('¿Está seguro de que desea eliminar la alineación "${alineacion.nombre}"?', style: const TextStyle(color: Color(0xFFFFFFFF))),
        actions: [
          TextButton(
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            onPressed: () => Navigator.pop(dialogCtx),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            onPressed: () async {
              final success = await Provider.of<AppProvider>(context, listen: false).removeAlineacion(alineacion.id!);
              if (dialogCtx.mounted) {
                Navigator.pop(dialogCtx);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Alineación eliminada correctamente.')),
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
