import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/external_sources.dart';
class SearchEverywhereScreen extends StatefulWidget { const SearchEverywhereScreen({super.key}); @override State<SearchEverywhereScreen> createState()=>_S(); }
class _S extends State<SearchEverywhereScreen> { final ctrl = TextEditingController();
  Future<void> _open(String url) async { final u = Uri.parse(url); if (await canLaunchUrl(u)) await launchUrl(u, mode: LaunchMode.externalApplication); }
  @override Widget build(BuildContext context)=> Scaffold(appBar: AppBar(title: const Text('Rechercher partout')), body: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
    const Text('1 mot-cle, toutes les sources', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8), const Text('AsaFind cherche dans sa base. Pour LinkedIn, Facebook et Google, on ouvre leur recherche officielle avec ton mot-cle (legal et a jour).', style: TextStyle(color: Colors.grey)),
    const SizedBox(height: 16),
    TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'ex: Comptable, Stage marketing, Flutter', prefixIcon: Icon(Icons.search), border: OutlineInputBorder())),
    const SizedBox(height: 16),
    ElevatedButton(onPressed: () => _open(ExternalSources.googleJobsUrl(ctrl.text.isEmpty? 'emploi' : ctrl.text)), child: const Text('Rechercher sur Google Jobs')),
    const SizedBox(height: 10), OutlinedButton(onPressed: () => _open(ExternalSources.linkedInSearchUrl(ctrl.text.isEmpty? 'emploi' : ctrl.text)), child: const Text('Rechercher sur LinkedIn')),
    const SizedBox(height: 10), OutlinedButton(onPressed: () => _open(ExternalSources.facebookSearchUrl(ctrl.text.isEmpty? 'emploi' : ctrl.text)), child: const Text('Rechercher sur Facebook')),
    const SizedBox(height: 10), OutlinedButton(onPressed: () => _open('https://www.emploi.mg/offres-emploi'), child: const Text('Rechercher sur Emploi.mg')),
    const SizedBox(height: 20), const Text('Toutes les sources', style: TextStyle(fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    Expanded(child: ListView(children: ExternalSources.links.map((s)=> Card(child: ListTile(title: Text(s.name), subtitle: Text(s.description), trailing: const Icon(Icons.open_in_new), onTap: ()=> _open(s.url)))).toList())),
  ]))); }
