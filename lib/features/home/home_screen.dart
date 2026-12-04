import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/job_repository.dart';
import '../../data/models/job.dart';
import '../../core/services/supabase_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String cat = 'Tous';
  List<Job> jobs = [];
  bool loading = true;
  final List<String> cats = ['Tous', 'Emploi', 'Stage', 'Freelance', 'Volontariat'];
  StreamSubscription<List<Job>>? _sub;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() {
    _sub?.cancel();
    setState(() => loading = true);
    _sub = JobRepository().watchJobs(category: cat).listen((list) {
      if (mounted) {
        setState(() {
          jobs = list;
          loading = false;
        });
      }
    }, onError: (_) {
      if (mounted) setState(() => loading = false);
    });
    Future.delayed(const Duration(seconds: 3), () async {
      if (mounted && jobs.isEmpty && loading) {
        final r = await JobRepository().search(category: cat);
        if (mounted) {
          setState(() {
            jobs = r;
            loading = false;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: Color(0xFF7C3AED),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'A',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bonjour', style: TextStyle(fontSize: 13, color: Colors.grey)),
                      Text('Trouvez votre emploi', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                      Text('Madagascar', style: TextStyle(fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => context.go('/profile'),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(color: Colors.black26, blurRadius: 12),
                ],
              ),
              child: TextField(
                onSubmitted: (q) => context.go('/search'),
                decoration: const InputDecoration(
                  hintText: 'Metier, entreprise, mot-cle...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: cats.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final c = cats[idx];
                  final sel = c == cat;
                  return GestureDetector(
                    onTap: () {
                      setState(() => cat = c);
                      _subscribe();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: sel ? const Color(0xFFF97316) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.work_outline, size: 16, color: sel ? Colors.white : Colors.grey),
                          const SizedBox(width: 6),
                          Text(c, style: TextStyle(color: sel ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            const Row(
              children: [
                Text('Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Spacer(),
                Icon(Icons.arrow_forward, color: Color(0xFFF97316)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _catCard('Emploi CDI', 'Antananarivo', '9:00', const Color(0xFF7C3AED))),
                const SizedBox(width: 12),
                Expanded(child: _catCard('Stage', 'Antsirabe', '13:30', const Color(0xFF2563EB))),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Mon appercu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Trouvez votre emploi.', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('Plus vite. Ensemble.', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Offres, stages, freelance et teletravail accessibles depuis Madagascar.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (idx) {
                final d = today.add(Duration(days: idx));
                final sel = idx == 0;
                return Container(
                  width: 48,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFFF97316) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(['DIM', 'LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM'][d.weekday % 7], style: TextStyle(fontSize: 11, color: sel ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(d.day.toString().padLeft(2, '0'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: sel ? Colors.white : Colors.black)),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            const Text('Offres recentes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (loading)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
            if (!loading && jobs.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    const Icon(Icons.wifi_off_outlined, size: 40, color: Colors.grey),
                    const SizedBox(height: 10),
                    const Text('Aucune offre pour le moment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16), textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(SupabaseService.isConfigured ? 'Internet OK, mais aucune offre dans la base.' : 'Internet seul ne cree pas d’offres.', style: const TextStyle(color: Colors.grey), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: () => context.go('/search'), child: const Text('Rechercher quand meme')),
                  ],
                ),
              ),
            ...jobs.map((j) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: InkWell(
                onTap: () => context.go('/job/${j.id}'),
                child: Row(
                  children: [
                    Container(width: 4, height: 48, decoration: BoxDecoration(color: const Color(0xFF7C3AED), borderRadius: BorderRadius.circular(4))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(j.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('${j.company} - ${j.location}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text('${j.employmentType} - ${j.workMode}', style: const TextStyle(fontSize: 12, color: Color(0xFF7C3AED))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _catCard(String title, String loc, String time, Color c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 4, height: 28, color: c),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.access_time, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(loc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}
