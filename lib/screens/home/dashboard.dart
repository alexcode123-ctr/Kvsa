import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../widgets/glass_card.dart';
import '../jugadores/list_jugadores.dart';
import '../alineaciones/list_alineaciones.dart';
import '../partidos/list_partidos.dart';
import '../estadisticas/stats_dashboard.dart';
import '../reportes/reports_screen.dart';
import '../setup/team_setup_screen.dart';
import '../campeonatos/campeonatos_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppProvider>(context, listen: false).initialize();
    });
  }

  void _showChangeTeamDialog() {
    final appState = Provider.of<AppProvider>(context, listen: false);
    final controller = TextEditingController(text: appState.teamName);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2B2B2B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.shield, color: Color(0xFF00FF88), size: 22),
            SizedBox(width: 10),
            Text('Cambiar Equipo', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Puedes cambiar el nombre de tu equipo actual o crear uno nuevo.',
              style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 12),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: 'Nombre del equipo',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
                filled: true,
                fillColor: const Color(0xFF111111),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00FF88),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Guardar', style: TextStyle(color: Colors.white)),
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await appState.setTeamName(controller.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showCreateNewTeamDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2B2B2B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Crear Nuevo Equipo', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Esto te llevará a la pantalla de configuración para crear un nuevo equipo. Los datos actuales se mantendrán.',
          style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 13),
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B5CF6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Crear Equipo', style: TextStyle(color: Colors.white)),
            onPressed: () async {
              final appState = Provider.of<AppProvider>(context, listen: false);
              await appState.setTeamName('');
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const TeamSetupScreen()),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _showSelectTeamDialog() {
    final appState = Provider.of<AppProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Seleccionar Equipo', style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: appState.teamNames.length,
            itemBuilder: (context, index) {
              final name = appState.teamNames[index];
              return ListTile(
                title: Text(name, style: const TextStyle(color: Colors.white)),
                trailing: appState.teamName == name 
                    ? const Icon(Icons.check_circle, color: Color(0xFF00FF88)) 
                    : null,
                onTap: () async {
                  await appState.setTeamName(name);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final appState = Provider.of<AppProvider>(context);
            return AlertDialog(
              backgroundColor: const Color(0xFF2B2B2B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.settings, color: Color(0xFF00FF88), size: 22),
                  SizedBox(width: 10),
                  Text('Configuración', style: TextStyle(color: Colors.white)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text('Sonido al Tocar Teclas', style: TextStyle(color: Colors.white, fontSize: 14)),
                    subtitle: const Text('Activar sonido al presionar botones y escribir', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 11)),
                    value: appState.keypadSoundEnabled,
                    activeThumbColor: const Color(0xFF00FF88),
                    activeTrackColor: const Color(0xFF00FF88).withValues(alpha: 0.4),
                    onChanged: (val) async {
                      await appState.setKeypadSoundEnabled(val);
                      if (val) {
                        appState.playClickSound();
                      }
                      setDialogState(() {});
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text('Cerrar', style: TextStyle(color: Color(0xFF00FF88))),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppProvider>(context);
    final mvp = appState.mejorJugadorDelMes;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.sports_soccer, color: Color(0xFF00FF88)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appState.teamName.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Panel de Control',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFFFFFFFF),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFFFFFFFF)),
            color: const Color(0xFF2B2B2B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (action) {
              appState.playClickSound();
              if (action == 'rename') {
                _showChangeTeamDialog();
              } else if (action == 'new') {
                _showCreateNewTeamDialog();
              } else if (action == 'switch') {
                _showSelectTeamDialog();
              } else if (action == 'settings') {
                _showSettingsDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'rename',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: Color(0xFF00FF88), size: 18),
                    SizedBox(width: 10),
                    Text('Cambiar Nombre', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'new',
                child: Row(
                  children: [
                    Icon(Icons.add_circle, color: Color(0xFF8B5CF6), size: 18),
                    SizedBox(width: 10),
                    Text('Crear Otro Equipo', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'switch',
                child: Row(
                  children: [
                    Icon(Icons.swap_horiz, color: Color(0xFF00FF88), size: 18),
                    SizedBox(width: 10),
                    Text('Cambiar de Equipo', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings, color: Color(0xFF00FF88), size: 18),
                    SizedBox(width: 10),
                    Text('Configuración', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: appState.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00FF88)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bienvenida
                  Text(
                    '¡Bienvenido a ${appState.teamName}!',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Gestione su equipo, tácticas y estadísticas.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFFFFFFFF),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Resumen de Métricas
                  GridView.count(
                    crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.6,
                    children: [
                      _buildMetricCard(
                        'JUGADORES',
                        '${appState.jugadores.length}',
                        Icons.people,
                        const Color(0xFF3B82F6),
                      ),
                      _buildMetricCard(
                        'PARTIDOS',
                        '${appState.totalPartidosFinalizados}',
                        Icons.emoji_events,
                        const Color(0xFF00FF88),
                      ),
                      _buildMetricCard(
                        'GOLES TOTALES',
                        '${appState.totalGolesEquipo}',
                        Icons.sports_soccer,
                        const Color(0xFFEF4444),
                      ),
                      _buildMetricCard(
                        'ASISTENCIA %',
                        '${appState.promedioAsistenciaEquipo.toStringAsFixed(1)}%',
                        Icons.playlist_add_check,
                        const Color(0xFF00FF88),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // MVP del Mes
                  if (mvp != null) ...[
                    _buildMvpCard(mvp),
                    const SizedBox(height: 24),
                  ],

                  const Text(
                    'Módulos de Gestión',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Lista de Módulos (Vertical para mejor usabilidad móvil)
                  Column(
                    children: [
                      _buildModuleButton(
                        context, 'JUGADORES', 'Registrar y editar plantel',
                        Icons.people_alt, const Color(0xFF3B82F6),
                        const ListJugadoresScreen(),
                      ),
                      const SizedBox(height: 12),
                      _buildModuleButton(
                        context, 'CAMPEONATOS', 'Torneos y reportes',
                        Icons.emoji_events, const Color(0xFFFFB700),
                        const CampeonatosScreen(),
                      ),
                      const SizedBox(height: 12),
                      _buildModuleButton(
                        context, 'ALINEACIONES', 'Constructor táctico',
                        Icons.map, const Color(0xFF00FF88),
                        const ListAlineacionesScreen(),
                      ),
                      const SizedBox(height: 12),
                      _buildModuleButton(
                        context, 'PARTIDOS', 'Partidos y asistencias',
                        Icons.calendar_month, const Color(0xFFEC4899),
                        const ListPartidosScreen(),
                      ),
                      const SizedBox(height: 12),
                      _buildModuleButton(
                        context, 'ESTADÍSTICAS', 'Rendimiento y MVP',
                        Icons.bar_chart, const Color(0xFF00FF88),
                        const StatsDashboardScreen(),
                      ),
                      const SizedBox(height: 12),
                      _buildModuleButton(
                        context, 'REPORTES', 'Exportar PDF deportivo',
                        Icons.picture_as_pdf, const Color(0xFF8B5CF6),
                        const ReportsScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFFFFF),
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMvpCard(dynamic jugador) {
    final hasLocalPhoto = jugador.foto.isNotEmpty && File(jugador.foto).existsSync();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFB45309),
            Color(0xFFD97706),
            Color(0xFF00FF88),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00FF88).withValues(alpha: 0.3),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              bottom: -30,
              child: Icon(
                Icons.emoji_events,
                size: 150,
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    backgroundImage: hasLocalPhoto ? FileImage(File(jugador.foto)) : null,
                    child: !hasLocalPhoto
                        ? Text(
                            jugador.nombre[0] + jugador.apellido[0],
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                          )
                        : null,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '⭐ MEJOR JUGADOR DEL MES',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${jugador.nombre} ${jugador.apellido} (#${jugador.numero})',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Posición: ${jugador.posicionPrincipal} • Goles: ${jugador.goles} • Asistencias: ${jugador.asistencias}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModuleButton(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    Widget targetScreen,
  ) {
    return InkWell(
      onTap: () {
        Provider.of<AppProvider>(context, listen: false).playClickSound();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => targetScreen),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFFFFFFF),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 16),
          ],
        ),
      ),
    );
  }
}
