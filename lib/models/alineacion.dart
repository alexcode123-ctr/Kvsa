class Alineacion {
  final int? id;
  final String nombre;
  final String fecha;
  final String formacion; // '4-4-2', '4-3-3', '3-5-2', '4-2-3-1', '5-3-2', '4-5-1'

  Alineacion({
    this.id,
    required this.nombre,
    required this.fecha,
    required this.formacion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'fecha': fecha,
      'formacion': formacion,
    };
  }

  factory Alineacion.fromMap(Map<String, dynamic> map) {
    return Alineacion(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      fecha: map['fecha'] ?? '',
      formacion: map['formacion'] ?? '4-4-2',
    );
  }
}

class PosicionAlineacion {
  final int? id;
  final int alineacionId;
  final int jugadorId;
  final double x; // Coordenada X (normalizada o porcentual para responsividad)
  final double y; // Coordenada Y

  PosicionAlineacion({
    this.id,
    required this.alineacionId,
    required this.jugadorId,
    required this.x,
    required this.y,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alineacion_id': alineacionId,
      'jugador_id': jugadorId,
      'x': x,
      'y': y,
    };
  }

  factory PosicionAlineacion.fromMap(Map<String, dynamic> map) {
    return PosicionAlineacion(
      id: map['id'],
      alineacionId: map['alineacion_id'],
      jugadorId: map['jugador_id'],
      x: (map['x'] as num).toDouble(),
      y: (map['y'] as num).toDouble(),
    );
  }
}
