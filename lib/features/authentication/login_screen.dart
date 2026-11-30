import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/asa_text_field.dart';
import '../../data/repositories/auth_repository.dart';
class LoginScreen extends StatefulWidget { const LoginScreen({super.key}); @override State<LoginScreen> createState()=>_S(); }
class _S extends State<LoginScreen> { final id=TextEditingController(); final pw=TextEditingController(); bool show=false; bool loading=false; String? err;
  Future<void> _login() async { setState((){loading=true; err=null;}); try { await AuthRepository().signInWithEmailOrUsername(id.text.trim(), pw.text); if(mounted) context.go('/'); } catch(e){ setState(()=>err='Identifiant ou mot de passe incorrect.'); } finally { setState(()=>loading=false); } }
  @override Widget build(BuildContext context)=> Scaffold(appBar: AppBar(title: const Text('Connexion')), body: Padding(padding: const EdgeInsets.all(20), child: Column(children:[
    const Text('Bon retour !', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 20),
    AsaTextField(label: 'Email ou pseudo', controller: id, hint: 'ex: aina@email.com ou aina_01'),
    const SizedBox(height: 16), AsaTextField(label: 'Mot de passe', controller: pw, obscure: !show, suffix: IconButton(icon: Icon(show? Icons.visibility_off : Icons.visibility), onPressed: ()=> setState(()=>show=!show))),
    if(err!=null) Padding(padding: const EdgeInsets.only(top:12), child: Text(err!, style: const TextStyle(color: Colors.red))),
    Align(alignment: Alignment.centerRight, child: TextButton(onPressed: ()=> context.go('/forgot'), child: const Text('Mot de passe oublie ?'))),
    const SizedBox(height: 12), ElevatedButton(onPressed: loading? null : _login, child: Text(loading? 'Connexion...' : 'Se connecter')),
    const SizedBox(height: 12), TextButton(onPressed: ()=> context.go('/register'), child: const Text('Pas encore de compte ? S\'inscrire')),
  ]))); }
