import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/repositories/job_repository.dart';
import '../../data/models/job.dart';
import '../../core/widgets/category_badge.dart';
class JobDetailScreen extends StatefulWidget { final String jobId; const JobDetailScreen({super.key, required this.jobId}); @override State<JobDetailScreen> createState()=>_S(); }
class _S extends State<JobDetailScreen> { Job? job; bool fav=false; @override void initState(){ super.initState(); JobRepository().byId(widget.jobId).then((v)=> setState(()=>job=v)); } @override Widget build(BuildContext context){ if(job==null) return const Scaffold(body: Center(child: CircularProgressIndicator())); final j=job!; return Scaffold(appBar: AppBar(title: const Text('Détails')), body: ListView(padding: const EdgeInsets.all(20), children:[
  CategoryBadge(label: j.category), const SizedBox(height: 12), Text(j.title, style: Theme.of(context).textTheme.displayMedium), const SizedBox(height: 6), Text(j.company, style: const TextStyle(fontSize: 16, color: Colors.grey)),
  const SizedBox(height: 16), _row(Icons.location_on_outlined, 'Localisation', j.location), _row(Icons.work_outline, 'Contrat', j.employmentType), _row(Icons.laptop, 'Mode', j.workMode), _row(Icons.attach_money, 'Salaire', j.salary ?? 'Non précisé'), _row(Icons.source, 'Source', j.source),
  const SizedBox(height: 20), const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text(j.description ?? ''),
  const SizedBox(height: 16), const Text('Missions & compétences', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 8), const Text('• Voir la description complète sur le site original.\n• Vérifiez la date limite sur la source.\n• Ne payez jamais pour postuler.'),
  const SizedBox(height: 24), ElevatedButton.icon(icon: const Icon(Icons.open_in_new), label: const Text('Postuler sur le site original'), onPressed: () async { final uri=Uri.parse('https://example.com'); if(await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication); }),
  const SizedBox(height: 12), OutlinedButton.icon(icon: Icon(fav? Icons.bookmark : Icons.bookmark_border), label: Text(fav? 'Retirer des favoris' : 'Ajouter aux favoris'), onPressed: ()=> setState(()=>fav=!fav)),
  const SizedBox(height: 16), const Text('⚠️ AsaFind agrège des offres externes. Vérifiez toujours les détails sur le site original.', style: TextStyle(color: Colors.grey, fontSize: 12)),
])); } Widget _row(IconData i, String l, String v)=> Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children:[Icon(i, size: 20, color: Colors.grey), const SizedBox(width: 10), Text('$l : ', style: const TextStyle(fontWeight: FontWeight.w600)), Expanded(child: Text(v))])); }
