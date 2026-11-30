import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/supabase_service.dart';
class AuthRepository {
  SupabaseClient get _c => SupabaseService.client;
  Future<void> signInWithEmailOrUsername(String identifier, String password) async {
    String email = identifier;
    if (!identifier.contains('@')) {
      // Pseudo -> retrouver email via RPC publique securisee (profiles lecture restreinte : on utilise une fonction)
      // Fallback Phase 6 : si Supabase non configure, erreur explicite
      if (!SupabaseService.isConfigured) throw Exception('Backend non configure. Remplissez .env (Phase 5).');
      final res = await _c.from('profiles').select('email').eq('username', identifier).maybeSingle();
      if (res == null) throw Exception('Identifiant ou mot de passe incorrect.');
      email = res['email'] as String;
    }
    final r = await _c.auth.signInWithPassword(email: email, password: password);
    if (r.user == null) throw Exception('Identifiant ou mot de passe incorrect.');
  }
  Future<void> signUp({required String email, required String password, required String fullName, required String username, required String question, required String answer}) async {
    if (!SupabaseService.isConfigured) throw Exception('Backend non configure.');
    // Passe par Edge Function pour stocker answer_hash cote serveur
    final res = await _c.functions.invoke('register-with-security-question', body: {'email': email, 'password': password, 'full_name': fullName, 'username': username, 'question': question, 'answer': answer});
    if (res.status != 200) throw Exception('Inscription echouee. Verifiez pseudo/email.');
    // Connexion auto apres inscription
    await _c.auth.signInWithPassword(email: email, password: password);
  }
  Future<String> getSecurityQuestion(String identifier) async {
    final res = await _c.functions.invoke('verify-security-answer', body: {'step': 'get_question', 'identifier': identifier});
    return (res.data?['question'] as String?) ?? 'Question de securite';
  }
  Future<void> resetPasswordWithSecurityAnswer({required String identifier, required String answer, required String newPassword}) async {
    final res = await _c.functions.invoke('verify-security-answer', body: {'step': 'verify_and_reset', 'identifier': identifier, 'answer': answer, 'new_password': newPassword});
    if (res.status != 200) throw Exception('Reponse incorrecte ou trop de tentatives.');
  }
  Future<void> signOut() async => await _c.auth.signOut();
  Future<void> deleteAccount() async {
    final u = _c.auth.currentUser; if (u == null) return;
    await _c.from('profiles').delete().eq('id', u.id);
    await _c.auth.signOut();
  }
  Future<void> changePassword(String newPassword) async => await _c.auth.updateUser(UserAttributes(password: newPassword));
}
