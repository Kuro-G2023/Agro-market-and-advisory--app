import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:agromarket_advisory_app/main.dart';
import 'package:agromarket_advisory_app/providers/auth_provider.dart';
import 'package:agromarket_advisory_app/providers/product_provider.dart';
import 'package:agromarket_advisory_app/providers/advisory_provider.dart';
import 'package:agromarket_advisory_app/providers/notification_provider.dart';

void main() {
  testWidgets('App starts and displays splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => ProductProvider()),
          ChangeNotifierProvider(create: (_) => AdvisoryProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ],
        child: const AgroMarketAdvisoryApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Agro Market & Advisory'), findsOneWidget);
    expect(find.byIcon(Icons.agriculture), findsOneWidget);
  });
}