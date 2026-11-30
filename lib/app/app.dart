import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'router.dart';
import 'theme/app_theme.dart';
class AsaFindApp extends StatelessWidget {
  const AsaFindApp({super.key});
  @override Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'AsaFind', debugShowCheckedModeBanner: false,
      theme: AppTheme.light, locale: const Locale('fr'),
      supportedLocales: const [Locale('fr'), Locale('en')],
      localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      routerConfig: appRouter,
    );
  }
}
