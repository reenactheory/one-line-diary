import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class WeatherData {
  final String icon;
  final String description;
  final double temperature;
  final String main;
  final String location;

  WeatherData({
    required this.icon,
    required this.description,
    required this.temperature,
    required this.main,
    required this.location,
  });

  String get emoji {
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

  String get displayText => '$emoji $description ${temperature.round()}°C';
}

class WeatherService {
  static const String _apiKey = '9c05eb1718b8f3821754fdf82477a6bf';
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  // Default fallback: Seoul
  static const _defaultLat = 37.5665;
  static const _defaultLon = 126.9780;

  Future<WeatherData?> getCurrentWeather() async {
    try {
      final position = await _getPosition();
      final lat = position?.latitude ?? _defaultLat;
      final lon = position?.longitude ?? _defaultLon;

      final url = Uri.parse(
        '$_baseUrl?lat=$lat&lon=$lon'
        '&appid=$_apiKey&units=metric&lang=kr',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final weather = data['weather'][0];
        final temp = (data['main']['temp'] as num).toDouble();

        return WeatherData(
          icon: weather['icon'],
          description: weather['description'],
          temperature: temp,
          main: weather['main'],
          location: data['name'] ?? '',
        );
      }
    } catch (_) {}

    return _fallbackWeather();
  }

  WeatherData _fallbackWeather() {
    return WeatherData(
      icon: '01d',
      description: '날씨 정보 없음',
      temperature: 0,
      main: 'Clear',
      location: '',
    );
  }

  Future<Position?> _getPosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }

      if (permission == LocationPermission.deniedForever) return null;

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 5),
        ),
      );
    } catch (_) {
      return null;
    }
  }
}
