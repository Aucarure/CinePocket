class Rating {
  final int?   id;
  final int    peliculaId;
  final int    usuarioId;
  final double puntuacion;
  final String? fecha;
  final String? tituloPelicula;
  final String? nombreUsuario;
  final String? posterPath;
  final String? anio;

  const Rating({
    this.id,
    required this.peliculaId,
    required this.usuarioId,
    required this.puntuacion,
    this.fecha,
    this.tituloPelicula,
    this.nombreUsuario,
    this.posterPath,
    this.anio,
  });
}
