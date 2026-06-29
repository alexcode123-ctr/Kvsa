class Jugador {
  final int? id;
  final String nombre;
  final String apellido;
  final int numero;
  final String posicionPrincipal;
  final String posicionSecundaria;
  final String foto; // Ruta del archivo local
  final String estado; // Activo, Lesionado, Suspendido, Inactivo
  final String telefono;
  final bool juvenil;

  // Estadísticas históricas / acumuladas
  final int goles;
  final int asistencias;
  final int amarillas;
  final int rojas;
  final int jugados;
  final int ausentes;

  Jugador({
    this.id,
    required this.nombre,
    required this.apellido,
    required this.numero,
    required this.posicionPrincipal,
    required this.posicionSecundaria,
    required this.foto,
    required this.estado,
    this.telefono = '',
    this.juvenil = false,
    this.goles = 0,
    this.asistencias = 0,
    this.amarillas = 0,
    this.rojas = 0,
    this.jugados = 0,
    this.ausentes = 0,
  });

  String get nombreCompleto => '$nombre $apellido';

  double get porcentajeAsistencia {
    final total = jugados + ausentes;
    if (total == 0) return 0.0;
    return (jugados / total) * 100.0;
  }

  Jugador copyWith({
    int? id,
    String? nombre,
    String? apellido,
    int? numero,
    String? posicionPrincipal,
    String? posicionSecundaria,
    String? foto,
    String? estado,
    String? telefono,
    bool? juvenil,
    int? goles,
    int? asistencias,
    int? amarillas,
    int? rojas,
    int? jugados,
    int? ausentes,
  }) {
    return Jugador(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      numero: numero ?? this.numero,
      posicionPrincipal: posicionPrincipal ?? this.posicionPrincipal,
      posicionSecundaria: posicionSecundaria ?? this.posicionSecundaria,
      foto: foto ?? this.foto,
      estado: estado ?? this.estado,
      telefono: telefono ?? this.telefono,
      juvenil: juvenil ?? this.juvenil,
      goles: goles ?? this.goles,
      asistencias: asistencias ?? this.asistencias,
      amarillas: amarillas ?? this.amarillas,
      rojas: rojas ?? this.rojas,
      jugados: jugados ?? this.jugados,
      ausentes: ausentes ?? this.ausentes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'numero': numero,
      'posicion_principal': posicionPrincipal,
      'posicion_secundaria': posicionSecundaria,
      'foto': foto,
      'estado': estado,
      'telefono': telefono,
      'juvenil': juvenil ? 1 : 0,
      'goles': goles,
      'asistencias': asistencias,
      'amarillas': amarillas,
      'rojas': rojas,
      'jugados': jugados,
      'ausentes': ausentes,
    };
  }

  factory Jugador.fromMap(Map<String, dynamic> map) {
    return Jugador(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      apellido: map['apellido'] ?? '',
      numero: map['numero'] ?? 0,
      posicionPrincipal: map['posicion_principal'] ?? '',
      posicionSecundaria: map['posicion_secundaria'] ?? '',
      foto: map['foto'] ?? '',
      estado: map['estado'] ?? 'Activo',
      telefono: map['telefono'] ?? '',
      juvenil: (map['juvenil'] is int ? (map['juvenil'] as int) == 1 : map['juvenil'] == true || map['juvenil'].toString().toLowerCase() == 'true'),
      goles: map['goles'] ?? 0,
      asistencias: map['asistencias'] ?? 0,
      amarillas: map['amarillas'] ?? 0,
      rojas: map['rojas'] ?? 0,
      jugados: map['jugados'] ?? 0,
      ausentes: map['ausentes'] ?? 0,
    );
  }
}
