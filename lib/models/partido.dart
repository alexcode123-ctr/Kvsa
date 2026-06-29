class Partido {
  final int? id;
  final String fecha;
  final String hora;
  final String rival;
  final String lugar;
  final String torneo;
  final int golesFavor;
  final int golesContra;
  final bool finalizado; // Si ya se registraron estadísticas y asistencia final

  Partido({
    this.id,
    required this.fecha,
    required this.hora,
    required this.rival,
    required this.lugar,
    required this.torneo,
    this.golesFavor = 0,
    this.golesContra = 0,
    this.finalizado = false,
  });

  String get resultadoText {
    if (!finalizado) return 'Pendiente';
    return '$golesFavor - $golesContra';
  }

  Partido copyWith({
    int? id,
    String? fecha,
    String? hora,
    String? rival,
    String? lugar,
    String? torneo,
    int? golesFavor,
    int? golesContra,
    bool? finalizado,
  }) {
    return Partido(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      hora: hora ?? this.hora,
      rival: rival ?? this.rival,
      lugar: lugar ?? this.lugar,
      torneo: torneo ?? this.torneo,
      golesFavor: golesFavor ?? this.golesFavor,
      golesContra: golesContra ?? this.golesContra,
      finalizado: finalizado ?? this.finalizado,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fecha': fecha,
      'hora': hora,
      'rival': rival,
      'lugar': lugar,
      'torneo': torneo,
      'goles_favor': golesFavor,
      'goles_contra': golesContra,
      'finalizado': finalizado ? 1 : 0,
    };
  }

  factory Partido.fromMap(Map<String, dynamic> map) {
    return Partido(
      id: map['id'],
      fecha: map['fecha'] ?? '',
      hora: map['hora'] ?? '',
      rival: map['rival'] ?? '',
      lugar: map['lugar'] ?? '',
      torneo: map['torneo'] ?? '',
      golesFavor: map['goles_favor'] ?? 0,
      golesContra: map['goles_contra'] ?? 0,
      finalizado: (map['finalizado'] ?? 0) == 1,
    );
  }
}

class AsistenciaPartido {
  final int partidoId;
  final int jugadorId;
  final bool asistio;

  AsistenciaPartido({
    required this.partidoId,
    required this.jugadorId,
    required this.asistio,
  });

  Map<String, dynamic> toMap() {
    return {
      'partido_id': partidoId,
      'jugador_id': jugadorId,
      'asistio': asistio ? 1 : 0,
    };
  }

  factory AsistenciaPartido.fromMap(Map<String, dynamic> map) {
    return AsistenciaPartido(
      partidoId: map['partido_id'],
      jugadorId: map['jugador_id'],
      asistio: (map['asistio'] ?? 0) == 1,
    );
  }
}

class EstadisticaJugadorPartido {
  final int? id;
  final int partidoId;
  final int jugadorId;
  final int goles;
  final int asistencias;
  final int amarillas;
  final int rojas;

  EstadisticaJugadorPartido({
    this.id,
    required this.partidoId,
    required this.jugadorId,
    this.goles = 0,
    this.asistencias = 0,
    this.amarillas = 0,
    this.rojas = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'partido_id': partidoId,
      'jugador_id': jugadorId,
      'goles': goles,
      'asistencias': asistencias,
      'amarillas': amarillas,
      'rojas': rojas,
    };
  }

  factory EstadisticaJugadorPartido.fromMap(Map<String, dynamic> map) {
    return EstadisticaJugadorPartido(
      id: map['id'],
      partidoId: map['partido_id'],
      jugadorId: map['jugador_id'],
      goles: map['goles'] ?? 0,
      asistencias: map['asistencias'] ?? 0,
      amarillas: map['amarillas'] ?? 0,
      rojas: map['rojas'] ?? 0,
    );
  }
}
