import '../models/job.dart';
import '../models/search_filter.dart';
import '../../core/services/app_config.dart';
import '../../core/services/supabase_service.dart';
import '../datasources/supabase_job_datasource.dart';
class JobRepository {
  static final List<Job> demo = [
    Job(id:'1',title:'Assistant Administratif',company:'Exemple SARL',location:'Antananarivo',employmentType:'CDI',workMode:'Sur place',source:'Emploi.mg (demo)',category:'Emploi',description:'Accueil, gestion administrative.',salary:'Non precise'),
    Job(id:'2',title:'Developpeur Flutter Junior',company:'Tech MG',location:'A distance',employmentType:'CDD',workMode:'A distance',source:'ReliefWeb (demo)',category:'Emploi',description:'Developpement mobile Flutter.',salary:'Selon profil'),
    Job(id:'3',title:'Stage Marketing Digital',company:'ONG Exemple',location:'Antsirabe',employmentType:'Stage',workMode:'Hybride',source:'Stage MG (demo)',category:'Stage',description:'Reseaux sociaux, redaction.',salary:'Stage remunere'),
    Job(id:'4',title:'Comptable Debutant',company:'Cabinet Aina',location:'Toamasina',employmentType:'CDI',workMode:'Sur place',source:'Emploi.mg (demo)',category:'Emploi',description:'Saisie comptable.',salary:'Non precise'),
    Job(id:'5',title:'Redacteur Web Freelance',company:'Studio Kanto',location:'A distance',employmentType:'Freelance',workMode:'A distance',source:'Freelance (demo)',category:'Freelance',description:'Redaction SEO.',salary:'Par mission'),
  ];
  Future<({List<Job> jobs, int total, bool hasMore})> searchAdvanced(SearchFilter f) async {
    if (!AppConfig.showDemoJobs && !SupabaseService.isConfigured) { await Future.delayed(const Duration(milliseconds: 200)); return (jobs: <Job>[], total: 0, hasMore: false); }
    if (SupabaseService.isConfigured) { try { return await SupabaseJobDatasource().searchAdvanced(f); } catch (_) {} }
    await Future.delayed(const Duration(milliseconds: 250));
    var list = demo;
    if (f.query.isNotEmpty) list = list.where((j)=> (j.title+j.company+j.location).toLowerCase().contains(f.query.toLowerCase())).toList();
    if (f.category!=null && f.category!='Tous') list = list.where((j)=> j.category==f.category).toList();
    if (f.workMode!=null && f.workMode!='Tous') list = list.where((j)=> j.workMode==f.workMode).toList();
    if (f.employmentType!=null && f.employmentType!='Tous') list = list.where((j)=> j.employmentType==f.employmentType).toList();
    if (f.location!=null && f.location!.isNotEmpty) list = list.where((j)=> j.location.toLowerCase().contains(f.location!.toLowerCase())).toList();
    return (jobs: list, total: list.length, hasMore: false);
  }
  Future<List<Job>> search({String query='', String? category, String? workMode, String? employmentType}) async {
    final r = await searchAdvanced(SearchFilter(query: query, category: category, workMode: workMode, employmentType: employmentType));
    return r.jobs;
  }
  Future<Job?> byId(String id) async { final all = await search(); try{return all.firstWhere((j)=>j.id==id);}catch(_){return all.first;} }
  // Recherches enregistrees (Supabase si connecte, sinon local en memoire)
  Future<void> saveSearch(SearchFilter f) async {
    if (!SupabaseService.isConfigured) return;
    final u = SupabaseService.client.auth.currentUser; if (u==null) return;
    await SupabaseService.client.from('saved_searches').insert({'user_id': u.id, 'keywords': f.query, 'location': f.location, 'category': f.category, 'employment_type': f.employmentType, 'work_mode': f.workMode, 'notifications_enabled': true});
  }
}
