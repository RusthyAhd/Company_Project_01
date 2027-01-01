import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/app_state.dart';
import 'core/theme.dart';
import 'screens/cart_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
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
      routes: {
        '/cart': (_) => const CartScreen(),
      },
      home: const SplashScreen(),
    );
  }
}
