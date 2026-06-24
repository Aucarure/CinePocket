class Movie {
  final int?   id;
  final int?   tmdbId;
  final String titulo;
  final String descripcion;
  final String? posterPath;
  final String? backdropPath;
  final String genero;
  final String fechaEstreno;
  final int?   duracion;
  final double calificacionTmdb;
  final String estado;
  final String? fechaRegistro;

  const Movie({
    this.id,
    this.tmdbId,
    required this.titulo,
    required this.descripcion,
    this.posterPath,
    this.backdropPath,
    required this.genero,
    required this.fechaEstreno,
    this.duracion,
    required this.calificacionTmdb,
    required this.estado,
    this.fechaRegistro,
  });

  bool get isActive => estado == 'Activa';

  String get posterUrl =>
      posterPath != null ? 'https://image.tmdb.org/t/p/w500$posterPath' : '';

  String get backdropUrl =>
      backdropPath != null ? 'https://image.tmdb.org/t/p/original$backdropPath' : '';

  int get year {
    if (fechaEstreno.length >= 4) return int.tryParse(fechaEstreno.substring(0, 4)) ?? 0;
    return 0;
  }

  Movie copyWith({
    int? id,
    int? tmdbId,
    String? titulo,
    String? descripcion,
    String? posterPath,
    String? backdropPath,
    String? genero,
    String? fechaEstreno,
    int? duracion,
    double? calificacionTmdb,
    String? estado,
    String? fechaRegistro,
  }) =>
      Movie(
        id: id ?? this.id,
        tmdbId: tmdbId ?? this.tmdbId,
        titulo: titulo ?? this.titulo,
        descripcion: descripcion ?? this.descripcion,
        posterPath: posterPath ?? this.posterPath,
        backdropPath: backdropPath ?? this.backdropPath,
        genero: genero ?? this.genero,
        fechaEstreno: fechaEstreno ?? this.fechaEstreno,
        duracion: duracion ?? this.duracion,
        calificacionTmdb: calificacionTmdb ?? this.calificacionTmdb,
        estado: estado ?? this.estado,
        fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      );
}
