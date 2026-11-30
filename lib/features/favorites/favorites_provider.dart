import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/job.dart';
import '../../data/repositories/favorites_repository.dart';
import '../../data/repositories/job_repository.dart';
final favoritesRepoProvider = Provider((ref)=> FavoritesRepository());
final favoriteIdsProvider = FutureProvider<List<String>>((ref)=> ref.watch(favoritesRepoProvider).listIds());
final favoritesProvider = FutureProvider<List<Job>>((ref) async {
  final ids = await ref.watch(favoriteIdsProvider.future);
  if (ids.isEmpty) return [];
  final all = await JobRepository().search();
  return all.where((j)=> ids.contains(j.id)).toList();
});
