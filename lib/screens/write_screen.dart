import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/diary_entry.dart';
import '../services/diary_service.dart';
import '../services/weather_service.dart';

class WriteScreen extends StatefulWidget {
  const WriteScreen({super.key});

  @override
  State<WriteScreen> createState() => _WriteScreenState();
}

class _WriteScreenState extends State<WriteScreen> {
  final _controller = TextEditingController();
  final _diaryService = DiaryService();
  final _weatherService = WeatherService();
  WeatherData? _weather;
  bool _loading = true;
  bool _saving = false;

  static const int maxLength = 50;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    final weather = await _weatherService.getCurrentWeather();
    if (mounted) {
      setState(() {
        _weather = weather;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _weather == null) return;

    setState(() => _saving = true);

    final entry = DiaryEntry(
      text: text,
      date: DateTime.now(),
      weatherIcon: _weather!.icon,
      weatherDescription: _weather!.description,
      temperature: _weather!.temperature,
      weatherMain: _weather!.main,
    );

    await _diaryService.addEntry(entry);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = maxLength - _controller.text.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF2D2D2D)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed:
                _controller.text.trim().isNotEmpty && !_saving ? _save : null,
            child: Text(
              '기록',
              style: GoogleFonts.notoSansKr(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color:
                    _controller.text.trim().isNotEmpty && !_saving
                        ? const Color(0xFF4A90D9)
                        : Colors.grey,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text('날씨 불러오는 중...'),
                  ],
                ),
              )
            else if (_weather != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    _weather!.displayText,
                    style: GoogleFonts.notoSansKr(
                      fontSize: 14,
                      color: const Color(0xFF666666),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: TextField(
                controller: _controller,
                maxLength: maxLength,
                maxLines: 1,
                autofocus: true,
                style: GoogleFonts.notoSerifKr(
                  fontSize: 22,
                  height: 1.6,
                  color: const Color(0xFF2D2D2D),
                ),
                decoration: InputDecoration(
                  hintText: '오늘 하루를 한 줄로.',
                  hintStyle: GoogleFonts.notoSerifKr(
                    fontSize: 22,
                    color: const Color(0xFFBBBBBB),
                  ),
                  border: InputBorder.none,
                  counterText: '',
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '$remaining',
                    style: GoogleFonts.notoSansKr(
                      fontSize: 14,
                      color:
                          remaining <= 10
                              ? const Color(0xFFE85D5D)
                              : const Color(0xFFAAAAAA),
                      fontWeight:
                          remaining <= 10
                              ? FontWeight.w600
                              : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
