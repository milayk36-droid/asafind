import '../../core/services/supabase_service.dart';
import '../models/manual_job.dart';
class ManualJobRepository {
  // Offre proposee -> table jobs avec status='pending' pour validation admin avant publication.
  // Si Supabase non configure, on simule une proposition locale (a valider plus tard).
  Future<void> submit(ManualJob job) async {
    if (!SupabaseService.isConfigured) { await Future.delayed(const Duration(milliseconds: 300)); return; }
    await SupabaseService.client.from('jobs').insert(job.toJson());
  }
}
