import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/external_sources.dart';
class SourcesScreen extends StatelessWidget { const SourcesScreen({super.key}); @override Widget build(BuildContext context)=> Scaffold(appBar: AppBar(title: const Text('Sources externes')), body: ListView(padding: const EdgeInsets.all(16), children:[
  const Text('Sources autorisees', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 8), const Text('AsaFind synchronise uniquement les API / RSS autorises. Pour les autres sources, nous proposons un raccourci vers leur recherche officielle.', style: TextStyle(color: Colors.grey)),
  const SizedBox(height: 16),
  ...ExternalSources.links.map((s)=> Card(child: ListTile(title: Text(s.name), subtitle: Text(s.description), trailing: const Icon(Icons.open_in_new), onTap: () async { final u = Uri.parse(s.url); if (await canLaunchUrl(u)) await launchUrl(u, mode: LaunchMode.externalApplication); }))),
  const SizedBox(height: 16), const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Derniere verification : affichee sur chaque offre (last_verified_at). Offres expirees ou supprimees : marquees Expiree et exclues des resultats.', style: TextStyle(color: Colors.grey, fontSize: 12)))),
])); }
