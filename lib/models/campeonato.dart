class Campeonato {
  final int? id;
  final String nombre;
  final String fechaInicio;
  final String fechaFin;
  final String descripcion;

  Campeonato({
    this.id,
    required this.nombre,
    required this.fechaInicio,
    required this.fechaFin,
    this.descripcion = '',
  });

  Campeonato copyWith({
    int? id,
    String? nombre,
    String? fechaInicio,
    String? fechaFin,
    String? descripcion,
  }) {
    return Campeonato(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      fechaFin: fechaFin ?? this.fechaFin,
      descripcion: descripcion ?? this.descripcion,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'fecha_inicio': fechaInicio,
      'fecha_fin': fechaFin,
      'descripcion': descripcion,
    };
  }

  factory Campeonato.fromMap(Map<String, dynamic> map) {
    return Campeonato(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      fechaInicio: map['fecha_inicio'] ?? '',
      fechaFin: map['fecha_fin'] ?? '',
      descripcion: map['descripcion'] ?? '',
    );
  }
}
