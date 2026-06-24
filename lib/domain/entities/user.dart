class AppUser {
  final int?   id;
  final String nombre;
  final String correo;
  final String rol;
  final String estado;
  final String? avatarUrl;
  final String? contrasena;

  const AppUser({
    this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.estado,
    this.avatarUrl,
    this.contrasena,
  });

  bool get isActive => estado == 'Activo';
  bool get isAdmin  => rol == 'admin';

  String get initials {
    final parts = nombre.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U';
  }

  AppUser copyWith({
    int? id, String? nombre, String? correo, String? rol,
    String? estado, String? avatarUrl, String? contrasena,
  }) =>
      AppUser(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        correo: correo ?? this.correo,
        rol: rol ?? this.rol,
        estado: estado ?? this.estado,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        contrasena: contrasena ?? this.contrasena,
      );
}
