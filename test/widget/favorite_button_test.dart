import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:asafind/core/widgets/favorite_button.dart';
void main(){
  testWidgets('FavoriteButton affiche un coeur', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FavoriteButton(jobId:'test-1'))));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });
}
