import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/job_card.dart';
import '../../core/widgets/asa_empty_state.dart';
import '../../data/repositories/favorites_repository.dart';
import 'favorites_provider.dart';
class FavoritesScreen extends ConsumerWidget { const FavoritesScreen({super.key}); @override Widget build(BuildContext context, WidgetRef ref){
  final favs = ref.watch(favoritesProvider);
  return Scaffold(appBar: AppBar(title: const Text('Mes Favoris'), actions:[IconButton(icon: const Icon(Icons.refresh), onPressed: ()=> ref.invalidate(favoritesProvider))]), body: favs.when(
    data: (list)=> list.isEmpty ? const AsaEmptyState(icon: Icons.favorite_border, title: 'Aucun favori', subtitle: 'Touchez le coeur sur une offre pour l\'enregistrer ici.') : ListView(children: list.map((j)=> Dismissible(key: Key(j.id), direction: DismissDirection.endToStart, background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete, color: Colors.white)), confirmDismiss: (_) async => await showDialog<bool>(context: context, builder: (_)=> AlertDialog(title: const Text('Retirer des favoris ?'), actions:[TextButton(onPressed: ()=> Navigator.pop(context,false), child: const Text('Annuler')), ElevatedButton(onPressed: ()=> Navigator.pop(context,true), child: const Text('Retirer'))])) ?? false, onDismissed: (_) async { await FavoritesRepository().toggle(j.id); ref.invalidate(favoritesProvider); }, child: JobCard(job: j, onTap: ()=> context.go('/job/${j.id}')))).toList()),
    loading: ()=> const Center(child: CircularProgressIndicator()),
    error: (e,_)=> Center(child: Text('Erreur: $e')),
  ));
} }
