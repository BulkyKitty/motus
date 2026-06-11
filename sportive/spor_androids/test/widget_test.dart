import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spor_androids/main.dart';

void main() {
  testWidgets('Nova Market POS login and dashboard smoke test', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('market_api'), (call) async {
          return jsonEncode(switch (call.method) {
            'login' => {'token': 'test-token'},
            'products' => [],
            'categories' => [],
            'sales' => [],
            'dashboard' => {
              'daily_sales': 77,
              'monthly_sales': 167,
              'product_count': 7,
              'critical_stock_count': 2,
              'top_selling': [],
              'top_profit': [],
            },
            _ => null,
          });
        });

    await tester.pumpWidget(const MarketPosApp());

    expect(find.text('Nova Market POS'), findsOneWidget);
    expect(find.text('Giris Yap'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.login));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Kontrol Paneli'), findsOneWidget);
    expect(find.text('Gunluk Satis'), findsOneWidget);
  });
}
