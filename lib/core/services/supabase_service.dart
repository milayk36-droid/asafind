import 'package:supabase_flutter/supabase_flutter.dart';
class SupabaseService {
  static const _url = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
  static bool get isConfigured => _url.isNotEmpty && _url.startsWith('http');
  static Future<void> init() async { if (!isConfigured) return; await Supabase.initialize(url: _url, anonKey: _anonKey); }
  static SupabaseClient get client => Supabase.instance.client;
  static bool get isLoggedIn => isConfigured && client.auth.currentUser != null;
}
