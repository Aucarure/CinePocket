import 'package:sqflite/sqflite.dart';
import '../../../database/database_helper.dart';
import '../../../domain/entities/genre.dart';
import '../../../domain/entities/rating.dart';
import '../../../domain/entities/user.dart';
import '../../models/movie_model.dart';

class SqliteLocalDatasource {
  final _db = DatabaseHelper.instance;

  // ── Películas ─────────────────────────────────────────────────────────────

  Future<List<MovieModel>> getMovies({String? estado}) async {
    final db = await _db.database;
    final rows = await db.query(
      'peliculas',
      where: estado != null && estado != 'Todas' ? 'estado = ?' : null,
      whereArgs: estado != null && estado != 'Todas' ? [estado] : null,
      orderBy: 'fechaRegistro DESC',
    );
    return rows.map(MovieModel.fromDb).toList();
  }

  Future<List<MovieModel>> searchMovies(String query) async {
    final db = await _db.database;
    final rows = await db.query(
      'peliculas',
      where: 'titulo LIKE ? OR genero LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'fechaRegistro DESC',
    );
    return rows.map(MovieModel.fromDb).toList();
  }

  Future<MovieModel?> getMovieById(int id) async {
    final db = await _db.database;
    final rows =
        await db.query('peliculas', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return MovieModel.fromDb(rows.first);
  }

  Future<int> insertMovie(MovieModel movie) async {
    final db = await _db.database;
    return db.insert('peliculas', movie.toDb(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateMovie(MovieModel movie) async {
    final db = await _db.database;
    return db.update('peliculas', movie.toDb(),
        where: 'id = ?', whereArgs: [movie.id]);
  }

  Future<int> deleteMovie(int id) async {
    final db = await _db.database;
    return db.delete('peliculas', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> toggleEstado(int id, String currentEstado) async {
    final newEstado = currentEstado == 'Activa' ? 'Inactiva' : 'Activa';
    final db = await _db.database;
    return db.update(
      'peliculas',
      {'estado': newEstado},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  Future<List<({String mes, int total})>> getMoviesByMonth() async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT strftime('%Y-%m', fechaRegistro) AS mes, COUNT(*) AS total
      FROM   peliculas
      WHERE  fechaRegistro IS NOT NULL
      GROUP  BY mes
      ORDER  BY mes ASC
    ''');
    return rows
        .map((r) => (mes: r['mes'] as String, total: r['total'] as int))
        .toList();
  }

  Future<int> countMovies({String? estado}) async {
    final db = await _db.database;
    final where = estado != null ? 'WHERE estado = ?' : '';
    final res = await db.rawQuery(
        'SELECT COUNT(*) as c FROM peliculas $where',
        estado != null ? [estado] : null);
    return (res.first['c'] as int?) ?? 0;
  }

  Future<int> countUsers() async {
    final db = await _db.database;
    final res = await db
        .rawQuery("SELECT COUNT(*) as c FROM usuarios WHERE rol != 'admin'");
    return (res.first['c'] as int?) ?? 0;
  }

  Future<int> countRatings() async {
    final db = await _db.database;
    final res =
        await db.rawQuery('SELECT COUNT(*) as c FROM calificaciones');
    return (res.first['c'] as int?) ?? 0;
  }

  Future<double> avgRating() async {
    final db = await _db.database;
    final res =
        await db.rawQuery('SELECT AVG(puntuacion) as a FROM calificaciones');
    return (res.first['a'] as num?)?.toDouble() ?? 0.0;
  }

  // ── Usuarios ──────────────────────────────────────────────────────────────

  Future<List<AppUser>> getUsers() async {
    final db = await _db.database;
    final rows = await db.query('usuarios', orderBy: 'nombre ASC');
    return rows
        .map((r) => AppUser(
              id:         r['id'] as int?,
              nombre:     r['nombre'] as String,
              correo:     r['correo'] as String,
              rol:        r['rol'] as String? ?? 'user',
              estado:     r['estado'] as String? ?? 'Activo',
              contrasena: r['contrasena'] as String?,
            ))
        .toList();
  }

  Future<int> insertUser(AppUser user) async {
    final db = await _db.database;
    return db.insert(
      'usuarios',
      {
        'nombre':     user.nombre,
        'correo':     user.correo,
        'contrasena': user.contrasena ?? '',
        'rol':        user.rol,
        'estado':     user.estado,
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateUser(AppUser user, {String? nuevaContrasena}) async {
    final db = await _db.database;
    final data = <String, dynamic>{
      'nombre': user.nombre,
      'correo': user.correo,
      'rol':    user.rol,
      'estado': user.estado,
    };
    // Solo actualiza la contraseña si se proporcionó una nueva
    if (nuevaContrasena != null && nuevaContrasena.isNotEmpty) {
      data['contrasena'] = nuevaContrasena;
    }
    return db.update('usuarios', data,
        where: 'id = ?', whereArgs: [user.id]);
  }

  Future<int> deleteUser(int id) async {
    final db = await _db.database;
    return db.delete('usuarios', where: 'id = ?', whereArgs: [id]);
  }

  /// Devuelve el usuario si las credenciales son válidas, null si no.
  Future<AppUser?> loginUser(String correo, String contrasena) async {
    final db = await _db.database;
    final rows = await db.query(
      'usuarios',
      where: 'correo = ? AND contrasena = ? AND estado = ?',
      whereArgs: [correo.trim(), contrasena, 'Activo'],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return AppUser(
      id:         r['id'] as int?,
      nombre:     r['nombre'] as String,
      correo:     r['correo'] as String,
      rol:        r['rol'] as String? ?? 'user',
      estado:     r['estado'] as String? ?? 'Activo',
      contrasena: r['contrasena'] as String?,
    );
  }

  Future<int> updateUserEstado(int id, String estado) async {
    final db = await _db.database;
    return db.update('usuarios', {'estado': estado},
        where: 'id = ?', whereArgs: [id]);
  }

  // ── Calificaciones ────────────────────────────────────────────────────────

  Future<List<Rating>> getRatings() async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT c.id, c.peliculaId, c.usuarioId, c.puntuacion, c.fecha,
             p.titulo  AS tituloPelicula,
             p.posterPath,
             u.nombre  AS nombreUsuario
      FROM   calificaciones c
      LEFT JOIN peliculas p ON c.peliculaId = p.id
      LEFT JOIN usuarios  u ON c.usuarioId  = u.id
      ORDER  BY c.fecha DESC
    ''');
    return rows
        .map((r) => Rating(
              id: r['id'] as int?,
              peliculaId: r['peliculaId'] as int,
              usuarioId: r['usuarioId'] as int,
              puntuacion: (r['puntuacion'] as num).toDouble(),
              fecha: r['fecha'] as String?,
              tituloPelicula: r['tituloPelicula'] as String?,
              nombreUsuario: r['nombreUsuario'] as String?,
              posterPath: r['posterPath'] as String?,
            ))
        .toList();
  }

  Future<int> deleteRating(int id) async {
    final db = await _db.database;
    return db.delete('calificaciones', where: 'id = ?', whereArgs: [id]);
  }

  // ── Películas activas (módulo usuario) ───────────────────────────────────

  Future<List<MovieModel>> getActiveMovies({String? query, String? genero}) async {
    final db = await _db.database;
    String where = "estado = 'Activa'";
    final args = <dynamic>[];
    if (query != null && query.isNotEmpty) {
      where += ' AND titulo LIKE ?';
      args.add('%$query%');
    }
    if (genero != null && genero.isNotEmpty) {
      where += ' AND genero LIKE ?';
      args.add('%$genero%');
    }
    final rows = await db.query('peliculas',
        where: where,
        whereArgs: args.isEmpty ? null : args,
        orderBy: 'calificacionTMDB DESC');
    return rows.map(MovieModel.fromDb).toList();
  }

  // ── Favoritos ────────────────────────────────────────────────────────────

  Future<List<MovieModel>> getFavorites(int userId) async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT p.* FROM peliculas p
      INNER JOIN favoritos f ON f.peliculaId = p.id
      WHERE f.usuarioId = ?
      ORDER BY f.fecha DESC
    ''', [userId]);
    return rows.map(MovieModel.fromDb).toList();
  }

  Future<bool> isFavorite(int userId, int peliculaId) async {
    final db = await _db.database;
    final rows = await db.query('favoritos',
        where: 'usuarioId = ? AND peliculaId = ?',
        whereArgs: [userId, peliculaId],
        limit: 1);
    return rows.isNotEmpty;
  }

  Future<void> addFavorite(int userId, int peliculaId) async {
    final db = await _db.database;
    await db.insert('favoritos', {
      'usuarioId':  userId,
      'peliculaId': peliculaId,
      'fecha':      DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> removeFavorite(int userId, int peliculaId) async {
    final db = await _db.database;
    await db.delete('favoritos',
        where: 'usuarioId = ? AND peliculaId = ?',
        whereArgs: [userId, peliculaId]);
  }

  Future<int> countFavorites(int userId) async {
    final db = await _db.database;
    final res = await db.rawQuery(
        'SELECT COUNT(*) as c FROM favoritos WHERE usuarioId = ?', [userId]);
    return (res.first['c'] as int?) ?? 0;
  }

  // ── Calificaciones de usuario ────────────────────────────────────────────

  Future<double?> getUserRating(int userId, int peliculaId) async {
    final db = await _db.database;
    final rows = await db.query('calificaciones',
        where: 'usuarioId = ? AND peliculaId = ?',
        whereArgs: [userId, peliculaId],
        limit: 1);
    if (rows.isEmpty) return null;
    return (rows.first['puntuacion'] as num).toDouble();
  }

  Future<void> rateMovie(int userId, int peliculaId, double score) async {
    final db = await _db.database;
    await db.delete('calificaciones',
        where: 'usuarioId = ? AND peliculaId = ?',
        whereArgs: [userId, peliculaId]);
    await db.insert('calificaciones', {
      'usuarioId':  userId,
      'peliculaId': peliculaId,
      'puntuacion': score,
      'fecha':      DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteUserRating(int userId, int peliculaId) async {
    final db = await _db.database;
    await db.delete('calificaciones',
        where: 'usuarioId = ? AND peliculaId = ?',
        whereArgs: [userId, peliculaId]);
  }

  Future<List<Rating>> getUserRatings(int userId) async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT c.id, c.peliculaId, c.usuarioId, c.puntuacion, c.fecha,
             p.titulo AS tituloPelicula, p.posterPath, p.fechaEstreno,
             u.nombre AS nombreUsuario
      FROM   calificaciones c
      JOIN   peliculas p ON c.peliculaId = p.id
      JOIN   usuarios  u ON c.usuarioId  = u.id
      WHERE  c.usuarioId = ?
      ORDER  BY c.fecha DESC
    ''', [userId]);
    return rows.map((r) {
      final fe = r['fechaEstreno'] as String? ?? '';
      return Rating(
        id:             r['id'] as int?,
        peliculaId:     r['peliculaId'] as int,
        usuarioId:      r['usuarioId'] as int,
        puntuacion:     (r['puntuacion'] as num).toDouble(),
        fecha:          r['fecha'] as String?,
        tituloPelicula: r['tituloPelicula'] as String?,
        nombreUsuario:  r['nombreUsuario'] as String?,
        posterPath:     r['posterPath'] as String?,
        anio:           fe.length >= 4 ? fe.substring(0, 4) : fe,
      );
    }).toList();
  }

  Future<({int ratedCount, double avgRating, int favCount})> getUserStats(
      int userId) async {
    final db = await _db.database;
    final ratingRes = await db.rawQuery('''
      SELECT COUNT(*) as c, AVG(puntuacion) as avg
      FROM calificaciones WHERE usuarioId = ?
    ''', [userId]);
    final favRes = await db.rawQuery(
        'SELECT COUNT(*) as c FROM favoritos WHERE usuarioId = ?', [userId]);
    return (
      ratedCount: (ratingRes.first['c'] as int?) ?? 0,
      avgRating:  (ratingRes.first['avg'] as num?)?.toDouble() ?? 0.0,
      favCount:   (favRes.first['c'] as int?) ?? 0,
    );
  }

  // ── Géneros ───────────────────────────────────────────────────────────────

  Future<List<Genre>> getGenres() async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT g.id, g.nombre,
             COUNT(p.id) AS cantidadPeliculas
      FROM   generos g
      LEFT JOIN peliculas p
             ON p.genero LIKE '%' || g.nombre || '%'
             AND p.estado = 'Activa'
      GROUP  BY g.id
      ORDER  BY g.nombre ASC
    ''');
    return rows
        .map((r) => Genre(
              id: r['id'] as int?,
              nombre: r['nombre'] as String,
              cantidadPeliculas: (r['cantidadPeliculas'] as int?) ?? 0,
            ))
        .toList();
  }

  Future<int> insertGenre(String nombre) async {
    final db = await _db.database;
    return db.insert('generos', {'nombre': nombre},
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<int> updateGenre(int id, String nombre) async {
    final db = await _db.database;
    return db.update('generos', {'nombre': nombre},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteGenre(int id) async {
    final db = await _db.database;
    return db.delete('generos', where: 'id = ?', whereArgs: [id]);
  }
}
