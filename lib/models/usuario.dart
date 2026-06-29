enum UserRole {
  administrador,
  entrenador,
  asistente,
}

class Usuario {
  final int? id;
  final String nombre;
  final String usuario;
  final String password;
  final UserRole rol;

  Usuario({
    this.id,
    required this.nombre,
    required this.usuario,
    required this.password,
    required this.rol,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'usuario': usuario,
      'password': password,
      'rol': rol.name,
    };
  }

  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'],
      nombre: map['nombre'],
      usuario: map['usuario'],
      password: map['password'],
      rol: UserRole.values.firstWhere(
        (e) => e.name == map['rol'],
        orElse: () => UserRole.asistente,
      ),
    );
  }
}
