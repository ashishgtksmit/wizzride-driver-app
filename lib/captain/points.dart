import 'package:flutter/material.dart';

import 'api.dart';
import 'i18n.dart';
import 'theme.dart';

/// Points, streak, badges, leaderboard and mileage (GET /points), shared by Home and the Achievements screen.
class PointsController extends ChangeNotifier {
  PointsController(this.api, this.onLoggedOut);
  final Api api;
  final VoidCallback onLoggedOut;

  Map<String, dynamic>? data;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> refresh() async {
    try {
      data = await api.points();
    } on ApiException catch (e) {
      if (e.loggedOut) return onLoggedOut();
      // keep what we had; Home just doesn't show these cards
    }
    if (!_disposed) notifyListeners();
  }

  int get streak => (data?['streak'] as num?)?.toInt() ?? 0;
  int get weekPoints => ((data?['week'] as Map?)?['points'] as num?)?.toInt() ?? 0;
  Map<String, dynamic>? get mileage => (data?['mileage'] as Map?)?.cast<String, dynamic>();
  Map<String, dynamic> get board => (data?['leaderboard'] as Map?)?.cast<String, dynamic>() ?? const {};
}

String _num(Object? v) {
  if (v == null) return '–';
  final d = (v as num).toDouble();
  return d == d.roundToDouble() ? d.toStringAsFixed(0) : d.toStringAsFixed(1);
}

/// The mileage card near the top of Home (decided 2026-12-04: prominent, every day).
class MileageCard extends StatelessWidget {
  const MileageCard({super.key, required this.points});
  final PointsController points;

  @override
  Widget build(BuildContext context) {
    final m = points.mileage;
    if (m == null) return const SizedBox.shrink();
    final tt = Theme.of(context).textTheme;
    final last = (m['last_fill'] as num?)?.toDouble();
    final avg = (m['model_avg'] as num?)?.toDouble();
    final good = last != null && avg != null && last >= avg;
    Widget cell(String key, String value, String unit, {Color? color}) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.t(key), style: tt.labelMedium?.copyWith(color: C.muted, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text.rich(TextSpan(children: [
              TextSpan(text: value, style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: color)),
              TextSpan(text: ' $unit', style: tt.bodyMedium?.copyWith(color: C.muted)),
            ])),
          ]),
        );
    return CardBox(
      key: const Key('mileage_card'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.local_gas_station_outlined, color: C.deepCyan),
          const SizedBox(width: 8),
          Expanded(child: Text(context.t('mileage_title'), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
          Text('${m['car']}', style: tt.bodySmall?.copyWith(color: C.muted)),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          cell('today_km', _num(m['today_km']), 'km'),
          cell('last_fill', _num(last), 'km/l', color: last == null || avg == null ? null : (good ? C.green : const Color(0xFF8A5300))),
          cell('this_month', _num(m['month']), 'km/l'),
        ]),
        const SizedBox(height: 10),
        Text(
          last == null
              ? context.t('no_fill_yet')
              : avg == null
                  ? context.t('model_avg_soon')
                  : context.t(good ? 'model_avg_good' : 'model_avg_low', {'type': '${m['car_type']}', 'v': _num(avg)}),
          style: tt.bodyMedium?.copyWith(color: C.muted),
        ),
      ]),
    );
  }
}

/// Streak chip for the Home header.
class StreakChip extends StatelessWidget {
  const StreakChip({super.key, required this.points});
  final PointsController points;

  @override
  Widget build(BuildContext context) => Container(
        key: const Key('streak_chip'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: C.amber.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.local_fire_department_rounded, color: C.amber, size: 18),
          const SizedBox(width: 4),
          Text(context.t('streak_days', {'n': '${points.streak}'}), style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );
}

Widget _row(BuildContext context, Map p) {
  final me = p['me'] == true;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(color: me ? C.cyan.withValues(alpha: 0.12) : null, borderRadius: BorderRadius.circular(12)),
    child: Row(children: [
      SizedBox(width: 32, child: Text('#${p['rank']}', style: const TextStyle(fontWeight: FontWeight.w800))),
      Expanded(child: Text('${p['name']}', style: TextStyle(fontWeight: me ? FontWeight.w800 : FontWeight.w500))),
      Text(context.t('points_n', {'n': '${p['points']}'}), style: const TextStyle(fontWeight: FontWeight.w700)),
    ]),
  );
}

/// Home: this week's points, top 3 and my rank; opens the Achievements screen.
class LeaderboardHomeCard extends StatelessWidget {
  const LeaderboardHomeCard({super.key, required this.points, required this.onOpen});
  final PointsController points;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    if (points.data == null) return const SizedBox.shrink();
    final tt = Theme.of(context).textTheme;
    final b = points.board;
    final top = (b['top'] as List? ?? []).cast<Map>();
    return InkWell(
      key: const Key('leaderboard_home'),
      borderRadius: BorderRadius.circular(20),
      onTap: onOpen,
      child: CardBox(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(context.t('leaderboard'), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
            Text(context.t('points_n', {'n': '${points.weekPoints}'}), style: tt.titleMedium?.copyWith(color: C.deepCyan, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 8),
          for (final p in top.take(3)) _row(context, p),
          if (b['my_rank'] != null) ...[
            const SizedBox(height: 6),
            Text(context.t('your_rank', {'n': '${b['my_rank']}', 'total': '${b['drivers']}'}), style: tt.bodyMedium?.copyWith(color: C.muted)),
          ],
        ]),
      ),
    );
  }
}

const _badgeIcons = {
  'first_week': Icons.flag_rounded,
  'on_a_roll': Icons.local_fire_department_rounded,
  'iron_streak': Icons.whatshot_rounded,
  'safe_hands': Icons.health_and_safety_rounded,
  'crowd_favourite': Icons.favorite_rounded,
  'fuel_keeper': Icons.local_gas_station_rounded,
  'road_guardian': Icons.campaign_rounded,
  'top3': Icons.emoji_events_rounded,
};

/// Menu → Achievements: this week's points line by line, badges, the full leaderboard.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key, required this.points});
  final PointsController points;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('achievements'))),
      body: ListenableBuilder(
        listenable: points,
        builder: (context, _) {
          final d = points.data;
          if (d == null) return Center(child: Text(context.t('could_not_load')));
          final parts = ((d['week'] as Map)['parts'] as Map).cast<String, dynamic>();
          final earned = {for (final b in (d['badges'] as List).cast<Map>()) '${b['badge']}'};
          return RefreshIndicator(
            onRefresh: points.refresh,
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 120), children: [
              CardBox(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(context.t('week_points'), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                    StreakChip(points: points),
                  ]),
                  const SizedBox(height: 4),
                  Text(context.t('points_n', {'n': '${points.weekPoints}'}),
                      key: const Key('week_total'), style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: C.deepCyan)),
                  const SizedBox(height: 8),
                  for (final e in parts.entries.where((e) => e.value != 0))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(children: [
                        Expanded(child: Text(context.t('part_${e.key}'))),
                        Text('${(e.value as num) > 0 ? '+' : ''}${e.value}',
                            style: TextStyle(fontWeight: FontWeight.w700, color: (e.value as num) > 0 ? C.green : C.red)),
                      ]),
                    ),
                ]),
              ),
              const SizedBox(height: 16),
              Text(context.t('badges'), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.25,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  for (final b in (d['all_badges'] as List).cast<String>())
                    Opacity(
                      key: Key('badge_$b'),
                      opacity: earned.contains(b) ? 1 : 0.35,
                      child: CardBox(
                        padding: const EdgeInsets.all(12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Icon(_badgeIcons[b] ?? Icons.star_rounded, color: earned.contains(b) ? C.amber : C.muted),
                          const SizedBox(height: 4),
                          Text(context.t('badge_$b'), style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text(context.t('bd_$b'), style: tt.bodySmall?.copyWith(color: C.muted)),
                        ]),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(context.t('leaderboard'), style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              for (final p in (points.board['top'] as List? ?? []).cast<Map>()) _row(context, p),
              if (points.board['my_rank'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(context.t('your_rank', {'n': '${points.board['my_rank']}', 'total': '${points.board['drivers']}'}),
                      style: tt.bodyMedium?.copyWith(color: C.muted)),
                ),
            ]),
          );
        },
      ),
    );
  }
}
