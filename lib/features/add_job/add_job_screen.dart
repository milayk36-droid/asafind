import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/widgets/asa_text_field.dart';
import '../../data/models/manual_job.dart';
import '../../data/repositories/manual_job_repository.dart';
class AddJobScreen extends StatefulWidget { const AddJobScreen({super.key}); @override State<AddJobScreen> createState()=>_S(); }
class _S extends State<AddJobScreen> {
  final title=TextEditingController(); final company=TextEditingController(); final loc=TextEditingController(); final url=TextEditingController(); final desc=TextEditingController();
  String type='CDI'; String mode='Sur place'; String source='Facebook'; bool loading=false; String? err; String? okMsg;
  Future<void> _submit() async {
    if (title.text.trim().isEmpty || company.text.trim().isEmpty || url.text.trim().isEmpty) { setState(()=>err='Titre, entreprise et lien original sont obligatoires.'); return; }
    if (!url.text.startsWith('http')) { setState(()=>err='Le lien doit commencer par https://'); return; }
    setState((){loading=true; err=null; okMsg=null;});
    try {
      await ManualJobRepository().submit(ManualJob(title: title.text.trim(), company: company.text.trim(), location: loc.text.trim().isEmpty? 'Madagascar' : loc.text.trim(), employmentType: type, workMode: mode, originalUrl: url.text.trim(), sourceName: source, description: desc.text.trim()));
      setState(()=>okMsg='Offre envoyee pour validation. Elle sera publiee apres verification.');
      title.clear(); company.clear(); loc.clear(); url.clear(); desc.clear();
    } catch (e) { setState(()=>err='Echec. Verifiez votre connexion ou connectez-vous.'); }
    finally { setState(()=>loading=false); }
  }
  @override Widget build(BuildContext context)=> Scaffold(appBar: AppBar(title: const Text('Ajouter une offre / stage')), body: ListView(padding: const EdgeInsets.all(20), children:[
    const Text('Vu une offre sur Facebook, LinkedIn ou Google ? Ajoutez-la ici.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8), const Text('Vous ne copiez pas tout le site : vous mettez le lien original. AsaFind verifie avant de publier.', style: TextStyle(color: Colors.grey)),
    const SizedBox(height: 16),
    AsaTextField(label: 'Titre de l\'offre *', controller: title, hint: 'ex: Assistant Comptable'), const SizedBox(height: 12),
    AsaTextField(label: 'Entreprise *', controller: company), const SizedBox(height: 12),
    AsaTextField(label: 'Ville', controller: loc, hint: 'ex: Antananarivo'), const SizedBox(height: 12),
    AsaTextField(label: 'Lien original *', controller: url, hint: 'https://facebook.com/... ou https://linkedin.com/...'), const SizedBox(height: 12),
    AsaTextField(label: 'Description (optionnel)', controller: desc), const SizedBox(height: 12),
    DropdownButtonFormField<String>(value: type, decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()), items: ['CDI','CDD','Stage','Freelance','Volontariat'].map((e)=>DropdownMenuItem(value:e, child: Text(e))).toList(), onChanged: (v)=> setState(()=>type=v!)),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(value: mode, decoration: const InputDecoration(labelText: 'Mode', border: OutlineInputBorder()), items: ['Sur place','A distance','Hybride'].map((e)=>DropdownMenuItem(value:e, child: Text(e))).toList(), onChanged: (v)=> setState(()=>mode=v!)),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(value: source, decoration: const InputDecoration(labelText: 'Vue sur', border: OutlineInputBorder()), items: ['Facebook','LinkedIn','Google','Emploi.mg','Autre'].map((e)=>DropdownMenuItem(value:e, child: Text(e))).toList(), onChanged: (v)=> setState(()=>source=v!)),
    if (err!=null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(err!, style: const TextStyle(color: Colors.red))),
    if (okMsg!=null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(okMsg!, style: const TextStyle(color: Colors.green))),
    const SizedBox(height: 16), ElevatedButton(onPressed: loading? null : _submit, child: Text(loading? 'Envoi...' : 'Envoyer pour validation')),
    const SizedBox(height: 16),
    const Text('Rechercher aussi ailleurs en 1 clic :', style: TextStyle(fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    Wrap(spacing: 8, children: [
      OutlinedButton(onPressed: () async { final u = Uri.parse('https://www.google.com/search?q=emploi+Madagascar&ibp=htl;jobs'); if (await canLaunchUrl(u)) await launchUrl(u, mode: LaunchMode.externalApplication); }, child: const Text('Google Jobs')),
      OutlinedButton(onPressed: () async { final u = Uri.parse('https://www.linkedin.com/jobs/search/?location=Madagascar'); if (await canLaunchUrl(u)) await launchUrl(u, mode: LaunchMode.externalApplication); }, child: const Text('LinkedIn')),
      OutlinedButton(onPressed: () async { final u = Uri.parse('https://www.facebook.com/search/groups/?q=emploi%20Madagascar'); if (await canLaunchUrl(u)) await launchUrl(u, mode: LaunchMode.externalApplication); }, child: const Text('Facebook')),
    ]),
  ]));
}
