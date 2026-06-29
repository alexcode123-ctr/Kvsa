import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/app_provider.dart';
import '../../models/jugador.dart';
import '../../models/alineacion.dart';
import '../../widgets/gradient_pitch.dart';
import 'tactical_board.dart';

class TacticalBuilderScreen extends StatefulWidget {
  final Alineacion? alineacion;

  const TacticalBuilderScreen({super.key, this.alineacion});

  @override
  State<TacticalBuilderScreen> createState() => _TacticalBuilderScreenState();
}

class _TacticalBuilderScreenState extends State<TacticalBuilderScreen> {
  final _nameController = TextEditingController();
  final ScreenshotController _screenshotController = ScreenshotController();
  final GlobalKey _pitchKey = GlobalKey();
  String _selectedFormation = '4-4-2';
  bool _showBandeja = true;

  // 11 nodos tácticos en la cancha (id del nodo -> datos del nodo)
  // Cada elemento es: { 'label': 'DEL', 'x': 50.0, 'y': 25.0, 'jugadorId': null }
  final List<Map<String, dynamic>> _nodes = [];

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.alineacion?.nombre ?? 'Mi Táctica ${DateTime.now().day}/${DateTime.now().month}';
    _selectedFormation = widget.alineacion?.formacion ?? '4-4-2';
    
    // Validar que la formación sea válida
    final validFormations = ['4-4-2', '4-3-3', '3-5-2', '4-2-3-1', '5-3-2', '4-5-1', 'Personalizada'];
    if (!validFormations.contains(_selectedFormation)) {
      _selectedFormation = '4-4-2';
    }

    if (widget.alineacion != null) {
      _loadAlineacionExistente();
    } else {
      _applyPredefinedFormation();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showResetMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _loadAlineacionExistente() async {
    final appState = Provider.of<AppProvider>(context, listen: false);
    final posiciones = await appState.loadPosicionesAlineacion(widget.alineacion!.id!);
    
    // Rellenamos los nodos según las posiciones cargadas
    final defaultPos = _getPredefinedPositions(_selectedFormation);
    setState(() {
      _nodes.clear();
      if (_selectedFormation == 'Personalizada') {
        for (var pos in posiciones) {
          if (pos.jugadorId != 0) {
            String label = 'JUG';
            try {
              final player = appState.jugadores.firstWhere((j) => j.id == pos.jugadorId);
              label = player.posicionPrincipal;
            } catch (_) {}
            
            _nodes.add({
              'label': label,
              'x': pos.x,
              'y': pos.y,
              'jugadorId': pos.jugadorId,
            });
          }
        }
      } else {
        for (int i = 0; i < 11; i++) {
          final label = defaultPos[i]['label'] as String;
          // Buscamos si hay un jugador registrado para esta posición en BD
          int? jugadorId;
          double x = defaultPos[i]['x'] as double;
          double y = defaultPos[i]['y'] as double;

          if (i < posiciones.length) {
            jugadorId = posiciones[i].jugadorId;
            x = posiciones[i].x;
            y = posiciones[i].y;
          }

          _nodes.add({
            'label': label,
            'x': x,
            'y': y,
            'jugadorId': jugadorId,
          });
        }
      }
    });
  }

  void _applyPredefinedFormation() {
    if (_selectedFormation == 'Personalizada') {
      setState(() {
        _nodes.removeWhere((node) => node['jugadorId'] == null || node['jugadorId'] == 0);
      });
      return;
    }

    final defaultPos = _getPredefinedPositions(_selectedFormation);
    setState(() {
      // Si ya teníamos asignados jugadores, intentamos mantenerlos en el nuevo orden
      final List<int?> currentJugadores = _nodes
          .where((n) => n['jugadorId'] != null && n['jugadorId'] != 0)
          .map((n) => n['jugadorId'] as int?)
          .toList();

      _nodes.clear();
      for (int i = 0; i < 11; i++) {
        int? jugId;
        if (i < currentJugadores.length) {
          jugId = currentJugadores[i];
        }

        _nodes.add({
          'label': defaultPos[i]['label'] as String,
          'x': defaultPos[i]['x'] as double,
          'y': defaultPos[i]['y'] as double,
          'jugadorId': jugId,
        });
      }
    });
  }

  List<Map<String, dynamic>> _getPredefinedPositions(String formacion) {
    switch (formacion) {
      case '4-3-3':
        return [
          {'label': 'POR', 'x': 50.0, 'y': 88.0},
          {'label': 'DFC', 'x': 35.0, 'y': 74.0},
          {'label': 'DFC', 'x': 65.0, 'y': 74.0},
          {'label': 'LI', 'x': 15.0, 'y': 70.0},
          {'label': 'LD', 'x': 85.0, 'y': 70.0},
          {'label': 'MC', 'x': 50.0, 'y': 55.0},
          {'label': 'MC', 'x': 30.0, 'y': 44.0},
          {'label': 'MC', 'x': 70.0, 'y': 44.0},
          {'label': 'EI', 'x': 20.0, 'y': 24.0},
          {'label': 'ED', 'x': 80.0, 'y': 24.0},
          {'label': 'DEL', 'x': 50.0, 'y': 18.0},
        ];
      case '3-5-2':
        return [
          {'label': 'POR', 'x': 50.0, 'y': 88.0},
          {'label': 'DFC', 'x': 50.0, 'y': 75.0},
          {'label': 'DFC', 'x': 26.0, 'y': 75.0},
          {'label': 'DFC', 'x': 74.0, 'y': 75.0},
          {'label': 'MC', 'x': 50.0, 'y': 55.0},
          {'label': 'MC', 'x': 32.0, 'y': 55.0},
          {'label': 'MC', 'x': 68.0, 'y': 55.0},
          {'label': 'EI', 'x': 14.0, 'y': 44.0},
          {'label': 'ED', 'x': 86.0, 'y': 44.0},
          {'label': 'DEL', 'x': 35.0, 'y': 24.0},
          {'label': 'DEL', 'x': 65.0, 'y': 24.0},
        ];
      case '4-2-3-1':
        return [
          {'label': 'POR', 'x': 50.0, 'y': 88.0},
          {'label': 'DFC', 'x': 35.0, 'y': 75.0},
          {'label': 'DFC', 'x': 65.0, 'y': 75.0},
          {'label': 'LI', 'x': 15.0, 'y': 72.0},
          {'label': 'LD', 'x': 85.0, 'y': 72.0},
          {'label': 'MCD', 'x': 35.0, 'y': 58.0},
          {'label': 'MCD', 'x': 65.0, 'y': 58.0},
          {'label': 'EI', 'x': 20.0, 'y': 38.0},
          {'label': 'ED', 'x': 80.0, 'y': 38.0},
          {'label': 'MCO', 'x': 50.0, 'y': 36.0},
          {'label': 'DEL', 'x': 50.0, 'y': 18.0},
        ];
      case '5-3-2':
        return [
          {'label': 'POR', 'x': 50.0, 'y': 88.0},
          {'label': 'DFC', 'x': 50.0, 'y': 76.0},
          {'label': 'DFC', 'x': 30.0, 'y': 76.0},
          {'label': 'DFC', 'x': 70.0, 'y': 76.0},
          {'label': 'LI', 'x': 14.0, 'y': 68.0},
          {'label': 'LD', 'x': 86.0, 'y': 68.0},
          {'label': 'MC', 'x': 50.0, 'y': 50.0},
          {'label': 'MC', 'x': 28.0, 'y': 50.0},
          {'label': 'MC', 'x': 72.0, 'y': 50.0},
          {'label': 'DEL', 'x': 35.0, 'y': 24.0},
          {'label': 'DEL', 'x': 65.0, 'y': 24.0},
        ];
      case '4-5-1':
        return [
          {'label': 'POR', 'x': 50.0, 'y': 88.0},
          {'label': 'DFC', 'x': 35.0, 'y': 75.0},
          {'label': 'DFC', 'x': 65.0, 'y': 75.0},
          {'label': 'LI', 'x': 15.0, 'y': 72.0},
          {'label': 'LD', 'x': 85.0, 'y': 72.0},
          {'label': 'MCD', 'x': 50.0, 'y': 58.0},
          {'label': 'MC', 'x': 34.0, 'y': 44.0},
          {'label': 'MC', 'x': 66.0, 'y': 44.0},
          {'label': 'EI', 'x': 16.0, 'y': 38.0},
          {'label': 'ED', 'x': 84.0, 'y': 38.0},
          {'label': 'DEL', 'x': 50.0, 'y': 20.0},
        ];
      case '4-4-2':
      default:
        return [
          {'label': 'POR', 'x': 50.0, 'y': 88.0},
          {'label': 'DFC', 'x': 35.0, 'y': 75.0},
          {'label': 'DFC', 'x': 65.0, 'y': 75.0},
          {'label': 'LI', 'x': 15.0, 'y': 72.0},
          {'label': 'LD', 'x': 85.0, 'y': 72.0},
          {'label': 'MC', 'x': 35.0, 'y': 50.0},
          {'label': 'MC', 'x': 65.0, 'y': 50.0},
          {'label': 'EI', 'x': 16.0, 'y': 44.0},
          {'label': 'ED', 'x': 86.0, 'y': 44.0},
          {'label': 'DEL', 'x': 38.0, 'y': 22.0},
          {'label': 'DEL', 'x': 62.0, 'y': 22.0},
        ];
    }
  }

  void _showPlayerSelectionSheet(int nodeIdx) {
    final appState = Provider.of<AppProvider>(context, listen: false);
    
    // Obtenemos los jugadores que ya están en la cancha para mostrarlos como ocupados
    final ocupados = _nodes.map((n) => n['jugadorId'] as int?).where((id) => id != null).toSet();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF2B2B2B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final sheetScroll = ScrollController();
        int currentIdx = 0;
        // Iniciamos el índice en el jugador asignado si existe
        final assignedId = _nodes[nodeIdx]['jugadorId'] as int?;
        if (assignedId != null) {
          final pos = appState.jugadores.indexWhere((j) => j.id == assignedId);
          if (pos >= 0) currentIdx = pos + 1; // +1 por la opción Vacante
        }

        return StatefulBuilder(builder: (context, setModalState) {
          void _goToIndex(int idx) {
            final itemHeight = 72.0;
            final target = (idx * itemHeight).clamp(0.0, sheetScroll.position.hasContentDimensions ? sheetScroll.position.maxScrollExtent : double.infinity);
            sheetScroll.animateTo(target, duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
            setModalState(() => currentIdx = idx);
          }

          return SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'Asignar Jugador a ${_nodes[nodeIdx]['label']}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.arrow_upward, color: Colors.white70),
                      onPressed: () {
                        final next = (currentIdx - 1).clamp(0, appState.jugadores.length);
                        _goToIndex(next);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_downward, color: Colors.white70),
                      onPressed: () {
                        final next = (currentIdx + 1).clamp(0, appState.jugadores.length);
                        _goToIndex(next);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    controller: sheetScroll,
                    itemCount: appState.jugadores.length + 1, // +1 para opción Vacante
                    itemExtent: 72,
                    itemBuilder: (context, idx) {
                      if (idx == 0) {
                        return ListTile(
                          leading: const Icon(Icons.person_remove, color: Colors.redAccent),
                          title: const Text('Dejar Vacante', style: TextStyle(color: Colors.redAccent)),
                          selected: currentIdx == 0,
                          onTap: () {
                            setState(() {
                              _nodes[nodeIdx]['jugadorId'] = null;
                            });
                            Navigator.pop(context);
                          },
                        );
                      }

                      final j = appState.jugadores[idx - 1];
                      final estaAsignado = ocupados.contains(j.id);
                      final esMismo = _nodes[nodeIdx]['jugadorId'] == j.id;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF111111),
                          child: Text('${j.numero}', style: const TextStyle(color: Colors.white)),
                        ),
                        title: Text(j.nombreCompleto, style: TextStyle(color: esMismo ? const Color(0xFF00FF88) : Colors.white)),
                        subtitle: Text(j.posicionPrincipal, style: const TextStyle(color: Color(0xFFFFFFFF))),
                        trailing: estaAsignado
                            ? esMismo
                                ? const Icon(Icons.check_circle, color: Color(0xFF00FF88))
                                : const Text('En Cancha', style: TextStyle(color: Colors.white30, fontSize: 11))
                            : null,
                        enabled: !estaAsignado || esMismo,
                        selected: currentIdx == idx,
                        onTap: () {
                          setState(() {
                            _nodes[nodeIdx]['jugadorId'] = j.id;
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      });
      },
    );
  }

  void _saveAlineacion() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingrese un nombre para la alineación.')),
      );
      return;
    }

    final appState = Provider.of<AppProvider>(context, listen: false);

    // Creamos la alineación
    final alineacion = Alineacion(
      id: widget.alineacion?.id,
      nombre: _nameController.text.trim(),
      fecha: widget.alineacion?.fecha ?? '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
      formacion: _selectedFormation,
    );

    // Mapeamos los nodos a PosicionAlineacion
    final List<PosicionAlineacion> posiciones = [];
    for (var node in _nodes) {
      posiciones.add(PosicionAlineacion(
        alineacionId: widget.alineacion?.id ?? 0,
        jugadorId: node['jugadorId'] ?? 0, // 0 para vacante
        x: node['x'],
        y: node['y'],
      ));
    }

    // Guardar
    if (widget.alineacion == null) {
      await appState.addAlineacion(alineacion, posiciones);
    } else {
      // Para editar, eliminamos el anterior e insertamos el nuevo
      await appState.removeAlineacion(widget.alineacion!.id!);
      await appState.addAlineacion(alineacion, posiciones);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alineación guardada correctamente.')),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _exportLineupToImage() async {
    try {
      final imageBytes = await _screenshotController.capture();
      if (imageBytes != null) {
        // Save to Gallery
        await Gal.putImageBytes(imageBytes);

        // Save to temporary file for sharing
        final tempDir = await getTemporaryDirectory();
        final file = await File('${tempDir.path}/tactica_share.png').create();
        await file.writeAsBytes(imageBytes);

        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: const Color(0xFF2B2B2B),
              title: const Text('Alineación Exportada', style: TextStyle(color: Colors.white)),
              content: const Text(
                  'La pizarra táctica se ha guardado exitosamente en tu galería fotográfica.', 
                  style: TextStyle(color: Color(0xFFFFFFFF))),
              actions: [
                TextButton(
                  child: const Text('Compartir', style: TextStyle(color: Color(0xFF00FF88))),
                  onPressed: () {
                    Navigator.pop(context);
                    SharePlus.instance.share(ShareParams(
                      files: [XFile(file.path)],
                      text: 'Mira mi táctica en KVS Football Manager'
                    ));
                  },
                ),
                TextButton(
                  child: const Text('Excelente', style: TextStyle(color: Color(0xFF00FF88))),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error al exportar pizarra táctica: $e');
    }
  }

  Widget _buildVerticalPlayerTray(AppProvider appState) {
    final onPitchIds = _nodes.map((n) => n['jugadorId'] as int?).whereType<int>().toSet();
    final playersInTray = appState.jugadores.where((j) => !onPitchIds.contains(j.id)).toList();

    return playersInTray.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF00FF88), size: 32),
                const SizedBox(height: 8),
                const Text(
                  '✅ Todos en cancha',
                  style: TextStyle(color: Color(0xFF00FF88), fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          )
        : ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            itemCount: playersInTray.length,
            itemBuilder: (context, index) {
              final jugador = playersInTray[index];

              final trayCard = Container(
                margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2B2B2B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: jugador.juvenil
                        ? const Color(0xFF10B981).withValues(alpha: 0.6)
                        : const Color(0xFF00FF88).withValues(alpha: 0.3),
                    width: jugador.juvenil ? 2 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (jugador.juvenil ? const Color(0xFF10B981) : const Color(0xFF00FF88))
                          .withValues(alpha: 0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: jugador.juvenil
                              ? const Color(0xFF10B981).withValues(alpha: 0.2)
                              : const Color(0xFF111111),
                          child: Text(
                            '${jugador.numero}',
                            style: TextStyle(
                              color: jugador.juvenil ? const Color(0xFF10B981) : Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (jugador.juvenil)
                          Positioned(
                            right: -3,
                            bottom: -3,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF2B2B2B), width: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          jugador.nombre,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          jugador.posicionPrincipal,
                          style: TextStyle(
                            color: jugador.juvenil ? const Color(0xFF10B981) : const Color(0xFF00FF88),
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );

              return Draggable<Jugador>(
                dragAnchorStrategy: pointerDragAnchorStrategy,
                data: jugador,
                feedback: Material(
                  color: Colors.transparent,
                  child: Transform.scale(
                    scale: 1.15,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: jugador.juvenil
                            ? const Color(0xFF10B981).withValues(alpha: 0.95)
                            : const Color(0xFF00FF88).withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: (jugador.juvenil ? const Color(0xFF10B981) : const Color(0xFF00FF88))
                                .withValues(alpha: 0.7),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: jugador.juvenil
                                ? const Color(0xFF10B981).withValues(alpha: 0.3)
                                : Colors.white.withValues(alpha: 0.2),
                            child: Text(
                              '${jugador.numero}',
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                jugador.nombre,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                jugador.posicionPrincipal,
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                childWhenDragging: Opacity(opacity: 0.3, child: trayCard),
                child: trayCard,
              );
            },
          );
  }

  Stack _buildPitchStack(AppProvider appState, BoxConstraints pitchConstraints) {
    return Stack(
      children: [
        // Campo acepta drops en cualquier alineación.
        DragTarget<Jugador>(
          onWillAcceptWithDetails: (details) {
            final alreadyOnPitch = _nodes.any((n) => n['jugadorId'] == details.data.id);
            return !alreadyOnPitch && (_selectedFormation == 'Personalizada' ? _nodes.length < 11 : true);
          },
          onAcceptWithDetails: (details) {
            final RenderBox box = _pitchKey.currentContext!.findRenderObject() as RenderBox;
            final localOffset = box.globalToLocal(details.offset);
            final double newX = ((localOffset.dx) / pitchConstraints.maxWidth) * 100;
            final double newY = ((localOffset.dy) / pitchConstraints.maxHeight) * 100;

            if (_nodes.any((node) => node['jugadorId'] == details.data.id) || _nodes.length >= 11) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Jugador ya en cancha o límite de 11 alcanzado.')),
              );
              return;
            }

            setState(() {
              for (var n in _nodes) {
                if (n['jugadorId'] == details.data.id) n['jugadorId'] = null;
              }
              _nodes.add({
                'label': details.data.posicionPrincipal,
                'x': newX.clamp(0.0, 100.0),
                'y': newY.clamp(0.0, 100.0),
                'jugadorId': details.data.id,
              });
            });
          },
          builder: (context, candidateData, rejectedData) {
            final isHovering = candidateData.isNotEmpty;
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                border: isHovering ? Border.all(color: const Color(0xFF00FF88), width: 3) : null,
                borderRadius: BorderRadius.circular(8),
                color: isHovering ? const Color(0xFF00FF88).withValues(alpha: 0.1) : Colors.transparent,
              ),
              child: isHovering
                  ? const Center(
                      child: Text(
                        '⬇ Soltar aquí',
                        style: TextStyle(color: Color(0xFF00FF88), fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    )
                  : const SizedBox.expand(),
            );
          },
        ),
        ...List.generate(_nodes.length, (index) {
          final node = _nodes[index];
          final double posX = (node['x'] / 100) * pitchConstraints.maxWidth;
          final double posY = (node['y'] / 100) * pitchConstraints.maxHeight;

          Jugador? jugador;
          if (node['jugadorId'] != null) {
            try {
              jugador = appState.jugadores.firstWhere((j) => j.id == node['jugadorId']);
            } catch (_) {}
          }

          final widgetNode = GestureDetector(
            onTap: () {
              _showPlayerSelectionSheet(index);
            },
            onLongPress: () {
              if (_selectedFormation == 'Personalizada') {
                setState(() => _nodes.removeAt(index));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${jugador?.nombre ?? 'Jugador'} retirado de la cancha'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mantén presionado y arrastra para mover al jugador.')),
                );
              }
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: jugador?.juvenil == true
                              ? const Color(0xFF10B981)
                              : (jugador != null ? const Color(0xFF00FF88) : Colors.white70),
                          width: jugador?.juvenil == true ? 3.0 : 2.0,
                        ),
                        color: jugador?.juvenil == true
                            ? const Color(0xFF10B981).withValues(alpha: 0.15)
                            : const Color(0xFF111111),
                        boxShadow: [
                          if (jugador?.juvenil == true)
                            BoxShadow(
                              color: const Color(0xFF10B981).withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          else
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                        ],
                      ),
                      child: CircleAvatar(
                        backgroundColor: jugador != null ? const Color(0xFF2B2B2B) : Colors.white10,
                        backgroundImage: (jugador != null && jugador.foto.isNotEmpty && File(jugador.foto).existsSync())
                            ? FileImage(File(jugador.foto))
                            : null,
                        child: (jugador == null || jugador.foto.isEmpty)
                            ? Text(
                                jugador != null ? '${jugador.numero}' : '?',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: jugador?.juvenil == true ? const Color(0xFF10B981) : Colors.white,
                                ),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: jugador?.juvenil == true
                            ? const Color(0xFF10B981).withValues(alpha: 0.8)
                            : Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        jugador != null ? jugador.nombre : node['label'],
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: jugador?.juvenil == true ? Colors.black87 : Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (jugador?.juvenil == true)
                  Positioned(
                    right: -8,
                    top: -8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10B981).withValues(alpha: 0.6),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Text(
                        'JUV',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );

          return Positioned(
            left: posX - 19,
            top: posY - 19,
            child: Draggable<int>(
              dragAnchorStrategy: pointerDragAnchorStrategy,
              data: index,
              feedback: Material(
                color: Colors.transparent,
                child: Transform.scale(
                  scale: 1.1,
                  child: widgetNode,
                ),
              ),
              childWhenDragging: Opacity(
                opacity: 0.3,
                child: widgetNode,
              ),
              onDragEnd: (details) {
                final RenderBox pitchBox = _pitchKey.currentContext!.findRenderObject() as RenderBox;
                final localOffset = pitchBox.globalToLocal(details.offset);
                final bool outside = localOffset.dx < 0 || localOffset.dy < 0 || localOffset.dx > pitchConstraints.maxWidth || localOffset.dy > pitchConstraints.maxHeight;
                if (outside) {
                  // En personalizada, remover jugador de la cancha
                  if (_selectedFormation == 'Personalizada') {
                    setState(() => _nodes.removeAt(index));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${jugador?.nombre ?? 'Jugador'} retirado de la cancha'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No puedes soltar fuera de la cancha. Mantengo la posición anterior.')),
                    );
                  }
                } else {
                  setState(() {
                    final double newX = ((localOffset.dx) / pitchConstraints.maxWidth) * 100;
                    final double newY = ((localOffset.dy) / pitchConstraints.maxHeight) * 100;
                    _nodes[index]['x'] = newX.clamp(0.0, 100.0);
                    _nodes[index]['y'] = newY.clamp(0.0, 100.0);
                  });
                }
              },
              child: widgetNode,
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Constructor Táctico', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Color(0xFF3B82F6)),
            tooltip: 'Exportar a Imagen',
            onPressed: _exportLineupToImage,
          ),
          IconButton(
            icon: const Icon(Icons.save, color: Color(0xFF00FF88)),
              tooltip: 'Guardar Táctica',
              onPressed: _saveAlineacion,
            ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final appState = Provider.of<AppProvider>(context);
          final double pitchWidth = constraints.maxWidth * 0.95;
          final double pitchHeight = constraints.maxHeight * 0.78;

          if (_selectedFormation == 'Personalizada') {
            // ✅ Modo personalizado: layout mejorado - bandeja horizontal en top
            return Column(
              children: [
                // Barra de Configuración
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B2B2B),
                    border: Border(
                      bottom: BorderSide(color: const Color(0xFF00FF88).withValues(alpha: 0.2), width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Dropdown Formación
                      Expanded(
                        flex: 2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF111111),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF00FF88).withValues(alpha: 0.2), width: 1),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              dropdownColor: const Color(0xFF2B2B2B),
                              value: _selectedFormation,
                              isExpanded: true,
                              style: const TextStyle(color: Color(0xFF00FF88), fontSize: 11, fontWeight: FontWeight.bold),
                              items: ['4-4-2', '4-3-3', '3-5-2', '4-2-3-1', '5-3-2', '4-5-1', 'Personalizada']
                                  .map((form) => DropdownMenuItem(value: form, child: Text(form)))
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedFormation = val!;
                                  _applyPredefinedFormation();
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // TextField Nombre
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _nameController,
                          style: const TextStyle(color: Colors.white, fontSize: 11),
                          decoration: InputDecoration(
                            hintText: 'Nombre',
                            hintStyle: const TextStyle(color: Colors.white54, fontSize: 10),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: const Color(0xFF00FF88).withValues(alpha: 0.2), width: 1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Color(0xFF00FF88), width: 1.5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            filled: true,
                            fillColor: const Color(0xFF111111),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Botón Reset
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: IconButton(
                          icon: const Icon(Icons.refresh_rounded, color: Color(0xFF00FF88), size: 18),
                          tooltip: 'Resetear',
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            setState(() => _nodes.clear());
                            _showResetMessage('🔄 Pizarra restablecida');
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                

                
                // ✅ Pizarra táctica - ocupa más espacio
                Expanded(
                  child: Center(
                    child: Container(
                      width: pitchWidth,
                      height: pitchHeight,
                      padding: const EdgeInsets.all(16),
                      child: Screenshot(
                        controller: _screenshotController,
                        child: GradientPitch(
                          key: _pitchKey,
                          child: LayoutBuilder(
                            builder: (context, pitchConstraints) {
                              return _buildPitchStack(appState, pitchConstraints);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                
                // ✅ Barra toggle de bandeja
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B2B2B),
                    border: Border(
                      top: BorderSide(color: const Color(0xFF00FF88).withValues(alpha: 0.15), width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.people, color: Color(0xFF00FF88), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            '${appState.jugadores.length - _nodes.map((n) => n['jugadorId'] as int?).whereType<int>().length}/${appState.jugadores.length} disponibles',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF00FF88), fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00FF88).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${_nodes.length}/11',
                          style: const TextStyle(fontSize: 10, color: Color(0xFF00FF88), fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _showBandeja ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
                          color: const Color(0xFF00FF88),
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() => _showBandeja = !_showBandeja);
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
                      ),
                    ],
                  ),
                ),
                
                // ✅ Bandeja deslizable - solo si está abierta
                if (_showBandeja)
                  Container(
                    height: 140,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      border: Border(
                        top: BorderSide(color: const Color(0xFF00FF88).withValues(alpha: 0.15), width: 1),
                      ),
                    ),
                    child: _buildVerticalPlayerTray(appState),
                  ),
              ],
            );
          } else {
            // Modo formaciones predefinidas: layout vertical original
            return Column(
              children: [
              // Barra de Configuración de Alineación
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: const Color(0xFF2B2B2B),
                child: Row(
                  children: [
                    // Selector de Formación
                    Expanded(
                      flex: 2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111111),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            dropdownColor: const Color(0xFF2B2B2B),
                            value: _selectedFormation,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            items: ['4-4-2', '4-3-3', '3-5-2', '4-2-3-1', '5-3-2', '4-5-1', 'Personalizada']
                                .map((form) => DropdownMenuItem(value: form, child: Text(form)))
                                .toList(),
                            onChanged: (val) {
                              setState(() {
                                _selectedFormation = val!;
                                _applyPredefinedFormation();
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Campo Nombre
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _nameController,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        enabled: true,
                        decoration: InputDecoration(
                          hintText: 'Nombre de la alineación',
                          hintStyle: const TextStyle(color: Color(0xFFFFFFFF)),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: Color(0xFF00FF88)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: const Color(0xFF111111),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Botones de acciones extra (solo visible para Personalizada)
                    if (_selectedFormation == 'Personalizada') ...[
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.white70),
                        tooltip: 'Resetear pizarra personalizada',
                        onPressed: () {
                          setState(() {
                            _nodes.clear();
                          });
                          _showResetMessage('Pizarra personalizada restablecida');
                        },
                      ),
                    ],
                  ],
                ),
              ),

              // Pizarra Táctica (Stack Interactive)
              Expanded(
                flex: _selectedFormation == 'Personalizada' ? 3 : 4,
                child: Center(
                  child: Container(
                    width: pitchWidth,
                    height: pitchHeight,
                    padding: const EdgeInsets.all(16),
                    child: Screenshot(
                      controller: _screenshotController,
                      child: GradientPitch(
                        key: _pitchKey,
                        child: LayoutBuilder(
                          builder: (context, pitchConstraints) {
                            return _buildPitchStack(appState, pitchConstraints);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Barra de instrucciones + Bandeja de jugadores (solo modo Personalizada)
              if (_selectedFormation == 'Personalizada') _buildPlayerTray(appState)
              else Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                color: const Color(0xFF2B2B2B),
                width: double.infinity,
                child: const Text(
                  '💡 Puedes arrastrar jugadores desde la bandeja y soltarlos libremente en la cancha en cualquier alineación. Toca para elegir un jugador manualmente.',
                  style: TextStyle(fontSize: 10, color: Color(0xFFFFFFFF)),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          );
          }
        }
        ,
      ),
    );
  }

  Widget _buildPlayerTray(AppProvider appState) {
    final onPitchIds = _nodes.map((n) => n['jugadorId'] as int?).whereType<int>().toSet();
    final playersInTray = appState.jugadores.where((j) => !onPitchIds.contains(j.id)).toList();
    final isFull = onPitchIds.length >= 11;

    return Container(
      height: 130,
      color: const Color(0xFF1E1E1E),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            color: const Color(0xFF2B2B2B),
            width: double.infinity,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    isFull
                        ? '✅ ¡Cancha completa! (${_nodes.length}/11)'
                        : '👆 Arrastra jugadores a la cancha • ${_nodes.length}/11',
                    style: TextStyle(
                      fontSize: 10,
                      color: isFull ? const Color(0xFF00FF88) : const Color(0xFFFFFFFF),
                      fontWeight: isFull ? FontWeight.bold : FontWeight.normal,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: const Text(
                    '↔ Desliza la bandeja • Arrastra hacia arriba para añadir',
                    style: TextStyle(fontSize: 10, color: Colors.white38),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: playersInTray.isEmpty
                ? Center(
                    child: Text(
                      isFull ? 'Todos los jugadores están en cancha' : 'No hay más jugadores disponibles',
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: playersInTray.length,
                    itemBuilder: (context, index) {
                      final jugador = playersInTray[index];
                      final canAdd = !isFull;

                      final trayCard = Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Opacity(
                            opacity: canAdd ? 1.0 : 0.4,
                            child: Container(
                              width: 86,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2B2B2B),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: jugador.juvenil
                                      ? const Color(0xFF10B981)
                                      : (canAdd ? const Color(0xFF00FF88).withValues(alpha: 0.4) : Colors.white12),
                                  width: jugador.juvenil ? 2.5 : 1.0,
                                ),
                                boxShadow: jugador.juvenil
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF10B981).withValues(alpha: 0.4),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        )
                                      ]
                                    : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: jugador.juvenil
                                        ? const Color(0xFF10B981).withValues(alpha: 0.2)
                                        : const Color(0xFF111111),
                                    foregroundColor: jugador.juvenil ? const Color(0xFF10B981) : null,
                                    backgroundImage: (jugador.foto.isNotEmpty && File(jugador.foto).existsSync())
                                        ? FileImage(File(jugador.foto))
                                        : null,
                                    child: (jugador.foto.isEmpty || !File(jugador.foto).existsSync())
                                        ? Text(
                                            '${jugador.numero}',
                                            style: TextStyle(
                                              color: jugador.juvenil ? const Color(0xFF10B981) : Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    jugador.nombre,
                                    style: TextStyle(
                                      color: jugador.juvenil ? const Color(0xFF10B981) : Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    jugador.posicionPrincipal,
                                    style: const TextStyle(color: Color(0xFF00FF88), fontSize: 8),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (jugador.juvenil)
                            Positioned(
                              top: -8,
                              right: 2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: const Text(
                                  'JUV',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 7,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );

                      if (!canAdd) return trayCard;

                      return Draggable<Jugador>(
                        dragAnchorStrategy: pointerDragAnchorStrategy,
                        data: jugador,
                        feedback: Material(
                          color: Colors.transparent,
                          child: Transform.scale(
                            scale: 1.15,
                            child: Container(
                              width: 86,
                              decoration: BoxDecoration(
                                color: jugador.juvenil
                                    ? const Color(0xFF10B981).withValues(alpha: 0.95)
                                    : const Color(0xFF00FF88).withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: (jugador.juvenil ? const Color(0xFF10B981) : const Color(0xFF00FF88))
                                        .withValues(alpha: 0.6),
                                    blurRadius: 14,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: jugador.juvenil
                                        ? const Color(0xFF10B981).withValues(alpha: 0.35)
                                        : Colors.white30,
                                    child: Text(
                                      '${jugador.numero}',
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    jugador.nombre,
                                    style: const TextStyle(color: Colors.black87, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        childWhenDragging: Opacity(opacity: 0.3, child: trayCard),
                        child: trayCard,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
