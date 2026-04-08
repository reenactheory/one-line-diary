import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/theme_service.dart';
import '../widgets/weather_effects.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  late PageController _pageController;
  int _currentIndex = 0;

  static final _allWeatherThemes = [
    AppThemes.sunny, AppThemes.partlyClear,
    AppThemes.mostlyCloudy, AppThemes.cloudy, AppThemes.veryCloudy,
    AppThemes.drizzle, AppThemes.rain, AppThemes.heavyRain, AppThemes.shower,
    AppThemes.snow, AppThemes.heavySnow, AppThemes.blizzard,
    AppThemes.wind, AppThemes.strongWind,
    AppThemes.fog, AppThemes.thunder, AppThemes.typhoon, AppThemes.yellowDust,
    AppThemes.hot, AppThemes.cold, AppThemes.cool,
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _allWeatherThemes[_currentIndex];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: current.gradient,
          ),
        ),
        child: Stack(
          children: [
            // Animated orbs
            AnimatedPositioned(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              top: -50, right: -40 + (_currentIndex % 3) * 20.0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 220, height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    current.orbColors[0].withValues(alpha: 0.35),
                    current.orbColors[0].withValues(alpha: 0),
                  ]),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              bottom: 100, left: -60 + (_currentIndex % 4) * 15.0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 180, height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    current.orbColors[1].withValues(alpha: 0.2),
                    current.orbColors[1].withValues(alpha: 0),
                  ]),
                ),
              ),
            ),

            // Weather effects
            Positioned.fill(
              child: IgnorePointer(
                child: WeatherEffects(
                  key: ValueKey(current.id),
                  weatherId: current.id,
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  // Top bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 8, 16, 0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back_ios_rounded,
                              size: 20, color: Colors.white.withValues(alpha: 0.6)),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Spacer(),
                        Text('날씨 테마 갤러리', style: GoogleFonts.notoSansKr(
                          fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white,
                        )),
                        const Spacer(),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),

                  const Spacer(flex: 2),

                  // Weather emoji large
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      current.emoji,
                      key: ValueKey(current.id),
                      style: const TextStyle(fontSize: 72),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      current.name,
                      key: ValueKey(current.id),
                      style: GoogleFonts.notoSansKr(
                        fontSize: 28, fontWeight: FontWeight.w700,
                        color: Colors.white, letterSpacing: -1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Counter
                  Text(
                    '${_currentIndex + 1} / ${_allWeatherThemes.length}',
                    style: GoogleFonts.notoSansKr(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),

                  const Spacer(flex: 1),

                  // Card carousel
                  SizedBox(
                    height: 200,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _allWeatherThemes.length,
                      onPageChanged: (i) => setState(() => _currentIndex = i),
                      itemBuilder: (context, index) {
                        final theme = _allWeatherThemes[index];
                        return _PreviewCard(
                          theme: theme,
                          isActive: index == _currentIndex,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Dot indicators (grouped)
                  _DotIndicator(
                    count: _allWeatherThemes.length,
                    current: _currentIndex,
                    orbColor: current.orbColors[0],
                  ),

                  const Spacer(flex: 1),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final AppTheme theme;
  final bool isActive;
  const _PreviewCard({required this.theme, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isActive ? 1.0 : 0.9,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: isActive ? 1.0 : 0.5,
        duration: const Duration(milliseconds: 300),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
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
                    // Fake weather badge
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(theme.icon, size: 14,
                                  color: Colors.white.withValues(alpha: 0.8)),
                              const SizedBox(width: 4),
                              Text('18°', style: GoogleFonts.notoSansKr(
                                fontSize: 12, fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.8),
                              )),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(theme.name, style: GoogleFonts.notoSansKr(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.4),
                        )),
                        const Spacer(),
                        Text('8일', style: GoogleFonts.notoSansKr(
                          fontSize: 14, fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.6),
                        )),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Fake diary text
                    Text(
                      '오늘 하루도 수고했어요',
                      style: GoogleFonts.notoSerifKr(
                        fontSize: 15, height: 1.6,
                        color: Colors.white.withValues(alpha: 0.85),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),
                    // Fake progress bar
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: 0.6,
                              backgroundColor: Colors.white.withValues(alpha: 0.06),
                              valueColor: AlwaysStoppedAnimation(
                                Colors.white.withValues(alpha: 0.2),
                              ),
                              minHeight: 2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('12', style: GoogleFonts.notoSansKr(
                          fontSize: 10,
                          color: Colors.white.withValues(alpha: 0.25),
                        )),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DotIndicator extends StatelessWidget {
  final int count;
  final int current;
  final Color orbColor;
  const _DotIndicator({
    required this.count,
    required this.current,
    required this.orbColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          width: isActive ? 16 : 5,
          height: 5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: isActive
                ? orbColor.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.15),
          ),
        );
      }),
    );
  }
}
