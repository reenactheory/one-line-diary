import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/diary_entry.dart';
import '../services/diary_service.dart';
import '../services/theme_service.dart';
import '../widgets/weather_effects.dart';
import 'write_screen.dart';
import 'settings_screen.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  final _diaryService = DiaryService();
  final _themeService = ThemeService();
  String? _weatherFilter;

  AppTheme get _activeTheme {
    final entries = _diaryService.getAllEntries();
    final latestWeather = entries.isNotEmpty ? entries.first.weatherMain : null;
    return _themeService.getActiveTheme(weatherMain: latestWeather);
  }

  List<DiaryEntry> get _entries {
    if (_weatherFilter != null) {
      return _diaryService.getEntriesByWeather(_weatherFilter!);
    }
    return _diaryService.getAllEntries();
  }

  void _openWrite() async {
    final result = await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const WriteScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
    if (result == true) setState(() {});
  }

  void _showFilterSheet() {
    final weatherTypes = _diaryService.getAllWeatherTypes();
    if (weatherTypes.isEmpty) return;
    final labels = {
      'Clear': '☀️ 맑은 날',
      'Clouds': '☁️ 흐린 날',
      'Rain': '🌧️ 비 오던 날',
      'Drizzle': '🌦️ 이슬비',
      'Thunderstorm': '⛈️ 천둥',
      'Snow': '❄️ 눈 오던 날',
      'Mist': '🌫️ 안개',
      'Fog': '🌫️ 안개',
      'Haze': '🌫️ 뿌연 날',
    };
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36, height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('날씨로 모아보기', style: GoogleFonts.notoSansKr(
                      fontSize: 18, fontWeight: FontWeight.w700,
                      color: Colors.white, letterSpacing: -0.5,
                    )),
                    const SizedBox(height: 16),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      _chip('🌍 전체', _weatherFilter == null, () {
                        setState(() => _weatherFilter = null);
                        Navigator.pop(context);
                      }),
                      ...weatherTypes.map((t) => _chip(
                        labels[t] ?? t, _weatherFilter == t, () {
                          setState(() => _weatherFilter = t);
                          Navigator.pop(context);
                        },
                      )),
                    ]),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, bool sel, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: sel
              ? Colors.white.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: sel
                ? Colors.white.withValues(alpha: 0.4)
                : Colors.white.withValues(alpha: 0.12),
          ),
        ),
        child: Text(label, style: GoogleFonts.notoSansKr(
          fontSize: 13,
          fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
          color: Colors.white.withValues(alpha: sel ? 1 : 0.7),
        )),
      ),
    );
  }

  IconData _weatherIcon(String main) {
    switch (main.toLowerCase()) {
      case 'clear': return Icons.wb_sunny_rounded;
      case 'clouds': return Icons.cloud_rounded;
      case 'rain': case 'drizzle': return Icons.water_drop_rounded;
      case 'thunderstorm': return Icons.thunderstorm_rounded;
      case 'snow': return Icons.ac_unit_rounded;
      case 'mist': case 'fog': case 'haze': return Icons.foggy;
      default: return Icons.wb_cloudy_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    final now = DateTime.now();
    final theme = _activeTheme;

    return Scaffold(
      body: Stack(
        children: [
          // === Gradient background ===
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: theme.gradient,
              ),
            ),
          ),

          // === Decorative orbs ===
          Positioned(
            top: -60, right: -40,
            child: Container(
              width: 240, height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  theme.orbColors[0].withValues(alpha: 0.3),
                  theme.orbColors[0].withValues(alpha: 0),
                ]),
              ),
            ),
          ),
          Positioned(
            top: 260, left: -80,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  theme.orbColors[1].withValues(alpha: 0.2),
                  theme.orbColors[1].withValues(alpha: 0),
                ]),
              ),
            ),
          ),
          Positioned(
            bottom: 80, right: -60,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  theme.orbColors[2].withValues(alpha: 0.15),
                  theme.orbColors[2].withValues(alpha: 0),
                ]),
              ),
            ),
          ),

          // === Weather effects ===
          Positioned.fill(
            child: IgnorePointer(
              child: WeatherEffects(weatherId: theme.id),
            ),
          ),

          // === Content ===
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('M월 d일 EEEE', 'ko').format(now),
                              style: GoogleFonts.notoSansKr(
                                fontSize: 13, fontWeight: FontWeight.w400,
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    final result = await Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder: (_, __, ___) =>
                                            SettingsScreen(currentTheme: theme),
                                        transitionsBuilder: (_, anim, __, child) =>
                                            FadeTransition(opacity: anim, child: child),
                                        transitionDuration: const Duration(milliseconds: 250),
                                      ),
                                    );
                                    if (result == true) setState(() {});
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                      child: Container(
                                        padding: const EdgeInsets.all(9),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.15),
                                          ),
                                        ),
                                        child: Icon(Icons.palette_outlined,
                                            size: 18,
                                            color: Colors.white.withValues(alpha: 0.5)),
                                      ),
                                    ),
                                  ),
                                ),
                                if (_diaryService.getAllWeatherTypes().isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: _showFilterSheet,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                        child: Container(
                                          padding: const EdgeInsets.all(9),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Colors.white.withValues(alpha: 0.15),
                                            ),
                                          ),
                                          child: Icon(
                                            _weatherFilter != null
                                                ? Icons.filter_alt_rounded
                                                : Icons.tune_rounded,
                                            size: 18,
                                            color: Colors.white.withValues(
                                              alpha: _weatherFilter != null ? 0.9 : 0.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Text(
                          '한 줄 일기',
                          style: GoogleFonts.notoSansKr(
                            fontSize: 34, fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -1.5, height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '오늘 하루, 한 문장으로',
                          style: GoogleFonts.notoSansKr(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.45),
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ),
              ),

              if (entries.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                            child: Container(
                              width: 72, height: 72,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.15),
                                ),
                              ),
                              child: const Center(
                                child: Text('🌿', style: TextStyle(fontSize: 32)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text('첫 번째 한 줄을 남겨보세요',
                          style: GoogleFonts.notoSansKr(
                            fontSize: 15, color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final entry = entries[index];
                    final showMonth = index == 0 ||
                        entries[index - 1].date.month != entry.date.month;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showMonth)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(28, 4, 28, 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 6, height: 6,
                                  decoration: BoxDecoration(
                                    color: theme.orbColors[0].withValues(alpha: 0.6),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('yyyy. M').format(entry.date),
                                  style: GoogleFonts.notoSansKr(
                                    fontSize: 12, fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.4),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        _GlassCard(
                          entry: entry,
                          weatherIcon: _weatherIcon(entry.weatherMain),
                          onDismissed: () {
                            _diaryService.deleteEntry(entry);
                            setState(() {});
                          },
                        ),
                      ],
                    );
                  }, childCount: entries.length),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),

          // === FAB ===
          Positioned(
            bottom: 40, right: 24,
            child: GestureDetector(
              onTap: _openWrite,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    width: 60, height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      color: Colors.white.withValues(alpha: 0.9),
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final DiaryEntry entry;
  final IconData weatherIcon;
  final VoidCallback onDismissed;

  const _GlassCard({
    required this.entry,
    required this.weatherIcon,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final day = DateFormat('d').format(entry.date);
    final weekday = DateFormat('E', 'ko').format(entry.date);
    final time = DateFormat('HH:mm').format(entry.date);

    return Dismissible(
      key: Key(entry.date.toIso8601String()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 32),
        child: Icon(Icons.delete_outline_rounded,
            color: Colors.red.withValues(alpha: 0.5), size: 22),
      ),
      onDismissed: (_) => onDismissed(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.15),
                    Colors.white.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top: weather hero + meta
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Weather badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(weatherIcon, size: 18,
                                color: Colors.white.withValues(alpha: 0.9)),
                            const SizedBox(width: 6),
                            Text(
                              '${entry.temperature.round()}°',
                              style: GoogleFonts.notoSansKr(
                                fontSize: 15, fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          entry.location.isNotEmpty
                              ? '${entry.weatherDescription} · ${entry.location}'
                              : entry.weatherDescription,
                          style: GoogleFonts.notoSansKr(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$day일',
                            style: GoogleFonts.notoSansKr(
                              fontSize: 16, fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.8),
                              height: 1,
                            ),
                          ),
                          Text(
                            '$weekday $time',
                            style: GoogleFonts.notoSansKr(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Diary text
                  Text(
                    entry.text,
                    style: GoogleFonts.notoSerifKr(
                      fontSize: 16, height: 1.7,
                      color: Colors.white.withValues(alpha: 0.92),
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
