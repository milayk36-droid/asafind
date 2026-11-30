import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asafind/features/search/search_screen.dart';
void main(){
  testWidgets('SearchScreen affiche barre + filtres', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: SearchScreen())));
    await tester.pump();
    expect(find.text('Rechercher'), findsWidgets);
    expect(find.byType(TextField), findsWidgets);
  });
}
