import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/services/supabase_service.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try { await SupabaseService.init(); } catch (_) {}
  runApp(const ProviderScope(child: AsaFindApp()));
}
