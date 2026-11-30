import 'package:shared_preferences/shared_preferences.dart';
import '../models/job.dart';
import '../../core/services/supabase_service.dart';
class FavoritesRepository {
  static const _key = 'favorites_ids';
  Future<List<String>> _localIds() async { final p = await SharedPreferences.getInstance(); return p.getStringList(_key) ?? []; }
  Future<bool> isFavorite(String jobId) async {
    if (SupabaseService.isConfigured && SupabaseService.client.auth.currentUser != null) {
      final u = SupabaseService.client.auth.currentUser!;
      final r = await SupabaseService.client.from('favorites').select('id').eq('user_id', u.id).eq('job_id', jobId).maybeSingle();
      return r != null;
    }
    return (await _localIds()).contains(jobId);
  }
  Future<void> toggle(String jobId) async {
    if (SupabaseService.isConfigured && SupabaseService.client.auth.currentUser != null) {
      final u = SupabaseService.client.auth.currentUser!;
      if (await isFavorite(jobId)) await SupabaseService.client.from('favorites').delete().eq('user_id', u.id).eq('job_id', jobId);
      else await SupabaseService.client.from('favorites').insert({'user_id': u.id, 'job_id': jobId});
      return;
    }
    final p = await SharedPreferences.getInstance(); var ids = await _localIds();
    if (ids.contains(jobId)) ids.remove(jobId); else ids.add(jobId);
    await p.setStringList(_key, ids);
  }
  Future<List<String>> listIds() async {
    if (SupabaseService.isConfigured && SupabaseService.client.auth.currentUser != null) {
      final u = SupabaseService.client.auth.currentUser!;
      final r = await SupabaseService.client.from('favorites').select('job_id').eq('user_id', u.id);
      return (r as List).map((e)=> e['job_id'] as String).toList();
    }
    return _localIds();
  }
  // Migration local -> Supabase au login (a appeler apres connexion)
  Future<void> migrateLocalToSupabase() async {
    if (!SupabaseService.isConfigured) return;
    final u = SupabaseService.client.auth.currentUser; if (u==null) return;
    final ids = await _localIds(); if (ids.isEmpty) return;
    for (final id in ids) { try { await SupabaseService.client.from('favorites').upsert({'user_id': u.id, 'job_id': id}, onConflict: 'user_id,job_id'); } catch (_) {} }
    final p = await SharedPreferences.getInstance(); await p.remove(_key);
  }
}
