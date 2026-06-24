class Genre {
  final int?   id;
  final String nombre;
  final int    cantidadPeliculas;

  const Genre({
    this.id,
    required this.nombre,
    this.cantidadPeliculas = 0,
  });

  Genre copyWith({int? id, String? nombre, int? cantidadPeliculas}) => Genre(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        cantidadPeliculas: cantidadPeliculas ?? this.cantidadPeliculas,
      );
}
