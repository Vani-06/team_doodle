import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/garden_provider.dart';

class SeasonsBoardScreen extends ConsumerStatefulWidget {
  const SeasonsBoardScreen({super.key});

  @override
  ConsumerState<SeasonsBoardScreen> createState() => _SeasonsBoardScreenState();
}

class _SeasonsBoardScreenState extends ConsumerState<SeasonsBoardScreen> {
  bool _clinicalView = false;

  List<Map<String, dynamic>> _buildTimeline() {
    final hive = ref.read(hiveServiceProvider);
    final entries = hive.getAllJournalEntries();
    final days = <String, Map<String, dynamic>>{};

    for (int i = 13; i >= 0; i--) {
      final d = DateTime.now().subtract(Duration(days: i));
      final key = _dateKey(d);
      days[key] = {'date': d, 'weather': 'sunny', 'moodScore': 0.5, 'hasEntry': false};
    }
    for (final e in entries) {
      final key = _dateKey(e.timestamp);
      if (days.containsKey(key)) {
        days[key] = {'date': e.timestamp, 'weather': e.weather, 'moodScore': e.moodScore, 'hasEntry': true};
      }
    }
    return days.values.toList();
  }

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final timeline = _buildTimeline();
    final gardenStream = ref.watch(gardenStreamProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFAF7F4), Color(0xFFE8F5E8)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.sageGreenLight),
                        ),
                        child: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.textPrimary),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('🌅 Seasons Board',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                          Text('Your 14-day journey', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _clinicalView = !_clinicalView),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: _clinicalView ? AppColors.mutedBlue : Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _clinicalView ? AppColors.mutedBlue : AppColors.sageGreenLight),
                        ),
                        child: Text(
                          _clinicalView ? '🌿 Garden' : '🩺 Clinical',
                          style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'Nunito',
                            color: _clinicalView ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _clinicalView
                    ? _buildClinicalView(context, timeline)
                    : _buildGardenView(context, timeline),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGardenView(BuildContext context, List<Map<String, dynamic>> timeline) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weather 🌤️', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: timeline.length,
              itemBuilder: (ctx, i) {
                final d = timeline[i];
                final weather = d['weather'] as String;
                final has = d['hasEntry'] as bool;
                final date = d['date'] as DateTime;
                final isToday = i == timeline.length - 1;
                final emoji = switch (weather) { 'sunny' => '☀️', 'cloudy' => '⛅', _ => '🌧️' };
                final bg = !has ? const Color(0xFFF5F5F5) : switch (weather) {
                  'sunny' => const Color(0xFFFFF9C4),
                  'cloudy' => const Color(0xFFD4E8F0),
                  _ => const Color(0xFFCFD8DC),
                };
                return Container(
                  width: 64, margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: bg, borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isToday ? AppColors.sageGreen : Colors.transparent, width: 2),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(has ? emoji : '—', style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text('${date.day}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'Nunito', color: AppColors.textSecondary)),
                    Text(_shortMonth(date.month), style: const TextStyle(fontSize: 10, fontFamily: 'Nunito', color: AppColors.textHint)),
                  ]),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Text('Roots & Soil 🌱', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: timeline.length,
              itemBuilder: (ctx, i) {
                final date = timeline[i]['date'] as DateTime;
                final isToday = i == timeline.length - 1;
                return Container(
                  width: 64, margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E8), borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isToday ? AppColors.mutedBlue : Colors.transparent, width: 2),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('🌿', style: TextStyle(fontSize: 22)),
                    const SizedBox(height: 4),
                    Text('${date.day}', style: const TextStyle(fontSize: 11, fontFamily: 'Nunito', color: AppColors.textHint)),
                  ]),
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: [
              _legendPill('☀️', 'Blooming'), _legendPill('⛅', 'Growing'),
              _legendPill('🌧️', 'Resting'), _legendPill('—', 'No entry'),
            ],
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildClinicalView(BuildContext context, List<Map<String, dynamic>> timeline) {
    final withData = timeline.where((d) => d['hasEntry'] == true).toList();
    final avg = withData.isEmpty ? 0.0 : withData.map((d) => d['moodScore'] as double).reduce((a, b) => a + b) / withData.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.mutedBluePale, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.mutedBluLight)),
            child: Text('Private journal text is never included in this view.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedBlue)),
          ),
          const SizedBox(height: 20),
          Text('14-Day Summary', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _clinRow(context, 'Journal Entries', '${withData.length}/14 days'),
          _clinRow(context, 'Avg Mood Score', '${(avg * 10).toStringAsFixed(1)}/10'),
          _clinRow(context, 'Blooming Days', '${withData.where((d) => d['weather'] == 'sunny').length}'),
          _clinRow(context, 'Growing Days', '${withData.where((d) => d['weather'] == 'cloudy').length}'),
          _clinRow(context, 'Rest-Needed Days', '${withData.where((d) => d['weather'] == 'rainy').length}'),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PDF export coming soon 🗒️'), backgroundColor: AppColors.mutedBlue)),
            child: Container(
              width: double.infinity, height: 52,
              decoration: BoxDecoration(color: AppColors.mutedBluePale, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.mutedBlue, width: 1.5)),
              child: const Center(child: Text('🗒️  Export as PDF', style: TextStyle(fontFamily: 'Nunito', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.mutedBlue))),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _clinRow(BuildContext context, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.85), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.sageGreenLight)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'Nunito', fontSize: 13, color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontFamily: 'Nunito', fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _legendPill(String emoji, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.7), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.sageGreenLight)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 13)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, fontFamily: 'Nunito', fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      ]),
    );
  }

  String _shortMonth(int m) => ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m - 1];
}
