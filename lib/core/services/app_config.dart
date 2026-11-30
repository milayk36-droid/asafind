// AsaFind Phase 13 - Mode 100% Internet / Offres reelles
// En PRODUCTION : REQUIRE_INTERNET = true, SHOW_DEMO_JOBS = false
// => Aucune fausse offre. Si pas d'internet ou pas de backend, l'app affiche un message clair au lieu d'inventer des offres.
class AppConfig {
  static const bool requireInternet = true;
  static const bool showDemoJobs = false; // NE JAMAIS mettre true en production
  static const String noInternetMessage = 'Connexion internet requise pour voir les offres reelles. Verifiez votre connexion puis appuyez sur Actualiser.';
  static const String noBackendMessage = 'Backend non configure. L\'administrateur doit configurer Supabase (voir docs).';
}
