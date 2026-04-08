import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/diary_entry.dart';
import '../services/diary_service.dart';
import 'write_screen.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  final _diaryService = DiaryService();
  String? _weatherFilter;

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
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );

    if (result == true) {
      setState(() {});
    }
  }

  void _showFilterSheet() {
    final weatherTypes = _diaryService.getAllWeatherTypes();
    if (weatherTypes.isEmpty) return;

    final weatherLabels = {
      'Clear': '☀️ 맑음',
      'Clouds': '☁️ 흐림',
      'Rain': '🌧️ 비',
      'Drizzle': '🌧️ 이슬비',
      'Thunderstorm': '⛈️ 천둥',
      'Snow': '❄️ 눈',
      'Mist': '🌫️ 안개',
      'Fog': '🌫️ 안개',
      'Haze': '🌫️ 연무',
    };

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFF8F6F0),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (_) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '날씨로 모아보기',
                    style: GoogleFonts.notoSansKr(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D2D2D),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: Text(
                      '전체 보기',
                      style: GoogleFonts.notoSansKr(),
                    ),
                    leading: const Icon(Icons.all_inclusive),
                    selected: _weatherFilter == null,
                    onTap: () {
                      setState(() => _weatherFilter = null);
                      Navigator.pop(context);
                    },
                  ),
                  ...weatherTypes.map(
                    (type) => ListTile(
                      title: Text(
                        weatherLabels[type] ?? type,
                        style: GoogleFonts.notoSansKr(),
                      ),
                      selected: _weatherFilter == type,
                      onTap: () {
                        setState(() => _weatherFilter = type);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: Text(
          _weatherFilter != null ? '날씨 필터' : '한 줄 일기',
          style: GoogleFonts.notoSerifKr(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF2D2D2D),
          ),
        ),
        actions: [
          if (_diaryService.getAllWeatherTypes().isNotEmpty)
            IconButton(
              icon: Icon(
                _weatherFilter != null
                    ? Icons.filter_alt
                    : Icons.filter_alt_outlined,
                color: const Color(0xFF2D2D2D),
              ),
              onPressed: _showFilterSheet,
            ),
        ],
      ),
      body:
          entries.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '아직 기록이 없어요',
                      style: GoogleFonts.notoSansKr(
                        fontSize: 16,
                        color: const Color(0xFFAAAAAA),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '오늘 하루를 한 줄로 남겨보세요',
                      style: GoogleFonts.notoSansKr(
                        fontSize: 14,
                        color: const Color(0xFFCCCCCC),
                      ),
                    ),
                  ],
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return _EntryCard(
                    entry: entry,
                    onDismissed: () {
                      _diaryService.deleteEntry(entry);
                      setState(() {});
                    },
                  );
                },
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openWrite,
        backgroundColor: const Color(0xFF2D2D2D),
        child: const Icon(Icons.edit, color: Colors.white, size: 22),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final DiaryEntry entry;
  final VoidCallback onDismissed;

  const _EntryCard({required this.entry, required this.onDismissed});

  String _weatherEmoji(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return '☀️';
      case 'clouds':
        return '☁️';
      case 'rain':
      case 'drizzle':
        return '🌧️';
      case 'thunderstorm':
        return '⛈️';
      case 'snow':
        return '❄️';
      case 'mist':
      case 'fog':
      case 'haze':
        return '🌫️';
      default:
        return '🌤️';
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('M월 d일 EEEE', 'ko').format(entry.date);
    final emoji = _weatherEmoji(entry.weatherMain);

    return Dismissible(
      key: Key(entry.date.toIso8601String()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Color(0xFFE85D5D)),
      ),
      onDismissed: (_) => onDismissed(),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '$emoji ${entry.temperature.round()}°C',
                  style: GoogleFonts.notoSansKr(
                    fontSize: 12,
                    color: const Color(0xFF999999),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '·',
                  style: GoogleFonts.notoSansKr(
                    fontSize: 12,
                    color: const Color(0xFFCCCCCC),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  dateStr,
                  style: GoogleFonts.notoSansKr(
                    fontSize: 12,
                    color: const Color(0xFF999999),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              entry.text,
              style: GoogleFonts.notoSerifKr(
                fontSize: 18,
                height: 1.5,
                color: const Color(0xFF2D2D2D),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
