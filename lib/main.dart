import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'routes/app_router.dart';
import 'viewmodels/speakfree_viewmodel.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SpeakFreeViewModel(),
      child: const SpeakFreeApp(),
    ),
  );
}

class SpeakFreeApp extends StatelessWidget {
  const SpeakFreeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SpeakFree',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}