import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'services/diary_service.dart';
import 'services/theme_service.dart';
import 'screens/timeline_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DiaryService.init();
  await ThemeService.init();
  await initializeDateFormatting('ko');

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const OneDiaryApp());
}

class OneDiaryApp extends StatelessWidget {
  const OneDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '한 줄 일기',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFEFEFE),
        textTheme: GoogleFonts.notoSansKrTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6B7F5E),
          surface: const Color(0xFFFEFEFE),
        ),
      ),
      home: const TimelineScreen(),
    );
  }
}
