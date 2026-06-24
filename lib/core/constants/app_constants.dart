class AppConstants {
  AppConstants._();

  static const String appName   = 'CinePocket';
  static const String adminName = 'CineAdmin';

  // TMDB
  static const String tmdbApiKey        = '3749cb975619aa5e562daf70f003dbf2';
  static const String tmdbBearerToken   =
      'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIzNzQ5Y2I5NzU2MTlhYTVlNTYyZGFmNzBmMDAzZGJmMiIsIm5iZiI6MTc4MjMxMjE0OS45NDIwMDAyLCJzdWIiOiI2YTNiZWNkNTUzZTE1OTA5MzI3ZDIxYzIiLCJzY29wZXMiOlsiYXBpX3JlYWQiXSwidmVyc2lvbiI6MX0.ZFBoonUyynnlzClyoGgx9kjn0tOlSbzjYfyALdebSFE';
  static const String tmdbBaseUrl       = 'https://api.themoviedb.org/3';
  static const String tmdbImageW500     = 'https://image.tmdb.org/t/p/w500';
  static const String tmdbImageOriginal = 'https://image.tmdb.org/t/p/original';
  static const String tmdbImageW92      = 'https://image.tmdb.org/t/p/w92';

  // SQLite
  static const String dbName    = 'cinepocket.db';
  static const int    dbVersion = 4;

  // Roles
  static const String roleAdmin = 'admin';
  static const String roleUser  = 'user';

  // Movie states
  static const String estadoActiva   = 'Activa';
  static const String estadoInactiva = 'Inactiva';
}
