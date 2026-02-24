import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/dukaan_provider.dart';
import 'screens/home_shell_screen.dart';
import 'services/analytics_service.dart';
import 'services/firestore_service.dart';
import 'services/voice_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(const DukaanSaathiApp());
}

class DukaanSaathiApp extends StatelessWidget {
  const DukaanSaathiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => FirestoreService()),
        Provider(create: (_) => VoiceService()),
        Provider(create: (_) => AnalyticsService()),
        ChangeNotifierProxyProvider3<FirestoreService, VoiceService,
            AnalyticsService, DukaanProvider>(
          create: (_) => DukaanProvider(),
          update: (_, firestore, voice, analytics, provider) {
            provider ??= DukaanProvider();
            provider.configure(
              firestoreService: firestore,
              voiceService: voice,
              analyticsService: analytics,
            );
            return provider;
          },
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Dukaan Saathi',
        theme: AppTheme.darkTheme,
        home: const HomeShellScreen(),
      ),
    );
  }
}
