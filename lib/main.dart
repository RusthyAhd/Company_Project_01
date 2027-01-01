import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/app_state.dart';
import 'core/theme.dart';
import 'screens/cart_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Full multi-device orientation support (phones, foldables, tablets, landscape)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  final state = TapOnState();
  await state.init();

  runApp(
    ChangeNotifierProvider<TapOnState>.value(
      value: state,
      child: const TapOnApp(),
    ),
  );
}

class TapOnApp extends StatelessWidget {
  const TapOnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TapOn',
      debugShowCheckedModeBanner: false,
      theme: TapOnTheme.light(),
      // Clamp extreme OS font scaling so dense luxury pricing & badges stay crisp
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final clamped = mq.textScaler.clamp(
          minScaleFactor: 0.88,
          maxScaleFactor: 1.15,
        );
        return MediaQuery(
          data: mq.copyWith(textScaler: clamped),
          child: child ?? const SizedBox.shrink(),
        );
      },
      routes: {
        '/cart': (_) => const CartScreen(),
      },
      home: const SplashScreen(),
    );
  }
}
