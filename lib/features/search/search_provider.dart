import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/job.dart';
import '../../data/models/search_filter.dart';
import '../../data/repositories/job_repository.dart';
final searchFilterProvider = StateProvider<SearchFilter>((ref)=> const SearchFilter());
final searchHistoryProvider = StateProvider<List<String>>((ref)=> ['Flutter','Comptable','Stage']);
final searchResultsProvider = FutureProvider.autoDispose<({List<Job> jobs, int total, bool hasMore})>((ref) async {
  final f = ref.watch(searchFilterProvider);
  return JobRepository().searchAdvanced(f);
});
