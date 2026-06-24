import '../../domain/entities/movie.dart';

class MovieModel extends Movie {
  const MovieModel({
    super.id,
    super.tmdbId,
    required super.titulo,
    required super.descripcion,
    super.posterPath,
    super.backdropPath,
    required super.genero,
    required super.fechaEstreno,
    super.duracion,
    required super.calificacionTmdb,
    required super.estado,
    super.fechaRegistro,
  });

  /// Desde respuesta de búsqueda TMDB (solo tiene genre_ids, no nombres)
  factory MovieModel.fromTmdbSearch(Map<String, dynamic> json) {
    return MovieModel(
      tmdbId: json['id'] as int?,
      titulo: (json['title'] as String?)?.trim() ?? '',
      descripcion: (json['overview'] as String?) ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      genero: '',  // se obtiene con el detalle
      fechaEstreno: json['release_date'] as String? ?? '',
      duracion: null,
      calificacionTmdb: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      estado: 'Activa',
    );
  }

  /// Desde endpoint de detalle TMDB (incluye genres con nombres)
  factory MovieModel.fromTmdbDetail(Map<String, dynamic> json) {
    final genres = (json['genres'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    final genreNames = genres.map((g) => g['name'] as String).join(', ');

    return MovieModel(
      tmdbId: json['id'] as int?,
      titulo: (json['title'] as String?)?.trim() ?? '',
      descripcion: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      genero: genreNames,
      fechaEstreno: json['release_date'] as String? ?? '',
      duracion: json['runtime'] as int?,
      calificacionTmdb: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      estado: 'Activa',
    );
  }

  /// Desde fila de SQLite
  factory MovieModel.fromDb(Map<String, dynamic> row) {
    return MovieModel(
      id: row['id'] as int?,
      tmdbId: row['tmdbId'] as int?,
      titulo: row['titulo'] as String? ?? '',
      descripcion: row['descripcion'] as String? ?? '',
      posterPath: row['posterPath'] as String?,
      backdropPath: row['backdropPath'] as String?,
      genero: row['genero'] as String? ?? '',
      fechaEstreno: row['fechaEstreno'] as String? ?? '',
      duracion: row['duracion'] as int?,
      calificacionTmdb: (row['calificacionTMDB'] as num?)?.toDouble() ?? 0.0,
      estado: row['estado'] as String? ?? 'Activa',
      fechaRegistro: row['fechaRegistro'] as String?,
    );
  }

  /// Hacia fila de SQLite
  Map<String, dynamic> toDb() => {
        if (id != null) 'id': id,
        'tmdbId': tmdbId,
        'titulo': titulo,
        'descripcion': descripcion,
        'posterPath': posterPath,
        'backdropPath': backdropPath,
        'genero': genero,
        'fechaEstreno': fechaEstreno,
        'duracion': duracion,
        'calificacionTMDB': calificacionTmdb,
        'estado': estado,
        'fechaRegistro': fechaRegistro ?? DateTime.now().toIso8601String(),
      };

  @override
  MovieModel copyWith({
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
      MovieModel(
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
