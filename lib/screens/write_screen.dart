import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../widgets/weather_effects.dart';
import '../models/diary_entry.dart';
import '../services/diary_service.dart';
import '../services/weather_service.dart';

class WriteScreen extends StatefulWidget {
  const WriteScreen({super.key});

  @override
  State<WriteScreen> createState() => _WriteScreenState();
}

class _WriteScreenState extends State<WriteScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _diaryService = DiaryService();
  final _weatherService = WeatherService();
  WeatherData? _weather;
  bool _loading = true;
  bool _saving = false;
  late AnimationController _animController;

  static const int maxLength = 50;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    final weather = await _weatherService.getCurrentWeather();
    if (mounted) setState(() { _weather = weather; _loading = false; });
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _weather == null) return;
    setState(() => _saving = true);
    final entry = DiaryEntry(
      text: text, date: DateTime.now(),
      weatherIcon: _weather!.icon,
      weatherDescription: _weather!.description,
      temperature: _weather!.temperature,
      weatherMain: _weather!.main,
      location: _weather!.location,
    );
    await _diaryService.addEntry(entry);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _animController.dispose();
    super.dispose();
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

  List<Color> _bgColors(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return [const Color(0xFF1B3A4B), const Color(0xFF2D5F5D), const Color(0xFF4A8B7F)];
      case 'clouds':
        return [const Color(0xFF0D1B2A), const Color(0xFF1B3040), const Color(0xFF2A4858)];
      case 'rain': case 'drizzle':
        return [const Color(0xFF0A1628), const Color(0xFF152840), const Color(0xFF1E3A55)];
      case 'thunderstorm':
        return [const Color(0xFF0D1020), const Color(0xFF1A1835), const Color(0xFF2A254A)];
      case 'snow':
        return [const Color(0xFF1A2838), const Color(0xFF2A3E50), const Color(0xFF3A5568)];
      default:
        return [const Color(0xFF0D1B2A), const Color(0xFF1B3A4B), const Color(0xFF2D5F5D)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final remaining = maxLength - _controller.text.length;
    final progress = _controller.text.length / maxLength;
    final now = DateTime.now();
    final canSave = _controller.text.trim().isNotEmpty && !_saving;
    final weatherMain = _weather?.main ?? 'Clear';

    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _bgColors(weatherMain),
              ),
            ),
          ),

          // Orbs
          Positioned(
            top: -30, left: -60,
            child: Container(
              width: 220, height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  const Color(0xFF5EC4C0).withValues(alpha: 0.15),
                  const Color(0xFF5EC4C0).withValues(alpha: 0),
                ]),
              ),
            ),
          ),
          Positioned(
            bottom: 200, right: -40,
            child: Container(
              width: 180, height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  const Color(0xFF48A9A6).withValues(alpha: 0.12),
                  const Color(0xFF48A9A6).withValues(alpha: 0),
                ]),
              ),
            ),
          ),

          // Weather effects
          Positioned.fill(
            child: IgnorePointer(
              child: WeatherEffects(weatherId: weatherMain.toLowerCase()),
            ),
          ),

          // Content
          SafeArea(
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: _animController, curve: Curves.easeOut,
              ),
              child: Column(
                children: [
                  // Top bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(Icons.close_rounded, size: 24,
                              color: Colors.white.withValues(alpha: 0.5)),
                          onPressed: () => Navigator.pop(context),
                        ),
                        GestureDetector(
                          onTap: canSave ? _save : null,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22, vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: canSave
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: canSave
                                        ? Colors.white.withValues(alpha: 0.4)
                                        : Colors.white.withValues(alpha: 0.1),
                                  ),
                                ),
                                child: Text('기록하기',
                                  style: GoogleFonts.notoSansKr(
                                    fontSize: 14, fontWeight: FontWeight.w600,
                                    color: canSave
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 1),

                  // Weather display
                  if (!_loading && _weather != null)
                    Column(
                      children: [
                        Icon(_weatherIcon(weatherMain),
                            size: 64, color: Colors.white.withValues(alpha: 0.85)),
                        const SizedBox(height: 12),
                        Text(
                          '${_weather!.temperature.round()}°',
                          style: GoogleFonts.notoSansKr(
                            fontSize: 48, fontWeight: FontWeight.w200,
                            color: Colors.white, letterSpacing: -3, height: 1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${_weather!.description}  ·  ${DateFormat('M월 d일 EEEE', 'ko').format(now)}',
                          style: GoogleFonts.notoSansKr(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                      ],
                    )
                  else
                    SizedBox(
                      height: 120,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                    ),

                  const Spacer(flex: 2),

                  // Glass input
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withValues(alpha: 0.15),
                                Colors.white.withValues(alpha: 0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: _controller,
                                maxLength: maxLength,
                                maxLines: 1,
                                autofocus: true,
                                cursorColor: Colors.white.withValues(alpha: 0.7),
                                cursorWidth: 1.5,
                                style: GoogleFonts.notoSerifKr(
                                  fontSize: 18, height: 1.5,
                                  color: Colors.white.withValues(alpha: 0.95),
                                  letterSpacing: -0.3,
                                ),
                                decoration: InputDecoration(
                                  hintText: '오늘을 한 줄로',
                                  hintStyle: GoogleFonts.notoSerifKr(
                                    fontSize: 18, fontWeight: FontWeight.w300,
                                    color: Colors.white.withValues(alpha: 0.25),
                                  ),
                                  border: InputBorder.none,
                                  counterText: '',
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(2),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        backgroundColor:
                                            Colors.white.withValues(alpha: 0.08),
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          remaining <= 10
                                              ? const Color(0xFFE8A87C)
                                              : Colors.white.withValues(alpha: 0.3),
                                        ),
                                        minHeight: 2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    '$remaining',
                                    style: GoogleFonts.notoSansKr(
                                      fontSize: 12, fontWeight: FontWeight.w500,
                                      color: remaining <= 10
                                          ? const Color(0xFFE8A87C)
                                          : Colors.white.withValues(alpha: 0.3),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
