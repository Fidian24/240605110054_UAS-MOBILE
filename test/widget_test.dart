import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resep_masakan_app/main.dart';

void main() {
  testWidgets('Navigasi bawah menampilkan 4 menu', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
    expect(find.text('Favorit'), findsOneWidget);
    expect(find.text('Bahan'), findsOneWidget);
    expect(find.text('Kuliner'), findsOneWidget);
  });
}
