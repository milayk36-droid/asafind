import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/asa_text_field.dart';
import '../../data/repositories/auth_repository.dart';
class RegisterScreen extends StatefulWidget { const RegisterScreen({super.key}); @override State<RegisterScreen> createState()=>_S(); }
class _S extends State<RegisterScreen> { final name=TextEditingController(); final pseudo=TextEditingController(); final email=TextEditingController(); final pw=TextEditingController(); final pw2=TextEditingController(); final ans=TextEditingController(); String q='Quel est le prenom de votre meilleur ami ?'; bool accept=false; bool loading=false; String? err;
  Future<void> _submit() async { if(pw.text!=pw2.text){ setState(()=>err='Les mots de passe ne correspondent pas.'); return; } if(!accept){ setState(()=>err='Veuillez accepter les CGU.'); return; } if(ans.text.trim().length<3){ setState(()=>err='Reponse trop courte. Choisissez une reponse longue.'); return; } setState((){loading=true; err=null;}); try{ await AuthRepository().signUp(email: email.text.trim(), password: pw.text, fullName: name.text.trim(), username: pseudo.text.trim(), question: q, answer: ans.text.trim()); if(mounted) context.go('/'); }catch(e){ setState(()=>err='Inscription echouee. Pseudo/email peut-etre deja utilise.'); } finally{ setState(()=>loading=false); } }
  @override Widget build(BuildContext context)=> Scaffold(appBar: AppBar(title: const Text('Inscription')), body: ListView(padding: const EdgeInsets.all(20), children:[
    AsaTextField(label: 'Nom complet', controller: name), const SizedBox(height: 14), AsaTextField(label: 'Pseudo unique', controller: pseudo), const SizedBox(height: 14), AsaTextField(label: 'Email', controller: email, keyboardType: TextInputType.emailAddress),
    const SizedBox(height: 14), AsaTextField(label: 'Mot de passe', controller: pw, obscure: true), const SizedBox(height: 14), AsaTextField(label: 'Confirmer le mot de passe', controller: pw2, obscure: true),
    const SizedBox(height: 14), const Text('Question de securite', style: TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8), DropdownButtonFormField<String>(value: q, decoration: const InputDecoration(border: OutlineInputBorder()), items: const ['Quel est le prenom de votre meilleur ami ?','Quel est le nom de votre premiere ecole ?','Quelle est votre ville de naissance ?'].map((e)=>DropdownMenuItem(value:e, child: Text(e))).toList(), onChanged: (v)=> setState(()=>q=v!)),
    const SizedBox(height: 14), AsaTextField(label: 'Reponse secrete', controller: ans, hint: 'Ne la partagez avec personne'),
    if(err!=null) Padding(padding: const EdgeInsets.only(top:12), child: Text(err!, style: const TextStyle(color: Colors.red))),
    CheckboxListTile(value: accept, onChanged: (v)=> setState(()=>accept=v!), title: const Text('J\'accepte les CGU et la politique de confidentialite', style: TextStyle(fontSize: 13))),
    ElevatedButton(onPressed: loading? null : _submit, child: Text(loading? 'Creation...' : 'Creer mon compte')),
    const SizedBox(height: 12), const Text('La recuperation par question secrete seule est moins securisee qu\'un email verifie. Choisissez une reponse longue et non devinable.', style: TextStyle(color: Colors.grey, fontSize: 12)),
  ])); }
