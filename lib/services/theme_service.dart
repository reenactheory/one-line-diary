import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppTheme {
  final String id;
  final String name;
  final String emoji;
  final List<Color> gradient;
  final List<Color> orbColors;
  final IconData icon;

  const AppTheme({
    required this.id,
    required this.name,
    required this.emoji,
    required this.gradient,
    required this.orbColors,
    required this.icon,
  });
}

class AppThemes {
  static const auto = 'auto';

  // ── 맑음 계열 ──
  static const sunny = AppTheme(
    id: 'sunny', name: '맑음', emoji: '☀️',
    icon: Icons.wb_sunny_rounded,
    gradient: [Color(0xFF1B3040), Color(0xFF2A5050), Color(0xFF3A7868), Color(0xFF58A882)],
    orbColors: [Color(0xFFFFD993), Color(0xFFFFC56E), Color(0xFFFFE4B0)],
  );

  static const partlyClear = AppTheme(
    id: 'partly_clear', name: '약간 맑음', emoji: '🌤️',
    icon: Icons.wb_cloudy_rounded,
    gradient: [Color(0xFF1E3448), Color(0xFF2D4E5A), Color(0xFF3E6A6E), Color(0xFF4E8880)],
    orbColors: [Color(0xFFFFE0A0), Color(0xFFB8D8D0), Color(0xFFE8D4A0)],
  );

  // ── 구름 계열 ──
  static const mostlyCloudy = AppTheme(
    id: 'mostly_cloudy', name: '구름 많음', emoji: '⛅',
    icon: Icons.cloud_rounded,
    gradient: [Color(0xFF1A2838), Color(0xFF2A3C4E), Color(0xFF3A5268), Color(0xFF4A6880)],
    orbColors: [Color(0xFF90A4AE), Color(0xFFB0BEC5), Color(0xFF80ACC0)],
  );

  static const cloudy = AppTheme(
    id: 'cloudy', name: '흐림', emoji: '☁️',
    icon: Icons.cloud_queue_rounded,
    gradient: [Color(0xFF1A2030), Color(0xFF2A3245), Color(0xFF3A4658), Color(0xFF4A5A6C)],
    orbColors: [Color(0xFF78909C), Color(0xFF90A4AE), Color(0xFF6E8898)],
  );

  static const veryCloudy = AppTheme(
    id: 'very_cloudy', name: '매우 흐림', emoji: '🌥️',
    icon: Icons.cloud_rounded,
    gradient: [Color(0xFF151A22), Color(0xFF222C38), Color(0xFF303E4E), Color(0xFF3E5060)],
    orbColors: [Color(0xFF607D8B), Color(0xFF78909C), Color(0xFF546E7A)],
  );

  // ── 비 계열 ──
  static const drizzle = AppTheme(
    id: 'drizzle', name: '이슬비', emoji: '🌦️',
    icon: Icons.grain_rounded,
    gradient: [Color(0xFF152535), Color(0xFF1E3848), Color(0xFF2A4E60), Color(0xFF386578)],
    orbColors: [Color(0xFF80DEEA), Color(0xFF4FC3F7), Color(0xFFA0D8E8)],
  );

  static const rain = AppTheme(
    id: 'rain', name: '비', emoji: '🌧️',
    icon: Icons.water_drop_rounded,
    gradient: [Color(0xFF0A1628), Color(0xFF152840), Color(0xFF1E3A58), Color(0xFF284C6E)],
    orbColors: [Color(0xFF64B5F6), Color(0xFF42A5F5), Color(0xFF5C9CE6)],
  );

  static const heavyRain = AppTheme(
    id: 'heavy_rain', name: '폭우', emoji: '🌧️💦',
    icon: Icons.water_rounded,
    gradient: [Color(0xFF08101E), Color(0xFF101E32), Color(0xFF182E48), Color(0xFF203E5C)],
    orbColors: [Color(0xFF3D8BF2), Color(0xFF2979FF), Color(0xFF5090E0)],
  );

  static const shower = AppTheme(
    id: 'shower', name: '소나기', emoji: '🌦️',
    icon: Icons.shower_rounded,
    gradient: [Color(0xFF121E30), Color(0xFF1C3244), Color(0xFF264858), Color(0xFF326070)],
    orbColors: [Color(0xFF4DD0E1), Color(0xFF26C6DA), Color(0xFF80DEEA)],
  );

  // ── 눈 계열 ──
  static const snow = AppTheme(
    id: 'snow', name: '눈', emoji: '❄️',
    icon: Icons.ac_unit_rounded,
    gradient: [Color(0xFF1A2838), Color(0xFF2A3E55), Color(0xFF3A5570), Color(0xFF4A6C88)],
    orbColors: [Color(0xFFE0E8F0), Color(0xFFBBDEFB), Color(0xFFCCD8E8)],
  );

  static const heavySnow = AppTheme(
    id: 'heavy_snow', name: '함박눈', emoji: '🌨️',
    icon: Icons.cloudy_snowing,
    gradient: [Color(0xFF1E2A3A), Color(0xFF2E3E52), Color(0xFF3E5268), Color(0xFF50687E)],
    orbColors: [Color(0xFFE8EEF5), Color(0xFFD0D8E8), Color(0xFFF0F4FA)],
  );

  static const blizzard = AppTheme(
    id: 'blizzard', name: '폭설', emoji: '❄️💨',
    icon: Icons.severe_cold_rounded,
    gradient: [Color(0xFF18202E), Color(0xFF283448), Color(0xFF384860), Color(0xFF485E78)],
    orbColors: [Color(0xFFF0F0F8), Color(0xFFD8DCE8), Color(0xFFE0E4F0)],
  );

  // ── 바람 계열 ──
  static const wind = AppTheme(
    id: 'wind', name: '바람', emoji: '🌬️',
    icon: Icons.air_rounded,
    gradient: [Color(0xFF152530), Color(0xFF1E3A42), Color(0xFF2D5058), Color(0xFF3C6870)],
    orbColors: [Color(0xFF80CBC4), Color(0xFF4DB6AC), Color(0xFFA0D8D0)],
  );

  static const strongWind = AppTheme(
    id: 'strong_wind', name: '강풍', emoji: '💨',
    icon: Icons.storm_rounded,
    gradient: [Color(0xFF101C28), Color(0xFF1A3038), Color(0xFF264248), Color(0xFF325660)],
    orbColors: [Color(0xFF4DB6AC), Color(0xFF26A69A), Color(0xFF70C8BE)],
  );

  // ── 특수 날씨 ──
  static const fog = AppTheme(
    id: 'fog', name: '안개', emoji: '🌫️',
    icon: Icons.foggy,
    gradient: [Color(0xFF1C2228), Color(0xFF2C343C), Color(0xFF3C4850), Color(0xFF4C5C64)],
    orbColors: [Color(0xFFB0B8C0), Color(0xFF90989E), Color(0xFFC8CCD0)],
  );

  static const thunder = AppTheme(
    id: 'thunder', name: '천둥/번개', emoji: '⛈️',
    icon: Icons.thunderstorm_rounded,
    gradient: [Color(0xFF0D1020), Color(0xFF1A1838), Color(0xFF2A254A), Color(0xFF3A3260)],
    orbColors: [Color(0xFFCE93D8), Color(0xFFFFD54F), Color(0xFFAB47BC)],
  );

  static const typhoon = AppTheme(
    id: 'typhoon', name: '태풍', emoji: '🌪️',
    icon: Icons.cyclone_rounded,
    gradient: [Color(0xFF0A0E18), Color(0xFF141C2A), Color(0xFF1E2C3C), Color(0xFF283C4E)],
    orbColors: [Color(0xFF78909C), Color(0xFF546E7A), Color(0xFF90A4AE)],
  );

  static const yellowDust = AppTheme(
    id: 'yellow_dust', name: '황사', emoji: '🌪️🌫️',
    icon: Icons.blur_on_rounded,
    gradient: [Color(0xFF2A2218), Color(0xFF3E3422), Color(0xFF54482E), Color(0xFF6A5C3A)],
    orbColors: [Color(0xFFD4B868), Color(0xFFBCA050), Color(0xFFE8D088)],
  );

  // ── 기온 계열 ──
  static const hot = AppTheme(
    id: 'hot', name: '더움/폭염', emoji: '🔥',
    icon: Icons.local_fire_department_rounded,
    gradient: [Color(0xFF2A1018), Color(0xFF4A1820), Color(0xFF6A2428), Color(0xFF883430)],
    orbColors: [Color(0xFFFF8A65), Color(0xFFFF7043), Color(0xFFFFAB91)],
  );

  static const cold = AppTheme(
    id: 'cold', name: '추움/한파', emoji: '🥶',
    icon: Icons.severe_cold_rounded,
    gradient: [Color(0xFF0C1828), Color(0xFF142840), Color(0xFF1C3858), Color(0xFF244A70)],
    orbColors: [Color(0xFFB3E5FC), Color(0xFF81D4FA), Color(0xFFE1F5FE)],
  );

  static const cool = AppTheme(
    id: 'cool', name: '선선함', emoji: '🍃',
    icon: Icons.eco_rounded,
    gradient: [Color(0xFF142218), Color(0xFF1E3828), Color(0xFF2A5038), Color(0xFF386848)],
    orbColors: [Color(0xFFA5D6A7), Color(0xFF81C784), Color(0xFFC8E6C9)],
  );

  /// Manual selectable themes (6 curated)
  static const deepTeal = AppTheme(
    id: 'deep_teal', name: '딥 틸', emoji: '🌊',
    icon: Icons.water_rounded,
    gradient: [Color(0xFF0D1B2A), Color(0xFF1B3A4B), Color(0xFF2D5F5D), Color(0xFF3A7D7A)],
    orbColors: [Color(0xFF5EC4C0), Color(0xFF48A9A6), Color(0xFF7EC8C8)],
  );

  static const midnight = AppTheme(
    id: 'midnight', name: '미드나잇', emoji: '🌙',
    icon: Icons.dark_mode_rounded,
    gradient: [Color(0xFF0F0C29), Color(0xFF1A1440), Color(0xFF302B63), Color(0xFF24243E)],
    orbColors: [Color(0xFF7B68EE), Color(0xFF9B8CE8), Color(0xFF6C5CE7)],
  );

  static const sunset = AppTheme(
    id: 'sunset', name: '선셋', emoji: '🌅',
    icon: Icons.wb_twilight_rounded,
    gradient: [Color(0xFF2D1B30), Color(0xFF4A2040), Color(0xFF6B3050), Color(0xFF8B4060)],
    orbColors: [Color(0xFFE8A87C), Color(0xFFF0C090), Color(0xFFD4845A)],
  );

  static const forest = AppTheme(
    id: 'forest', name: '포레스트', emoji: '🌲',
    icon: Icons.park_rounded,
    gradient: [Color(0xFF1A2E1A), Color(0xFF2A4428), Color(0xFF3A5E38), Color(0xFF4A7848)],
    orbColors: [Color(0xFF8FBC8B), Color(0xFFA8D5A2), Color(0xFF6DAF6D)],
  );

  static const ocean = AppTheme(
    id: 'ocean', name: '오션', emoji: '🐋',
    icon: Icons.waves_rounded,
    gradient: [Color(0xFF0A1628), Color(0xFF152840), Color(0xFF1E4060), Color(0xFF286888)],
    orbColors: [Color(0xFF64B5F6), Color(0xFF42A5F5), Color(0xFF90CAF9)],
  );

  static const aurora = AppTheme(
    id: 'aurora', name: '오로라', emoji: '✨',
    icon: Icons.auto_awesome_rounded,
    gradient: [Color(0xFF0D1520), Color(0xFF1A2840), Color(0xFF1B4050), Color(0xFF2A5858)],
    orbColors: [Color(0xFF80DEEA), Color(0xFFA5D6A7), Color(0xFF4DD0E1)],
  );

  /// Selectable themes for manual mode
  static List<AppTheme> selectable = [
    deepTeal, midnight, sunset, forest, ocean, aurora,
  ];

  /// Map OpenWeatherMap API main to closest theme
  static AppTheme fromWeather(String weatherMain) {
    switch (weatherMain.toLowerCase()) {
      case 'clear':
        return sunny;
      case 'clouds':
        return cloudy;
      case 'rain':
        return rain;
      case 'drizzle':
        return drizzle;
      case 'thunderstorm':
        return thunder;
      case 'snow':
        return snow;
      case 'mist':
      case 'fog':
        return fog;
      case 'haze':
      case 'dust':
      case 'sand':
        return yellowDust;
      case 'tornado':
        return typhoon;
      default:
        return partlyClear;
    }
  }
}

class ThemeService {
  static const _boxName = 'settings';
  static const _themeKey = 'selected_theme';

  static Future<void> init() async {
    await Hive.openBox(_boxName);
  }

  Box get _box => Hive.box(_boxName);

  String get selectedThemeId => _box.get(_themeKey, defaultValue: AppThemes.auto);
  bool get isAutoMode => selectedThemeId == AppThemes.auto;

  Future<void> setTheme(String themeId) async {
    await _box.put(_themeKey, themeId);
  }

  AppTheme getActiveTheme({String? weatherMain}) {
    if (isAutoMode && weatherMain != null) {
      return AppThemes.fromWeather(weatherMain);
    }
    final id = selectedThemeId;
    return AppThemes.selectable.firstWhere(
      (t) => t.id == id,
      orElse: () => AppThemes.sunny,
    );
  }
}
