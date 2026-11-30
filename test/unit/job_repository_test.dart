import 'package:flutter_test/flutter_test.dart';
import 'package:asafind/data/models/search_filter.dart';
import 'package:asafind/data/repositories/job_repository.dart';
void main(){
  test('recherche mock filtre par mot-cle', () async { final r = await JobRepository().searchAdvanced(const SearchFilter(query:'Flutter')); expect(r.jobs.isNotEmpty, true); expect(r.jobs.first.title.toLowerCase().contains('flutter'), true); });
  test('recherche mock filtre par ville', () async { final r = await JobRepository().searchAdvanced(const SearchFilter(location:'Antananarivo')); expect(r.jobs.every((j)=> j.location.toLowerCase().contains('antananarivo')), true); });
  test('recherche sans resultat retourne liste vide', () async { final r = await JobRepository().searchAdvanced(const SearchFilter(query:'zzzintrouvablezzz')); expect(r.jobs.isEmpty, true); expect(r.total, 0); });
}
