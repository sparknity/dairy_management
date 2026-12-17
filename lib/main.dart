import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'features/onboarding/presentation/welcome_language_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const DairyLedgerApp());
}

class DairyLedgerApp extends StatelessWidget {
  const DairyLedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DairyLedger',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF7F8F6),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _green = Color(0xFF2E6B50);
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(const Duration(seconds: 3), _openLanguageScreen);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  void _openLanguageScreen() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const WelcomeLanguageScreen(),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _openLanguageScreen,
        behavior: HitTestBehavior.opaque,
        child: CustomPaint(
          painter: _DotPatternPainter(),
          child: SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: const [
                    _Branding(),
                    Positioned(bottom: 27, child: _PageIndicator()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Branding extends StatelessWidget {
  const _Branding();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 63,
          height: 63,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: const CustomPaint(
            size: Size(24, 28),
            painter: _MilkDropPainter(),
          ),
        ),
        const SizedBox(height: 17),
        const Text(
          'DairyLedger',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            height: 1.15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Simple Dairy Operations & Khata',
          style: TextStyle(
            color: Color(0xFFE4F0E9),
            fontSize: 11,
            height: 1.2,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            3,
            (index) => Container(
              width: 6,
              height: 6,
              margin: EdgeInsets.only(right: index == 2 ? 0 : 5),
              decoration: BoxDecoration(
                color: const Color(0xFFD8E8DE),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
        const SizedBox(height: 11),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF39775D),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF4A846A), width: 0.7),
          ),
          child: const Text(
            'Version 1.0  •  Offline Ready',
            style: TextStyle(
              color: Color(0xFFE5F0E9),
              fontSize: 8,
              height: 1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFDDE3DE)
      ..style = PaintingStyle.fill;
    for (double y = 5; y < size.height; y += 10) {
      for (double x = 5; x < size.width; x += 10) {
        canvas.drawCircle(Offset(x, y), 0.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MilkDropPainter extends CustomPainter {
  const _MilkDropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF2E6B50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final drop = Path()
      ..moveTo(size.width * 0.5, size.height * 0.08)
      ..cubicTo(
        size.width * 0.4,
        size.height * 0.25,
        size.width * 0.18,
        size.height * 0.48,
        size.width * 0.18,
        size.height * 0.65,
      )
      ..cubicTo(
        size.width * 0.18,
        size.height * 0.86,
        size.width * 0.32,
        size.height * 0.96,
        size.width * 0.5,
        size.height * 0.96,
      )
      ..cubicTo(
        size.width * 0.68,
        size.height * 0.96,
        size.width * 0.82,
        size.height * 0.86,
        size.width * 0.82,
        size.height * 0.65,
      )
      ..cubicTo(
        size.width * 0.82,
        size.height * 0.48,
        size.width * 0.6,
        size.height * 0.25,
        size.width * 0.5,
        size.height * 0.08,
      );
    canvas.drawPath(drop, stroke);

    final innerWave = Path()
      ..moveTo(size.width * 0.34, size.height * 0.66)
      ..cubicTo(
        size.width * 0.41,
        size.height * 0.58,
        size.width * 0.46,
        size.height * 0.56,
        size.width * 0.52,
        size.height * 0.48,
      )
      ..cubicTo(
        size.width * 0.53,
        size.height * 0.58,
        size.width * 0.68,
        size.height * 0.66,
        size.width * 0.64,
        size.height * 0.75,
      )
      ..cubicTo(
        size.width * 0.59,
        size.height * 0.86,
        size.width * 0.4,
        size.height * 0.84,
        size.width * 0.34,
        size.height * 0.76,
      );
    canvas.drawPath(innerWave, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
