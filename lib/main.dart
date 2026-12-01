// Math tutor for Cobus, grades 5 to 7, Ontario curriculum.
// Offline, no account, no ads. Built for Cobus, personal family use.

import 'package:flutter/material.dart';

import 'screens/home.dart';
import 'services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final progress = await ProgressService.load();
  runApp(MathTutorApp(progress: progress));
}

class MathTutorApp extends StatefulWidget {
  final ProgressService progress;

  const MathTutorApp({super.key, required this.progress});

  @override
  State<MathTutorApp> createState() => _MathTutorAppState();
}

class _MathTutorAppState extends State<MathTutorApp> {
  bool _setupDone = false;

  @override
  void initState() {
    super.initState();
    _setupDone = widget.progress.hasProfile;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Math Tutor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      // On a wide desktop screen the app stays a centred column instead
      // of stretching across the whole window. On a phone the column
      // is wider than the screen, so nothing changes there. The builder
      // wraps the navigator, so every screen, including pushed ones,
      // gets the same treatment.
      builder: (context, child) {
        return Container(
          color: const Color(0xFFE4E8F7),
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: child,
          ),
        );
      },
      home: _setupDone
          ? HomeScreen(progress: widget.progress)
          : SetupScreen(
              progress: widget.progress,
              onDone: () => setState(() => _setupDone = true),
            ),
    );
  }
}
