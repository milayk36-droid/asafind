class ExternalSourceLink { final String name; final String url; final String description; final String category; const ExternalSourceLink({required this.name, required this.url, required this.description, required this.category}); }
class ExternalSources {
  static const links = [
    ExternalSourceLink(name: 'Google Jobs - Madagascar', url: 'https://www.google.com/search?q=emploi+Madagascar&ibp=htl;jobs', description: 'Recherche Google Jobs Madagascar (lien officiel).', category: 'Moteurs'),
    ExternalSourceLink(name: 'Emploi.mg', url: 'https://www.emploi.mg/offres-emploi', description: 'Recherche officielle Emploi.mg.', category: 'Madagascar'),
    ExternalSourceLink(name: 'ReliefWeb - Madagascar', url: 'https://reliefweb.int/jobs?search=Madagascar', description: 'Offres ONG / humanitaire - synchronise via API officielle.', category: 'ONG'),
    ExternalSourceLink(name: 'LinkedIn - Madagascar', url: 'https://www.linkedin.com/jobs/search/?location=Madagascar', description: 'Recherche officielle LinkedIn Madagascar. AsaFind ne copie pas LinkedIn, il ouvre le lien officiel.', category: 'Reseaux'),
    ExternalSourceLink(name: 'Facebook - Groupes Emploi Madagascar', url: 'https://www.facebook.com/search/groups/?q=emploi%20Madagascar', description: 'Groupes Facebook Emploi Madagascar. Les offres vues ici peuvent etre ajoutees manuellement dans AsaFind avec le lien original.', category: 'Reseaux'),
    ExternalSourceLink(name: 'Facebook - Stages Madagascar', url: 'https://www.facebook.com/search/groups/?q=stage%20Madagascar', description: 'Groupes Facebook Stages Madagascar.', category: 'Reseaux'),
    ExternalSourceLink(name: 'Indeed - Madagascar', url: 'https://mg.indeed.com/', description: 'Recherche officielle Indeed Madagascar.', category: 'Moteurs'),
    ExternalSourceLink(name: 'UN Jobs - Madagascar', url: 'https://jobs.un.org/', description: 'Offres ONU - a verifier, flux officiels si disponibles.', category: 'ONG'),
  ];
  static List<ExternalSourceLink> byCategory(String c) => links.where((e)=> e.category==c).toList();
  static String googleJobsUrl(String query) => 'https://www.google.com/search?q=${Uri.encodeComponent(query + " emploi Madagascar")}&ibp=htl;jobs';
  static String facebookSearchUrl(String query) => 'https://www.facebook.com/search/posts/?q=${Uri.encodeComponent(query + " emploi Madagascar")}';
  static String linkedInSearchUrl(String query) => 'https://www.linkedin.com/jobs/search/?keywords=${Uri.encodeComponent(query)}&location=Madagascar';
}
