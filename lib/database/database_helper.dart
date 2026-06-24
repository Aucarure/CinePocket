import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../core/constants/app_constants.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // ── Migración de versiones ────────────────────────────────────────────────
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
          "ALTER TABLE usuarios ADD COLUMN contrasena TEXT DEFAULT ''");
    }
    if (oldVersion < 3) {
      await db.execute(
          "UPDATE usuarios SET contrasena = '123456' WHERE contrasena = '' OR contrasena IS NULL");
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS favoritos (
          id          INTEGER PRIMARY KEY AUTOINCREMENT,
          usuarioId   INTEGER NOT NULL,
          peliculaId  INTEGER NOT NULL,
          fecha       TEXT,
          FOREIGN KEY (usuarioId)  REFERENCES usuarios(id)  ON DELETE CASCADE,
          FOREIGN KEY (peliculaId) REFERENCES peliculas(id) ON DELETE CASCADE,
          UNIQUE(usuarioId, peliculaId)
        )
      ''');
    }
  }

  // ── Creación inicial (instalación nueva) ──────────────────────────────────
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE peliculas (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        tmdbId           INTEGER UNIQUE,
        titulo           TEXT    NOT NULL,
        descripcion      TEXT,
        posterPath       TEXT,
        backdropPath     TEXT,
        genero           TEXT,
        fechaEstreno     TEXT,
        duracion         INTEGER,
        calificacionTMDB REAL    DEFAULT 0.0,
        estado           TEXT    DEFAULT 'Activa',
        fechaRegistro    TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE usuarios (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre      TEXT NOT NULL,
        correo      TEXT UNIQUE NOT NULL,
        contrasena  TEXT DEFAULT '',
        rol         TEXT DEFAULT 'user',
        estado      TEXT DEFAULT 'Activo'
      )
    ''');

    await db.execute('''
      CREATE TABLE calificaciones (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        peliculaId  INTEGER NOT NULL,
        usuarioId   INTEGER NOT NULL,
        puntuacion  REAL    NOT NULL,
        fecha       TEXT,
        FOREIGN KEY (peliculaId) REFERENCES peliculas(id) ON DELETE CASCADE,
        FOREIGN KEY (usuarioId)  REFERENCES usuarios(id)  ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE generos (
        id      INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre  TEXT UNIQUE NOT NULL
      )
    ''');

    // tabla favoritos (solo en instalaciones nuevas)
    await db.execute('''
      CREATE TABLE favoritos (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        usuarioId   INTEGER NOT NULL,
        peliculaId  INTEGER NOT NULL,
        fecha       TEXT,
        FOREIGN KEY (usuarioId)  REFERENCES usuarios(id)  ON DELETE CASCADE,
        FOREIGN KEY (peliculaId) REFERENCES peliculas(id) ON DELETE CASCADE,
        UNIQUE(usuarioId, peliculaId)
      )
    ''');

    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    for (final u in _seedUsers) {
      await db.insert('usuarios', u,
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    for (final g in _seedGenres) {
      await db.insert('generos', {'nombre': g},
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  static const _seedUsers = [
    {'nombre': 'Juan Pérez',     'correo': 'juan@email.com',   'contrasena': '123456', 'rol': 'user',  'estado': 'Activo'},
    {'nombre': 'María González', 'correo': 'maria@email.com',  'contrasena': '123456', 'rol': 'user',  'estado': 'Activo'},
    {'nombre': 'Carlos Ramírez', 'correo': 'carlos@email.com', 'contrasena': '123456', 'rol': 'user',  'estado': 'Activo'},
    {'nombre': 'Ana Rodríguez',  'correo': 'ana@email.com',    'contrasena': '123456', 'rol': 'user',  'estado': 'Activo'},
    {'nombre': 'Admin',          'correo': 'admin@cinepocket.com', 'contrasena': '123456', 'rol': 'admin', 'estado': 'Activo'},
  ];

  static const _seedGenres = [
    'Acción', 'Aventura', 'Ciencia ficción', 'Comedia',
    'Crimen', 'Drama', 'Fantasía', 'Horror',
    'Misterio', 'Romance', 'Terror', 'Thriller',
  ];
}
