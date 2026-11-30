import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
class ShellScreen extends StatelessWidget { final Widget child; const ShellScreen({super.key, required this.child});
  @override Widget build(BuildContext context){
    final loc = GoRouterState.of(context).uri.toString();
    int idx = 0; if(loc.startsWith('/search')) idx=1; else if(loc.startsWith('/favorites')) idx=2; else if(loc.startsWith('/alerts')) idx=3; else if(loc.startsWith('/profile')) idx=4;
    return Scaffold(body: child, bottomNavigationBar: NavigationBar(selectedIndex: idx, onDestinationSelected: (i){ const routes=['/','/search','/favorites','/alerts','/profile']; context.go(routes[i]); }, destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'), NavigationDestination(icon: Icon(Icons.search), label: 'Rechercher'), NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'Favoris'), NavigationDestination(icon: Icon(Icons.notifications_outlined), selectedIcon: Icon(Icons.notifications), label: 'Alertes'), NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil')]));
  }
}
