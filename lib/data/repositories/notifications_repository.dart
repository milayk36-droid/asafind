import '../../core/services/supabase_service.dart';
class NotificationItem { final String id; final String title; final String message; final bool isRead; final DateTime createdAt; final String? jobId; NotificationItem({required this.id, required this.title, required this.message, required this.isRead, required this.createdAt, this.jobId}); }
class NotificationsRepository {
  Future<List<NotificationItem>> list() async {
    if (!SupabaseService.isConfigured || SupabaseService.client.auth.currentUser==null) return [];
    final u = SupabaseService.client.auth.currentUser!;
    final r = await SupabaseService.client.from('notifications').select('*').eq('user_id', u.id).order('created_at', ascending: false).limit(50);
    return (r as List).map((e)=> NotificationItem(id: e['id'], title: e['title'], message: e['message'], isRead: e['is_read']??false, createdAt: DateTime.parse(e['created_at']), jobId: e['job_id'])).toList();
  }
  Future<int> unreadCount() async { final l = await list(); return l.where((n)=> !n.isRead).length; }
  Future<void> markRead(String id) async { if(!SupabaseService.isConfigured) return; await SupabaseService.client.from('notifications').update({'is_read': true}).eq('id', id); }
  Future<void> markAllRead() async { if(!SupabaseService.isConfigured) return; final u = SupabaseService.client.auth.currentUser; if(u==null) return; await SupabaseService.client.from('notifications').update({'is_read': true}).eq('user_id', u.id).eq('is_read', false); }
  // Enregistrement alerte : active notifications pour une recherche
  Future<void> createAlert({required String keywords, String? location, String? employmentType, String? workMode}) async {
    if(!SupabaseService.isConfigured) return; final u = SupabaseService.client.auth.currentUser; if(u==null) return;
    await SupabaseService.client.from('saved_searches').insert({'user_id': u.id, 'keywords': keywords, 'location': location, 'employment_type': employmentType, 'work_mode': workMode, 'notifications_enabled': true});
  }
}
