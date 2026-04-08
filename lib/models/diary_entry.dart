import 'package:hive/hive.dart';

part 'diary_entry.g.dart';

@HiveType(typeId: 0)
class DiaryEntry extends HiveObject {
  @HiveField(0)
  final String text;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final String weatherIcon;

  @HiveField(3)
  final String weatherDescription;

  @HiveField(4)
  final double temperature;

  @HiveField(5)
  final String weatherMain;

  @HiveField(6)
  final String location;

  DiaryEntry({
    required this.text,
    required this.date,
    required this.weatherIcon,
    required this.weatherDescription,
    required this.temperature,
    required this.weatherMain,
    this.location = '',
  });
}
