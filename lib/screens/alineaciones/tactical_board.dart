import 'package:flutter/material.dart';
import '../../widgets/gradient_pitch.dart';

class TacticalBoardScreen extends StatefulWidget {
  final List<Map<String, dynamic>>? initialNodes;
  const TacticalBoardScreen({super.key, this.initialNodes});

  @override
  State<TacticalBoardScreen> createState() => _TacticalBoardScreenState();
}

class _TacticalBoardScreenState extends State<TacticalBoardScreen> {
  final GlobalKey _pitchKey = GlobalKey();

  // nodos tácticos en la cancha libres
  final List<Map<String, dynamic>> _nodes = [];
  late final List<Map<String, dynamic>> _initialDefaults;

  @override
  void initState() {
    super.initState();

    // Posiciones iniciales
    _initialDefaults = [
      {'x': 50.0, 'y': 90.0}, // POR
      {'x': 20.0, 'y': 75.0}, // LD
      {'x': 40.0, 'y': 80.0}, // DFC
      {'x': 60.0, 'y': 80.0}, // DFC
      {'x': 80.0, 'y': 75.0}, // LI
      {'x': 20.0, 'y': 45.0}, // MD
      {'x': 40.0, 'y': 50.0}, // MC
      {'x': 60.0, 'y': 50.0}, // MC
      {'x': 80.0, 'y': 45.0}, // MI
      {'x': 40.0, 'y': 25.0}, // DEL
      {'x': 60.0, 'y': 25.0}, // DEL
    ];
    _nodes.addAll(_initialDefaults.map((n) => Map<String, dynamic>.from(n)));
    // Si vienen nodos iniciales, las usamos (sobrescribe posiciones iniciales)
    if (widget.initialNodes != null && widget.initialNodes!.isNotEmpty) {
      _nodes.clear();
      for (var n in widget.initialNodes!) {
        _nodes.add({
          'x': (n['x'] as num).toDouble(),
          'y': (n['y'] as num).toDouble(),
          'jugadorId': n['jugadorId'],
        });
      }
    }
  }

  void _resetBoard() {
    setState(() {
      _nodes.clear();
      _nodes.addAll(_initialDefaults.map((n) => Map<String, dynamic>.from(n)));
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pizarra reiniciada')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      extendBodyBehindAppBar: true,
        appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context, _nodes),
        ),
        title: const Text('Pizarra Libre', style: TextStyle(color: Colors.white, fontSize: 16)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            tooltip: 'Resetear pizarra',
            onPressed: _resetBoard,
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _nodes),
            child: const Text('Hecho', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, screenConstraints) {
            return Center(
              child: Container(
                width: screenConstraints.maxWidth,
                height: screenConstraints.maxHeight,
                padding: const EdgeInsets.all(12),
                child: GradientPitch(
                  child: LayoutBuilder(
                    builder: (context, pitchConstraints) {
                      return Stack(
                        key: _pitchKey,
                        children: [
                          // Renderizar las fichas
                          ...List.generate(11, (index) {
                            final double posX = (_nodes[index]['x']! / 100) * pitchConstraints.maxWidth;
                            final double posY = (_nodes[index]['y']! / 100) * pitchConstraints.maxHeight;

                            Widget widgetNode = Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: const Color(0xFF00FF88),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black, width: 2),
                                boxShadow: const [
                                  BoxShadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 2)),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            );

                            return Positioned(
                              left: posX - 15,
                              top: posY - 15,
                              child: Draggable(
                                dragAnchorStrategy: pointerDragAnchorStrategy,
                                feedbackOffset: const Offset(-15, -15),
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: Transform.scale(
                                    scale: 1.2,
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
                                  final double newX = (localOffset.dx / pitchBox.size.width) * 100;
                                  final double newY = (localOffset.dy / pitchBox.size.height) * 100;

                                  setState(() {
                                    _nodes[index]['x'] = newX.clamp(0.0, 100.0);
                                    _nodes[index]['y'] = newY.clamp(0.0, 100.0);
                                  });
                                },
                                child: widgetNode,
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
