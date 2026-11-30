import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/supabase_service.dart';
import '../../data/repositories/auth_repository.dart';
final authRepositoryProvider = Provider((ref) => AuthRepository());
final authUserProvider = StreamProvider<User?>((ref) {
  if (!SupabaseService.isConfigured) return const Stream.empty();
  return SupabaseService.client.auth.onAuthStateChange.map((e) => e.session?.user);
});
