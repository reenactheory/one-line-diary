import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class WeatherData {
  final String icon;
  final String description;
  final double temperature;
  final String main;

  WeatherData({
    required this.icon,
    required this.description,
    required this.temperature,
    required this.main,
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
  // Free tier OpenWeatherMap API key - users should replace with their own
  static const String _apiKey = 'YOUR_API_KEY';
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  Future<WeatherData?> getCurrentWeather() async {
    try {
      final position = await _getPosition();
      if (position == null) return _fallbackWeather();

      final url = Uri.parse(
        '$_baseUrl?lat=${position.latitude}&lon=${position.longitude}'
        '&appid=$_apiKey&units=metric&lang=kr',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 5),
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
