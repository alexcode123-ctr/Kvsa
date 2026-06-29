import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/partido.dart';
import '../../widgets/glass_card.dart';
import 'form_partido.dart';
import 'match_stats_screen.dart';

class ListPartidosScreen extends StatelessWidget {
  const ListPartidosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Historial de Partidos', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF00FF88)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FormPartidoScreen()),
                );
              },
            ),
        ],
      ),
      body: appState.partidos.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calendar_month, size: 70, color: Colors.white24),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay partidos programados.',
                    style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 15),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00FF88)),
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text('Programar Partido', style: TextStyle(color: Colors.white)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const FormPartidoScreen()),
                        );
                      },
                    ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appState.partidos.length,
              itemBuilder: (context, idx) {
                final partido = appState.partidos[idx];
                return _buildPartidoItem(context, partido);
              },
            ),
    );
  }

  Widget _buildPartidoItem(BuildContext context, Partido partido) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MatchStatsScreen(partido: partido),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Encabezado del Partido (Torneo & Estado)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00FF88).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      partido.torneo.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00FF88),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: partido.finalizado
                          ? Colors.white.withValues(alpha: 0.06)
                          : const Color(0xFF00FF88).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      partido.finalizado ? 'FINALIZADO' : 'PENDIENTE',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: partido.finalizado ? Colors.white54 : const Color(0xFF00FF88),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Marcador / Enfrentamiento
              Row(
                children: [
                  // Equipo Local (Nosotros)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Provider.of<AppProvider>(context, listen: false).teamName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Text(
                          'Club Local',
                          style: TextStyle(fontSize: 10, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),

                  // Marcador
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111111),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: Text(
                      partido.resultadoText,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: partido.finalizado ? const Color(0xFF00FF88) : Colors.white60,
                        letterSpacing: 2,
                      ),
                    ),
                  ),

                  // Rival
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          partido.rival,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Text(
                          'Oponente',
                          style: TextStyle(fontSize: 10, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white10, height: 24),

              // Datos de fecha y hora
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 12, color: Colors.white54),
                  const SizedBox(width: 6),
                  Text(
                    '${partido.fecha} a las ${partido.hora}',
                    style: const TextStyle(fontSize: 11, color: Colors.white54),
                  ),
                  const Spacer(),
                  const Icon(Icons.pin_drop, size: 12, color: Colors.white54),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      partido.lugar,
                      style: const TextStyle(fontSize: 11, color: Colors.white54),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
