class AppLocalizations {
  static const Map<String, Map<String,String>> values = {
    'fr': {'appName':'AsaFind','home':'Accueil','search':'Rechercher','favorites':'Favoris','alerts':'Alertes','profile':'Profil','welcome':'Bonjour','searchHint':'Métier, entreprise, mot-clé...','recent':'Offres récentes','remote':'Télétravail','internship':'Stages','apply':'Postuler sur le site original','addFavorite':'Ajouter aux favoris','login':'Connexion','register':'Inscription','forgot':'Mot de passe oublié','settings':'Paramètres','logout':'Déconnexion','noResults':'Aucun résultat','language':'Langue'},
    'en': {'appName':'AsaFind','home':'Home','search':'Search','favorites':'Favorites','alerts':'Alerts','profile':'Profile','welcome':'Hello','searchHint':'Job title, company, keyword...','recent':'Recent jobs','remote':'Remote work','internship':'Internships','apply':'Apply on original site','addFavorite':'Add to favorites','login':'Log in','register':'Sign up','forgot':'Forgot password','settings':'Settings','logout':'Log out','noResults':'No results','language':'Language'},
  };
  static String t(String lang, String key)=> values[lang]?[key] ?? values['fr']![key] ?? key;
}
