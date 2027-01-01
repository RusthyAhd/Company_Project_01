import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapon/core/app_state.dart';
import 'package:tapon/main.dart';

void main() {
  testWidgets('TapOn launches cleanly with LKR default currency',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = TapOnState();
    await state.init();

    expect(state.currency.code, 'LKR');
    expect(state.formatPrice(100), 'Rs. 30,000');

    await tester.pumpWidget(
      ChangeNotifierProvider<TapOnState>.value(
        value: state,
        child: const TapOnApp(),
      ),
    );
    expect(find.text('TIMEPIECES  •  FRAGRANCES  •  ATELIER'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
