import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/asa_search_bar.dart';
import '../../core/widgets/job_card.dart';
import '../../core/widgets/asa_empty_state.dart';
import '../../data/models/search_filter.dart';
import 'search_provider.dart';
class SearchScreen extends ConsumerStatefulWidget { const SearchScreen({super.key}); @override ConsumerState<SearchScreen> createState()=>_S(); }
class _S extends ConsumerState<SearchScreen> {
  final ctrl = TextEditingController();
  final locCtrl = TextEditingController();
  SortBy sort = SortBy.recent;
  @override Widget build(BuildContext context){
    final results = ref.watch(searchResultsProvider);
    final history = ref.watch(searchHistoryProvider);
    final filter = ref.watch(searchFilterProvider);
    void apply({String? q, String? loc, String? emp, String? mode, String? cat, SortBy? s}){ ref.read(searchFilterProvider.notifier).state = filter.copyWith(query: q ?? filter.query, location: loc, category: cat, employmentType: emp, workMode: mode, sortBy: s ?? filter.sortBy, page: 1); }
    return Scaffold(appBar: AppBar(title: const Text('Rechercher'), actions:[IconButton(icon: const Icon(Icons.bookmark_add_outlined), tooltip: 'Enregistrer cette recherche', onPressed: () async { await ref.read(searchFilterProvider.notifier).state; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recherche enregistree (connectez-vous pour les alertes).'))); })]),
    body: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      AsaSearchBar(controller: ctrl, onSubmitted: (v){ if(v.isNotEmpty && !history.contains(v)) ref.read(searchHistoryProvider.notifier).state=[v, ...history].take(8).toList(); apply(q: v); }),
      const SizedBox(height: 12),
      TextField(controller: locCtrl, decoration: const InputDecoration(hintText: 'Ville ou region (ex: Antananarivo)', prefixIcon: Icon(Icons.location_on_outlined)), onSubmitted: (v)=> apply(loc: v.isEmpty? null : v)),
      const SizedBox(height: 12),
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children:[
        _drop('Contrat', ['Tous','CDI','CDD','Stage','Freelance','Volontariat'], filter.employmentType ?? 'Tous', (v)=> apply(emp: v=='Tous'? null : v)),
        const SizedBox(width: 8), _drop('Mode', ['Tous','Sur place','A distance','Hybride'], filter.workMode ?? 'Tous', (v)=> apply(mode: v=='Tous'? null : v)),
        const SizedBox(width: 8), _drop('Categorie', ['Tous','Emploi','Stage','Freelance','Volontariat'], filter.category ?? 'Tous', (v)=> apply(cat: v=='Tous'? null : v)),
        const SizedBox(width: 8), _drop('Tri', ['Plus recents','Pertinence','Date limite'], sort==SortBy.recent?'Plus recents':sort==SortBy.relevance?'Pertinence':'Date limite', (v){ setState(()=> sort = v=='Pertinence'? SortBy.relevance : v=='Date limite'? SortBy.deadline : SortBy.recent); apply(s: sort); }),
      ])),
      const SizedBox(height: 12),
      Wrap(spacing: 8, children: history.map((h)=> ActionChip(label: Text(h), onPressed: (){ ctrl.text=h; apply(q: h); })).toList()),
      const SizedBox(height: 12),
      results.when(data: (r)=> Text('${r.total} resultat(s)', style: Theme.of(context).textTheme.titleMedium), loading: ()=> const Text('Recherche...'), error: (_,__)=> const Text('Erreur de recherche')),
      const SizedBox(height: 8),
      Expanded(child: results.when(
        data: (r)=> r.jobs.isEmpty ? const AsaEmptyState(icon: Icons.search_off, title: 'Aucun resultat', subtitle: 'Essayez un autre mot-cle, une autre ville ou un autre filtre.') : ListView(children: [...r.jobs.map((j)=> JobCard(job: j, onTap: ()=> context.go('/job/${j.id}'))), if(r.hasMore) Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: OutlinedButton(onPressed: ()=> ref.read(searchFilterProvider.notifier).state = filter.copyWith(page: filter.page+1), child: const Text('Charger plus')))]),
        loading: ()=> const Center(child: CircularProgressIndicator()),
        error: (e,_)=> Center(child: Text('Erreur: $e')),
      )),
    ])));
  }
  Widget _drop(String label, List<String> items, String value, ValueChanged<String> onChanged)=> Container(padding: const EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE2E8F0)), borderRadius: BorderRadius.circular(12)), child: DropdownButton<String>(value: value, underline: const SizedBox(), items: items.map((e)=> DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v)=> onChanged(v!)));
}
