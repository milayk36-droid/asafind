import '../models/job.dart';
import '../models/search_filter.dart';
import '../../core/services/supabase_service.dart';
class SupabaseJobDatasource {
  Future<({List<Job> jobs, int total, bool hasMore})> searchAdvanced(SearchFilter f) async {
    final client = SupabaseService.client;
    // Via Edge Function search-jobs (recherche serveur, tri, pagination)
    try {
      final res = await client.functions.invoke('search-jobs', body: f.toJson());
      final data = res.data;
      if (data is Map && data['data'] is List) {
        final jobs = (data['data'] as List).map((e)=> Job.fromJson({...e, 'source': e['sources']?['name'] ?? e['source'] ?? 'Source'})).toList();
        final total = (data['count'] as int?) ?? jobs.length;
        return (jobs: jobs, total: total, hasMore: f.page * f.limit < total);
      }
    } catch (_) {}
    // Fallback : requete directe Supabase
    var q = client.from('jobs').select('*, sources(name)').eq('status','active').limit(f.limit);
    final res = await q;
    var list = (res as List).map((e)=> Job.fromJson({...e, 'source': e['sources']?['name'] ?? 'Source'})).toList();
    if (f.query.isNotEmpty) list = list.where((j)=> (j.title+j.company+j.location).toLowerCase().contains(f.query.toLowerCase())).toList();
    if (f.employmentType!=null) list = list.where((j)=> j.employmentType==f.employmentType).toList();
    if (f.workMode!=null) list = list.where((j)=> j.workMode==f.workMode).toList();
    if (f.location!=null && f.location!.isNotEmpty) list = list.where((j)=> j.location.toLowerCase().contains(f.location!.toLowerCase())).toList();
    if (f.sortBy==SortBy.relevance && f.query.isNotEmpty) list.sort((a,b)=> b.title.toLowerCase().contains(f.query.toLowerCase()) ? 1 : -1);
    return (jobs: list, total: list.length, hasMore: false);
  }
  Future<List<Job>> search({String query='', String? employmentType, String? workMode}) async {
    final r = await searchAdvanced(SearchFilter(query: query, employmentType: employmentType, workMode: workMode));
    return r.jobs;
  }
}
