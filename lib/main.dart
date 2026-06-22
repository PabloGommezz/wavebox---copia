import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'services/audio_handler.dart';
import 'services/library_service.dart';
import 'providers/player_provider.dart';
import 'providers/library_provider.dart';
import 'screens/main_shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.wavebox.audio',
    androidNotificationChannelName: 'Wavebox',
    androidNotificationOngoing: true,
    androidStopForegroundOnPause: true,
  );

  await LibraryService.init();

  final audioHandler = WaveboxAudioHandler();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          final library = LibraryProvider();
          library.load();
          return library;
        }),
        ChangeNotifierProvider(
          create: (_) => PlayerProvider(audioHandler),
        ),
      ],
      child: const WaveboxApp(),
    ),
  );
}

class WaveboxApp extends StatelessWidget {
  const WaveboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wavebox',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      home: const MainShell(),
    );
  }
}