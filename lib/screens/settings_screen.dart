import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/theme_service.dart';
import 'gallery_screen.dart';

class SettingsScreen extends StatefulWidget {
  final AppTheme currentTheme;
  const SettingsScreen({super.key, required this.currentTheme});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _themeService = ThemeService();
  late String _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = _themeService.selectedThemeId;
  }

  AppTheme get _previewTheme {
    if (_selectedId == AppThemes.auto) return widget.currentTheme;
    return AppThemes.selectable.firstWhere(
      (t) => t.id == _selectedId,
      orElse: () => widget.currentTheme,
    );
  }

  Future<void> _select(String id) async {
    setState(() => _selectedId = id);
    await _themeService.setTheme(id);
  }

  @override
  Widget build(BuildContext context) {
    final preview = _previewTheme;

    return Scaffold(
      body: Stack(
        children: [
          // Animated background preview
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: preview.gradient,
              ),
            ),
          ),
          // Orb
          Positioned(
            top: -40, right: -30,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              width: 200, height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  preview.orbColors[0].withValues(alpha: 0.3),
                  preview.orbColors[0].withValues(alpha: 0),
                ]),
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
                        onPressed: () => Navigator.pop(context, true),
                      ),
                      const Spacer(),
                      Text('테마', style: GoogleFonts.notoSansKr(
                        fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white,
                      )),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      // Auto mode
                      _AutoCard(
                        selected: _selectedId == AppThemes.auto,
                        onTap: () => _select(AppThemes.auto),
                        onGalleryTap: () {
                          Navigator.push(context, MaterialPageRoute(
                            builder: (_) => const GalleryScreen(),
                          ));
                        },
                      ),
                      const SizedBox(height: 24),

                      // Section header
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 12),
                        child: Text('테마 선택', style: GoogleFonts.notoSansKr(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.35),
                          letterSpacing: 0.5,
                        )),
                      ),

                      // Theme grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.4,
                        ),
                        itemCount: AppThemes.selectable.length,
                        itemBuilder: (context, index) {
                          final theme = AppThemes.selectable[index];
                          return _ThemeCard(
                            theme: theme,
                            selected: _selectedId == theme.id,
                            onTap: () => _select(theme.id),
                          );
                        },
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoCard extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onGalleryTap;
  const _AutoCard({required this.selected, required this.onTap, required this.onGalleryTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Colors.white.withValues(alpha: selected ? 0.18 : 0.08),
                Colors.white.withValues(alpha: selected ? 0.08 : 0.03),
              ]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: selected ? 0.4 : 0.1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(colors: [
                          Color(0xFF1B3A4B), Color(0xFF2D5F5D), Color(0xFF4A9A88),
                        ]),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('날씨 자동', style: GoogleFonts.notoSansKr(
                            fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white,
                          )),
                          const SizedBox(height: 2),
                          Text('날씨에 따라 21가지 테마가 자동 적용돼요',
                            style: GoogleFonts.notoSansKr(
                              fontSize: 11, color: Colors.white.withValues(alpha: 0.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check_circle_rounded,
                          color: Colors.white.withValues(alpha: 0.8), size: 20),
                  ],
                ),
                if (selected) ...[
              const SizedBox(height: 12),
              GestureDetector(
                onTap: onGalleryTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.palette_rounded, size: 14,
                          color: Colors.white.withValues(alpha: 0.5)),
                      const SizedBox(width: 6),
                      Text('21가지 날씨 테마 미리보기', style: GoogleFonts.notoSansKr(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.5),
                      )),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios_rounded, size: 10,
                          color: Colors.white.withValues(alpha: 0.3)),
                    ],
                  ),
                ),
              ),
            ],
          ]),
          ),
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  final AppTheme theme;
  final bool selected;
  final VoidCallback onTap;
  const _ThemeCard({required this.theme, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.gradient,
          ),
          border: Border.all(
            color: selected
                ? Colors.white.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.08),
            width: selected ? 2 : 1,
          ),
          boxShadow: selected ? [
            BoxShadow(
              color: theme.orbColors[0].withValues(alpha: 0.3),
              blurRadius: 16, offset: const Offset(0, 6),
            ),
          ] : [],
        ),
        child: Stack(
          children: [
            // Orb decoration
            Positioned(
              top: -10, right: -10,
              child: Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    theme.orbColors[0].withValues(alpha: 0.4),
                    theme.orbColors[0].withValues(alpha: 0),
                  ]),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(theme.emoji, style: const TextStyle(fontSize: 22)),
                      if (selected)
                        Icon(Icons.check_circle_rounded, size: 18,
                            color: Colors.white.withValues(alpha: 0.8)),
                    ],
                  ),
                  Text(theme.name, style: GoogleFonts.notoSansKr(
                    fontSize: 14, fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.9),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
