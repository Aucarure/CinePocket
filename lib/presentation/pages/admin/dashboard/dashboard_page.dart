import 'package:cached_network_image/cached_network_image.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/movie_model.dart';
import '../../../providers/movie_provider.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync  = ref.watch(dashboardStatsProvider);
    final moviesAsync = ref.watch(recentMoviesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dashboard',
                    style: Theme.of(context).textTheme.headlineMedium),
                Text('Estadísticas generales',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: () {
                  ref.invalidate(dashboardStatsProvider);
                  ref.invalidate(moviesByMonthProvider);
                  ref.invalidate(genresProvider);
                  ref.invalidate(recentMoviesProvider);
                },
                icon: const Icon(Icons.refresh,
                    size: 14, color: AppColors.textSecondary),
                label: const Text('Actualizar',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.primary20,
                  child: const Icon(Icons.person_rounded,
                      size: 20, color: AppColors.primary),
                ),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Stat cards
                statsAsync.when(
                  data: (stats) => _StatsGrid(
                    totalMovies:  stats.totalMovies,
                    activeMovies: stats.activeMovies,
                    totalUsers:   stats.totalUsers,
                    totalRatings: stats.totalRatings,
                    avgRating:    stats.avgRating,
                  ),
                  loading: () => _StatsGrid(
                      totalMovies: 0, activeMovies: 0,
                      totalUsers: 0, totalRatings: 0, avgRating: 0),
                  error: (e, _) => Text('Error: $e',
                      style: const TextStyle(color: AppColors.primary)),
                ),
                const SizedBox(height: 20),

                // Gráfica de línea — películas por mes (datos reales)
                const _MoviesPerMonthChart(),
                const SizedBox(height: 20),

                // PieChart de géneros (datos reales)
                const _GenreSection(),
                const SizedBox(height: 20),

                // Películas recientes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Películas recientes',
                        style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 8),
                moviesAsync.when(
                  data: (movies) => movies.isEmpty
                      ? const _EmptyMovies()
                      : _RecentMoviesList(movies: movies),
                  loading: () => const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary)),
                  error: (e, _) => Text('Error: $e',
                      style: const TextStyle(color: AppColors.primary)),
                ),
                const SizedBox(height: 16),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats grid ────────────────────────────────────────────────────────────────

class _StatsGrid extends StatelessWidget {
  final int totalMovies, activeMovies, totalUsers, totalRatings;
  final double avgRating;

  const _StatsGrid({
    required this.totalMovies,
    required this.activeMovies,
    required this.totalUsers,
    required this.totalRatings,
    required this.avgRating,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _StatItem('$totalMovies',  'Total Películas',  Icons.movie_outlined,     AppColors.primary,         AppColors.primary20),
      _StatItem('$totalRatings', 'Calificaciones',   Icons.star_outline,       AppColors.gold,            AppColors.gold15),
      _StatItem(avgRating > 0 ? avgRating.toStringAsFixed(1) : '—',
                                 'Promedio general', Icons.trending_up_rounded, AppColors.success,         AppColors.success15),
      _StatItem('$totalUsers',   'Usuarios activos', Icons.people_outline,     AppColors.info,            AppColors.info15),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.7,
      children: items.map((item) => _StatCard(item: item)).toList(),
    );
  }
}

class _StatItem {
  final String value, label;
  final IconData icon;
  final Color color, bgColor;
  const _StatItem(this.value, this.label, this.icon, this.color, this.bgColor);
}

class _StatCard extends StatelessWidget {
  final _StatItem item;
  const _StatCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: item.bgColor, borderRadius: BorderRadius.circular(8)),
            child: Icon(item.icon, color: item.color, size: 16),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.value,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 1),
            Text(item.label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 10)),
          ]),
        ],
      ),
    );
  }
}

// ── Gráfica de línea — películas agregadas por mes ────────────────────────────

class _MoviesPerMonthChart extends ConsumerWidget {
  const _MoviesPerMonthChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(moviesByMonthProvider);

    return Container(
      decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 16),
            child: Text('Películas agregadas por mes',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
          ),
          async.when(
            data: (months) {
              final maxY = months
                      .map((m) => m.count)
                      .fold(0, (a, b) => a > b ? a : b)
                      .toDouble();
              final topY = maxY < 4 ? 5.0 : (maxY * 1.3).ceilToDouble();

              final spots = List.generate(months.length,
                  (i) => FlSpot(i.toDouble(), months[i].count.toDouble()));

              return SizedBox(
                height: 160,
                child: LineChart(LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: (topY / 4).clamp(1, 9999),
                    getDrawingHorizontalLine: (_) => const FlLine(
                        color: AppColors.divider, strokeWidth: 1),
                  ),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (v, _) {
                          final idx = v.toInt();
                          if (idx < 0 || idx >= months.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(months[idx].label,
                                style: const TextStyle(
                                    color: AppColors.textTertiary,
                                    fontSize: 9)),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: (topY / 4).clamp(1, 9999),
                        getTitlesWidget: (v, _) => Text(
                            v.toInt().toString(),
                            style: const TextStyle(
                                color: AppColors.textTertiary, fontSize: 9)),
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (months.length - 1).toDouble(),
                  minY: 0,
                  maxY: topY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 2.5,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, _, __, ___) =>
                            FlDotCirclePainter(
                              radius: 3,
                              color: AppColors.primary,
                              strokeWidth: 0,
                            ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppColors.primary30, Colors.transparent],
                        ),
                      ),
                    ),
                  ],
                )),
              );
            },
            loading: () => const SizedBox(
              height: 160,
              child: Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary, strokeWidth: 2)),
            ),
            error: (e, _) => SizedBox(
              height: 60,
              child: Center(
                  child: Text('Error al cargar datos',
                      style: const TextStyle(color: AppColors.textTertiary))),
            ),
          ),
        ],
      ),
    );
  }
}

// ── PieChart — distribución real por género ───────────────────────────────────

class _GenreSection extends ConsumerWidget {
  const _GenreSection();

  static const _colors = [
    AppColors.primary,
    Color(0xFF2196F3),
    Color(0xFF4CAF50),
    Color(0xFFFF9800),
    Color(0xFF9C27B0),
    Color(0xFF00BCD4),
    Color(0xFFFF5722),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genresAsync = ref.watch(genresProvider);

    return Container(
      decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Distribución por género',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14)),
          const SizedBox(height: 12),
          genresAsync.when(
            data: (genres) {
              // Solo géneros con películas, ordenados desc, top 5 + Otros
              final withMovies = genres
                  .where((g) => g.cantidadPeliculas > 0)
                  .toList()
                ..sort((a, b) =>
                    b.cantidadPeliculas.compareTo(a.cantidadPeliculas));

              if (withMovies.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text('Sin datos de películas aún.',
                        style: TextStyle(color: AppColors.textTertiary)),
                  ),
                );
              }

              final top  = withMovies.take(5).toList();
              final rest = withMovies.skip(5).toList();
              final otrosCount =
                  rest.fold(0, (s, g) => s + g.cantidadPeliculas);
              final total =
                  withMovies.fold(0, (s, g) => s + g.cantidadPeliculas);

              final sections = <(String, int, Color)>[
                for (int i = 0; i < top.length; i++)
                  (top[i].nombre, top[i].cantidadPeliculas, _colors[i]),
                if (otrosCount > 0)
                  ('Otros', otrosCount, _colors[top.length % _colors.length]),
              ];

              return Row(
                children: [
                  SizedBox(
                    height: 130,
                    width: 130,
                    child: PieChart(PieChartData(
                      sections: sections
                          .map((s) => PieChartSectionData(
                                value: s.$2.toDouble(),
                                color: s.$3,
                                title: total > 0
                                    ? '${(s.$2 * 100 / total).round()}%'
                                    : '',
                                radius: 44,
                                titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold),
                              ))
                          .toList(),
                      centerSpaceRadius: 26,
                      sectionsSpace: 2,
                    )),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: sections
                          .map((s) => Padding(
                                padding: const EdgeInsets.only(bottom: 7),
                                child: Row(children: [
                                  Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                          color: s.$3,
                                          shape: BoxShape.circle)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(s.$1,
                                        style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 11),
                                        overflow: TextOverflow.ellipsis),
                                  ),
                                  Text('${s.$2}',
                                      style: const TextStyle(
                                          color: AppColors.textTertiary,
                                          fontSize: 11)),
                                ]),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              );
            },
            loading: () => const SizedBox(
              height: 80,
              child: Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary, strokeWidth: 2)),
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ── Películas recientes ───────────────────────────────────────────────────────

class _RecentMoviesList extends StatelessWidget {
  final List<MovieModel> movies;
  const _RecentMoviesList({required this.movies});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: movies.asMap().entries.map((e) {
          final isLast = e.key == movies.length - 1;
          return Column(children: [
            _MovieTile(movie: e.value),
            if (!isLast) const Divider(height: 1, indent: 72),
          ]);
        }).toList(),
      ),
    );
  }
}

class _MovieTile extends StatelessWidget {
  final MovieModel movie;
  const _MovieTile({required this.movie});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: movie.posterPath != null
            ? CachedNetworkImage(
                imageUrl: '${AppConstants.tmdbImageW92}${movie.posterPath}',
                width: 44,
                height: 60,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                    width: 44, height: 60, color: AppColors.surfaceVariant),
                errorWidget: (_, __, ___) => _posterPlaceholder,
              )
            : _posterPlaceholder,
      ),
      title: Text(movie.titulo,
          style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text('${movie.year} · ${movie.genero}',
          style: Theme.of(context).textTheme.bodySmall),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: movie.isActive
                  ? AppColors.success15
                  : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              movie.isActive ? 'Activa' : 'Inactiva',
              style: TextStyle(
                  color: movie.isActive
                      ? AppColors.success
                      : AppColors.textTertiary,
                  fontSize: 10,
                  fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 4),
          if (movie.calificacionTmdb > 0)
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.star_rounded,
                  color: AppColors.gold, size: 13),
              const SizedBox(width: 2),
              Text(movie.calificacionTmdb.toStringAsFixed(1),
                  style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ]),
        ],
      ),
    );
  }

  Widget get _posterPlaceholder => Container(
      width: 44,
      height: 60,
      color: AppColors.surfaceVariant,
      child: const Icon(Icons.movie,
          color: AppColors.textTertiary, size: 20));
}

class _EmptyMovies extends StatelessWidget {
  const _EmptyMovies();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12)),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.movie_outlined,
                color: AppColors.textTertiary, size: 48),
            SizedBox(height: 12),
            Text('No hay películas aún.',
                style: TextStyle(color: AppColors.textSecondary)),
            Text('Agrega películas desde el menú "Películas".',
                style: TextStyle(
                    color: AppColors.textTertiary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
