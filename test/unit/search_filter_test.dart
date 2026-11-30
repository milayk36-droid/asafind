import 'package:flutter_test/flutter_test.dart';
import 'package:asafind/data/models/search_filter.dart';
void main(){
  test('copyWith conserve les autres champs', (){ const f = SearchFilter(query:'Flutter', location:'Antananarivo'); final g = f.copyWith(page:2); expect(g.query,'Flutter'); expect(g.location,'Antananarivo'); expect(g.page,2); });
  test('toJson contient les cles attendues', (){ const f = SearchFilter(query:'Comptable', employmentType:'CDI'); final j = f.toJson(); expect(j['query'],'Comptable'); expect(j['employment_type'],'CDI'); expect(j['page'],1); });
  test('isEmpty detecte filtre vide', (){ expect(const SearchFilter().isEmpty, true); expect(const SearchFilter(query:'x').isEmpty, false); });
}
