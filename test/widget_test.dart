import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:waiton_flutter/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets('WaitOn opens with the five main navigation destinations', (tester) async {
    await tester.pumpWidget(const WaitOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('waiton.'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Aktivitas'), findsOneWidget);
    expect(find.text('Kalender'), findsOneWidget);
    expect(find.text('Insight'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
  });
}
