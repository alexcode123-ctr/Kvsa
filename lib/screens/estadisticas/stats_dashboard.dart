import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/jugador.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/gradient_pitch.dart';

class StatsDashboardScreen extends StatefulWidget {
  const StatsDashboardScreen({super.key});

  @override
  State<StatsDashboardScreen> createState() => _StatsDashboardScreenState();
}

class _StatsDashboardScreenState extends State<StatsDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Jugador? _heatmapSelectedPlayer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppProvider>(context);
    final jugadoresList = appState.jugadores;

    if (jugadoresList.isNotEmpty && _heatmapSelectedPlayer == null) {
      _heatmapSelectedPlayer = jugadoresList.first;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Estadísticas y Rankings', style: TextStyle(color: Colors.white)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF00FF88),
          labelColor: const Color(0xFF00FF88),
          unselectedLabelColor: Colors.white60,
          isScrollable: true,
          tabs: const [
            Tab(text: '⚽ Goleadores'),
            Tab(text: '🎯 Asistencias'),
            Tab(text: '🟨 Tarjetas'),
            Tab(text: '📋 Asistencia'),
            Tab(text: '🔥 Mapa de Calor'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRankingTab('Goleadores', appState.rankingGoleadores, (j) => '${j.goles} goles', Icons.sports_soccer),
          _buildRankingTab('Asistidores', appState.rankingAsistidores, (j) => '${j.asistencias} asistencias', Icons.star),
          _buildRankingTab('Indisciplina', appState.rankingTarjetas, (j) => '🟨 ${j.amarillas} • 🟥 ${j.rojas}', Icons.warning_amber),
          _buildRankingTab('Asistencia %', appState.rankingAsistencia, (j) => '${j.porcentajeAsistencia.toStringAsFixed(1)}% (${j.jugados} PJ)', Icons.playlist_add_check),
          _buildHeatmapTab(jugadoresList),
        ],
      ),
    );
  }

  Widget _buildRankingTab(String title, List<Jugador> list, String Function(Jugador) statText, IconData icon) {
    if (list.isEmpty) {
      return const Center(child: Text('No hay jugadores registrados en el sistema.', style: TextStyle(color: Color(0xFFFFFFFF))));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, idx) {
        final j = list[idx];
        final isTopThree = idx < 3;
        Color? rankColor;
        String medal = '';

        if (idx == 0) {
          rankColor = const Color(0xFF00FF88); // Verde (1st)
          medal = '🥇';
        } else if (idx == 1) {
          rankColor = const Color(0xFF00FF88); // Celeste (2nd)
          medal = '🥈';
        } else if (idx == 2) {
          rankColor = const Color(0xFFFFFFFF); // Gris (3rd)
          medal = '🥉';
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            borderColor: isTopThree ? rankColor?.withValues(alpha: 0.3) : null,
            child: Row(
              children: [
                // Posición / Medalla
                Container(
                  width: 35,
                  alignment: Alignment.centerLeft,
                  child: medal.isNotEmpty
                      ? Text(medal, style: const TextStyle(fontSize: 18))
                      : Text(
                          '${idx + 1}',
                          style: const TextStyle(color: Color(0xFFFFFFFF), fontWeight: FontWeight.bold),
                        ),
                ),
                // Jugador Info
                CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFF2B2B2B),
                  child: Text('${j.numero}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        j.nombreCompleto,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        j.posicionPrincipal,
                        style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                // Estadísticas
                Row(
                  children: [
                    Icon(icon, color: rankColor ?? const Color(0xFF00FF88), size: 16),
                    const SizedBox(width: 6),
                    Text(
                      statText(j),
                      style: TextStyle(
                        color: rankColor ?? Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeatmapTab(List<Jugador> jugadores) {
    if (jugadores.isEmpty) {
      return const Center(child: Text('No hay jugadores registrados en el sistema.', style: TextStyle(color: Color(0xFFFFFFFF))));
    }

    // Coordenadas fijas de calor basadas en la posición del jugador
    // x, y de 0 a 100
    Map<String, List<Offset>> heatCoords = {
      'POR': [const Offset(50, 88), const Offset(50, 92)],
      'DFC': [const Offset(50, 75), const Offset(40, 75), const Offset(60, 75)],
      'LD': [const Offset(85, 70), const Offset(85, 55), const Offset(85, 40)],
      'LI': [const Offset(15, 70), const Offset(15, 55), const Offset(15, 40)],
      'MC': [const Offset(50, 55), const Offset(35, 55), const Offset(65, 55)],
      'MCO': [const Offset(50, 40), const Offset(35, 40), const Offset(65, 40)],
      'EI': [const Offset(20, 30), const Offset(16, 20), const Offset(24, 40)],
      'ED': [const Offset(80, 30), const Offset(84, 20), const Offset(76, 40)],
      'DEL': [const Offset(50, 22), const Offset(38, 22), const Offset(62, 22)],
    };

    final player = _heatmapSelectedPlayer ?? jugadores.first;
    
    // Obtener los puntos de calor del jugador seleccionado
    final primaryCoords = heatCoords[player.posicionPrincipal] ?? [const Offset(50, 50)];
    final secondaryCoords = heatCoords[player.posicionSecundaria] ?? [];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Selector de Jugador
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF2B2B2B),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<Jugador>(
                dropdownColor: const Color(0xFF2B2B2B),
                value: player,
                isExpanded: true,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                items: jugadores.map((j) {
                  return DropdownMenuItem<Jugador>(
                    value: j,
                    child: Text('${j.nombreCompleto} (${j.posicionPrincipal})'),
                  );
                }).toList(),
                onChanged: (j) {
                  setState(() {
                    _heatmapSelectedPlayer = j;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Cancha con mapa de calor
          Expanded(
            child: GradientPitch(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      // Puntos de calor primarios (Glow naranja/rojo grande)
                      ...primaryCoords.map((coord) {
                        final posX = (coord.dx / 100) * constraints.maxWidth;
                        final posY = (coord.dy / 100) * constraints.maxHeight;

                        return Positioned(
                          left: posX - 40,
                          top: posY - 40,
                          child: _buildHeatSpot(80, const Color(0xFFEF4444)), // Rojo caliente
                        );
                      }),

                      // Puntos de calor secundarios (Glow naranja mediano)
                      ...secondaryCoords.map((coord) {
                        final posX = (coord.dx / 100) * constraints.maxWidth;
                        final posY = (coord.dy / 100) * constraints.maxHeight;

                        return Positioned(
                          left: posX - 30,
                          top: posY - 30,
                          child: _buildHeatSpot(60, const Color(0xFF00FF88)), // Naranja templado
                        );
                      }),

                      // Leyenda informativa
                      Positioned(
                        bottom: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              _buildHeatSpotLegend(const Color(0xFFEF4444)),
                              const SizedBox(width: 6),
                              const Text('Principal', style: TextStyle(color: Colors.white, fontSize: 9)),
                              const SizedBox(width: 12),
                              _buildHeatSpotLegend(const Color(0xFF00FF88)),
                              const SizedBox(width: 6),
                              const Text('Secundaria', style: TextStyle(color: Colors.white, fontSize: 9)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '🔥 Mapa de Calor Táctico Basado en Rol e Historial Deportivo',
            style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildHeatSpot(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.7),
            color.withValues(alpha: 0.3),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildHeatSpotLegend(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.6),
            blurRadius: 4,
          ),
        ],
      ),
    );
  }
}
