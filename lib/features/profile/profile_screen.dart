import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/supabase_service.dart';
import '../../data/repositories/auth_repository.dart';
class ProfileScreen extends StatelessWidget { const ProfileScreen({super.key}); @override Widget build(BuildContext context){
  final user = SupabaseService.isConfigured ? SupabaseService.client.auth.currentUser : null;
  return Scaffold(appBar: AppBar(title: const Text('Profil')), body: ListView(padding: const EdgeInsets.all(16), children:[
    const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 48)), const SizedBox(height: 12),
    Center(child: Text(user?.email ?? 'Invite', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
    Center(child: Text(user==null ? 'Connectez-vous pour synchroniser vos favoris.' : 'Compte connecte', style: const TextStyle(color: Colors.grey))),
    const SizedBox(height: 20),
    if(user==null) ...[ElevatedButton(onPressed: ()=> context.go('/login'), child: const Text('Se connecter')), const SizedBox(height: 10), OutlinedButton(onPressed: ()=> context.go('/register'), child: const Text('Creer un compte'))],
    if(user!=null) ...[ElevatedButton(onPressed: () async { await AuthRepository().signOut(); if(context.mounted) context.go('/login'); }, child: const Text('Deconnexion')), const SizedBox(height: 10), OutlinedButton(onPressed: () => _showChangePassword(context), child: const Text('Changer mon mot de passe')), const SizedBox(height: 10), OutlinedButton(onPressed: () async { final ok = await showDialog<bool>(context: context, builder: (_)=> AlertDialog(title: const Text('Supprimer le compte ?'), content: const Text('Cette action est irreversible.'), actions: [TextButton(onPressed: ()=> Navigator.pop(context,false), child: const Text('Annuler')), ElevatedButton(onPressed: ()=> Navigator.pop(context,true), child: const Text('Supprimer'))])); if(ok==true){ await AuthRepository().deleteAccount(); if(context.mounted) context.go('/'); } }, child: const Text('Supprimer le compte', style: TextStyle(color: Colors.red)))],
    const SizedBox(height: 20), const Text('Parametres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    Card(child: Column(children:[ListTile(leading: const Icon(Icons.language), title: const Text('Langue'), subtitle: const Text('Francais / English'), trailing: const Icon(Icons.chevron_right)), ListTile(leading: const Icon(Icons.notifications_outlined), title: const Text('Notifications'), trailing: Switch(value: true, onChanged: (_){})), const ListTile(leading: Icon(Icons.info_outline), title: Text('A propos d\'AsaFind'), subtitle: Text('Version 0.6.0 - Phase 6'))])),
  ])); }
}

Future<void> _showChangePassword(BuildContext context) async {
  final pw1 = TextEditingController();
  final pw2 = TextEditingController();
  String? error;
  final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx2, setState) => AlertDialog(
    title: const Text('Changer mon mot de passe'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: pw1, obscureText: true, decoration: const InputDecoration(labelText: 'Nouveau mot de passe')),
      const SizedBox(height: 12),
      TextField(controller: pw2, obscureText: true, decoration: const InputDecoration(labelText: 'Confirmer le mot de passe')),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: Colors.red, fontSize: 13))),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
      ElevatedButton(onPressed: () {
        if (pw1.text.length < 8) { setState(() => error = 'Le mot de passe doit contenir au moins 8 caracteres.'); return; }
        if (pw1.text != pw2.text) { setState(() => error = 'Les mots de passe ne correspondent pas.'); return; }
        Navigator.pop(ctx, true);
      }, child: const Text('Enregistrer')),
    ],
  )));
  if (ok == true && context.mounted) {
    try {
      await AuthRepository().changePassword(pw1.text);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mot de passe mis a jour.')));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Echec. Reconnectez-vous puis reessayez.')));
    }
  }
}
