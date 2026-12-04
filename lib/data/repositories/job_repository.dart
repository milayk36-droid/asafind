import '../models/job.dart';
import '../../core/services/supabase_service.dart';

class JobRepository {
  Future<List<Job>> search({String? query, String? category}) async {
    if (!SupabaseService.isConfigured) return [];
    try {
      final res = await SupabaseService.client.from('jobs').select().eq('is_active', true).order('created_at', ascending: false);
      var list = (res as List).map((e) => Job.fromJson(e as Map<String, dynamic>)).toList();
      if (category != null && category != 'Tous' && category.isNotEmpty) {
        list = list.where((j) => j.category == category).toList();
      }
      if (query != null && query.trim().isNotEmpty) {
        final s = query.toLowerCase();
        list = list.where((j) => j.title.toLowerCase().contains(s) || j.company.toLowerCase().contains(s) || j.location.toLowerCase().contains(s) || (j.description ?? '').toLowerCase().contains(s)).toList();
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<({bool hasMore, List<Job> jobs, int total})> searchAdvanced(dynamic f) async {
    String? q;
    String? cat;
    try { q = f.query as String?; } catch (_) {}
    try { cat = f.category as String?; } catch (_) {}
    final list = await search(query: q, category: cat);
    return (hasMore: false, jobs: list, total: list.length);
  }

  Stream<List<Job>> watchJobs({String? category}) {
    if (!SupabaseService.isConfigured) return Stream.value([]);
    return SupabaseService.client.from('jobs').stream(primaryKey: ['id']).order('created_at', ascending: false).map((rows) {
      var list = rows.map((e) => Job.fromJson(e as Map<String, dynamic>)).toList();
      if (category != null && category != 'Tous' && category.isNotEmpty) {
        list = list.where((j) => j.category == category).toList();
      }
      return list;
    });
  }

  Future<Job?> byId(String id) async {
    if (!SupabaseService.isConfigured) return null;
    try {
      final res = await SupabaseService.client.from('jobs').select().eq('id', id).maybeSingle();
      if (res == null) return null;
      return Job.fromJson(res as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<Job?> getById(String id) async {
    return byId(id);
  }
}
