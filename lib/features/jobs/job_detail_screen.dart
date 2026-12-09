import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/job.dart';
import '../../data/repositories/job_repository.dart';

class JobDetailScreen extends StatefulWidget {
  final String jobId;
  const JobDetailScreen({super.key, required this.jobId});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  Job? job;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    JobRepository().byId(widget.jobId).then((v) {
      if (mounted) {
        setState(() {
          job = v;
          loading = false;
        });
      }
    });
  }

  Future<void> _openApply(BuildContext context, Job j) async {
    final url = j.applyUrl.trim();

    if (url.isEmpty || url.contains('example.com')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lien officiel indisponible pour cette offre')),
      );
      return;
    }

    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lien invalide')),
      );
      return;
    }

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (job == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détails')),
        body: const Center(child: Text('Offre introuvable')),
      );
    }

    final j = job!;
    return Scaffold(
      appBar: AppBar(title: const Text('Détails')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(j.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(j.company, style: const TextStyle(fontSize: 16, color: Colors.deepPurple)),
            const SizedBox(height: 4),
            Text('${j.location} • ${j.employmentType} • ${j.workMode}'),
            const SizedBox(height: 16),
            Text(j.description),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _openApply(context, j),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF97316),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Postuler sur le site officiel',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Lien officiel : ${j.applyUrl}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
