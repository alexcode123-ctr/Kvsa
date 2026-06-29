import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/partido.dart';
import '../../models/jugador.dart';
import '../../widgets/glass_card.dart';

class MatchStatsScreen extends StatefulWidget {
  final Partido partido;

  const MatchStatsScreen({super.key, required this.partido});

  @override
  State<MatchStatsScreen> createState() => _MatchStatsScreenState();
}

class _MatchStatsScreenState extends State<MatchStatsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Estado Local para capturar antes de consolidar en DB
  final Map<int, bool> _attendance = {}; // jugadorId -> asistio (true/false)
  final Map<int, int> _goals = {};       // jugadorId -> goles
  final Map<int, int> _assists = {};     // jugadorId -> asistencias
  final Map<int, int> _yellows = {};     // jugadorId -> amarillas
  final Map<int, int> _reds = {};         // jugadorId -> rojas
  
  int _rivalGoals = 0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _rivalGoals = widget.partido.golesContra;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _initializeLocalData(List<Jugador> jugadores) async {
    if (_initialized) return;

    final appState = Provider.of<AppProvider>(context, listen: false);

    if (widget.partido.finalizado) {
      // Si el partido está finalizado, cargamos los datos ya consolidados en DB
      final asistenciasList = await appState.getAsistenciasPartido(widget.partido.id!);
      final statsList = await appState.getEstadisticasPartido(widget.partido.id!);

      for (var j in jugadores) {
        final asis = asistenciasList.where((a) => a.jugadorId == j.id);
        _attendance[j.id!] = asis.isNotEmpty ? asis.first.asistio : false;

        final stat = statsList.where((s) => s.jugadorId == j.id);
        if (stat.isNotEmpty) {
          _goals[j.id!] = stat.first.goles;
          _assists[j.id!] = stat.first.asistencias;
          _yellows[j.id!] = stat.first.amarillas;
          _reds[j.id!] = stat.first.rojas;
        } else {
          _goals[j.id!] = 0;
          _assists[j.id!] = 0;
          _yellows[j.id!] = 0;
          _reds[j.id!] = 0;
        }
      }
    } else {
      // Si está pendiente, inicializamos con valores por defecto
      for (var j in jugadores) {
        _attendance[j.id!] = true; // Por defecto todos asistieron
        _goals[j.id!] = 0;
        _assists[j.id!] = 0;
        _yellows[j.id!] = 0;
        _reds[j.id!] = 0;
      }
    }

    if (mounted) {
      setState(() {
        _initialized = true;
      });
    }
  }

  // Goles locales dinámicos calculados a partir de los goles individuales ingresados
  int get _localGoalsCalculated {
    int total = 0;
    _goals.forEach((jugadorId, goles) {
      // Solo contar goles si el jugador asistió
      if (_attendance[jugadorId] == true) {
        total += goles;
      }
    });
    return total;
  }

  void _finalizarEncuentro() async {
    final appState = Provider.of<AppProvider>(context, listen: false);

    // Mapear mapas a listas
    final List<AsistenciaPartido> asistenciasToSave = [];
    final List<EstadisticaJugadorPartido> estadisticasToSave = [];

    _attendance.forEach((jugadorId, asistio) {
      asistenciasToSave.add(AsistenciaPartido(
        partidoId: widget.partido.id!,
        jugadorId: jugadorId,
        asistio: asistio,
      ));

      if (asistio) {
        estadisticasToSave.add(EstadisticaJugadorPartido(
          partidoId: widget.partido.id!,
          jugadorId: jugadorId,
          goles: _goals[jugadorId] ?? 0,
          asistencias: _assists[jugadorId] ?? 0,
          amarillas: _yellows[jugadorId] ?? 0,
          rojas: _reds[jugadorId] ?? 0,
        ));
      }
    });

    await appState.guardarAsistenciaYEstadisticas(
      partidoId: widget.partido.id!,
      asistencias: asistenciasToSave,
      estadisticas: estadisticasToSave,
      golesFavor: _localGoalsCalculated,
      golesContra: _rivalGoals,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estadísticas y asistencia del partido guardadas con éxito.')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppProvider>(context);
    final jugadoresList = appState.jugadores;

    // Inicializar mapas locales si aún no lo están
    if (jugadoresList.isNotEmpty && !_initialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_initialized) {
          _initializeLocalData(jugadoresList);
        }
      });
    }

    if (!_initialized) {
      return const Scaffold(
        backgroundColor: Color(0xFF111111),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF00FF88))),
      );
    }

    final isReadOnly = widget.partido.finalizado;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Marcador y Estadísticas', style: TextStyle(color: Colors.white)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF00FF88),
          labelColor: const Color(0xFF00FF88),
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(icon: Icon(Icons.playlist_add_check), text: 'Asistencia'),
            Tab(icon: Icon(Icons.sports), text: 'Estadísticas Jugadores'),
          ],
        ),
      ),
      body: Column(
        children: [
          // PANEL SUPERIOR DE MARCADOR DINÁMICO
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF2B2B2B),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Equipo Local
                Expanded(
                  child: Column(
                    children: [
                      Text(appState.teamName, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      const Text('Local', style: TextStyle(fontSize: 10, color: Color(0xFFFFFFFF))),
                    ],
                  ),
                ),

                // Marcador dinámico
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                  children: [
                    Text(
                      '$_localGoalsCalculated',
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF00FF88)),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('-', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white24)),
                    ),
                    // Si es editable, permitimos cambiar goles del rival con botones
                    if (!isReadOnly) ...[
                      Column(
                        children: [
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, color: Color(0xFFEF4444), size: 20),
                                onPressed: () {
                                  if (_rivalGoals > 0) {
                                    setState(() {
                                      _rivalGoals--;
                                    });
                                  }
                                },
                              ),
                              Text(
                                '$_rivalGoals',
                                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, color: Color(0xFF00FF88), size: 20),
                                onPressed: () {
                                  setState(() {
                                    _rivalGoals++;
                                  });
                                },
                              ),
                            ],
                          ),
                          const Text('Rival', style: TextStyle(fontSize: 10, color: Color(0xFFFFFFFF))),
                        ],
                      ),
                    ] else ...[
                      Column(
                        children: [
                          Text(
                            '$_rivalGoals',
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const Text('Rival', style: TextStyle(fontSize: 10, color: Color(0xFFFFFFFF))),
                        ],
                      ),
                    ],
                    ],
                  ),
                ),

                // Equipo Rival
                Expanded(
                  child: Column(
                    children: [
                      Text(widget.partido.rival, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      const Text('Rival', style: TextStyle(fontSize: 10, color: Color(0xFFFFFFFF))),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // CONTENIDO DE PESTAÑAS
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 1. Control de Asistencia
                _buildAttendanceTab(jugadoresList, isReadOnly),
                
                // 2. Registro de Estadísticas
                _buildStatsTab(jugadoresList, isReadOnly),
              ],
            ),
          ),

          // Botón Finalizar Partido (solo visible para Admin/Coach si no está finalizado)
          if (!isReadOnly)
            Container(
              padding: const EdgeInsets.all(16),
              color: const Color(0xFF2B2B2B),
              child: ElevatedButton(
                onPressed: _finalizarEncuentro,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00FF88),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                ),
                child: const Text(
                  'FINALIZAR Y GUARDAR ENCUENTRO',
                  style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- DISEÑO TABS ---
  Widget _buildAttendanceTab(List<Jugador> jugadores, bool isReadOnly) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: jugadores.length,
      itemBuilder: (context, idx) {
        final j = jugadores[idx];
        final asistio = _attendance[j.id] ?? true;

        return Card(
          color: const Color(0xFF2B2B2B),
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF111111),
              child: Text('${j.numero}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            title: Text(j.nombreCompleto, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(j.posicionPrincipal, style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 11)),
            trailing: isReadOnly
                ? Icon(
                    asistio ? Icons.check_circle : Icons.cancel,
                    color: asistio ? const Color(0xFF00FF88) : const Color(0xFFEF4444),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Ausente ✘
                      InkWell(
                        onTap: () {
                          setState(() {
                            _attendance[j.id!] = false;
                            // Si está ausente, forzamos estadísticas en cero
                            _goals[j.id!] = 0;
                            _assists[j.id!] = 0;
                            _yellows[j.id!] = 0;
                            _reds[j.id!] = 0;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: !asistio ? const Color(0xFFEF4444) : Colors.black26,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.close, color: !asistio ? Colors.white : Colors.white24, size: 18),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Asistió ✔
                      InkWell(
                        onTap: () {
                          setState(() {
                            _attendance[j.id!] = true;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: asistio ? const Color(0xFF00FF88) : Colors.black26,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.check, color: asistio ? Colors.white : Colors.white24, size: 18),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildStatsTab(List<Jugador> jugadores, bool isReadOnly) {
    // Solo mostramos jugadores que asistieron a este encuentro
    final presentes = jugadores.where((j) => _attendance[j.id] == true).toList();

    if (presentes.isEmpty) {
      return const Center(
        child: Text(
          'Marque la asistencia primero (debe haber jugadores presentes).',
          style: TextStyle(color: Color(0xFFFFFFFF)),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: presentes.length,
      itemBuilder: (context, idx) {
        final j = presentes[idx];
        final g = _goals[j.id] ?? 0;
        final a = _assists[j.id] ?? 0;
        final y = _yellows[j.id] ?? 0;
        final r = _reds[j.id] ?? 0;

        return GlassCard(
          padding: const EdgeInsets.all(12),
          borderRadius: 14,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Identificador Jugador
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: const Color(0xFF00FF88),
                    child: Text('${j.numero}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  const SizedBox(width: 8),
                  Text(j.nombreCompleto, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  const Spacer(),
                  Text(j.posicionPrincipal, style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 11)),
                ],
              ),
              const Divider(color: Colors.white10, height: 16),

              // Controles Deportivos (Goles, Asistencias, Amarillas, Rojas)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('⚽ Goles', g, isReadOnly, (val) {
                    setState(() {
                      _goals[j.id!] = val;
                    });
                  }),
                  _buildStatItem('🎯 Asist.', a, isReadOnly, (val) {
                    setState(() {
                      _assists[j.id!] = val;
                    });
                  }),
                  _buildStatItem('🟨 Amar.', y, isReadOnly, (val) {
                    setState(() {
                      _yellows[j.id!] = val;
                    });
                  }, maxVal: 2),
                  _buildStatItem('🟥 Rojas', r, isReadOnly, (val) {
                    setState(() {
                      _reds[j.id!] = val;
                    });
                  }, maxVal: 1),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, int value, bool isReadOnly, ValueChanged<int> onChanged, {int maxVal = 99}) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Row(
          children: [
            if (!isReadOnly)
              InkWell(
                onTap: () {
                  if (value > 0) onChanged(value - 1);
                },
                child: const Icon(Icons.remove_circle, color: Color(0xFFEF4444), size: 18),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                '$value',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            if (!isReadOnly)
              InkWell(
                onTap: () {
                  if (value < maxVal) onChanged(value + 1);
                },
                child: const Icon(Icons.add_circle, color: Color(0xFF00FF88), size: 18),
              ),
          ],
        ),
      ],
    );
  }
}
