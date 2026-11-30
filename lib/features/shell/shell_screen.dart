import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ShellScreen extends StatelessWidget {
  final Widget child;
  const ShellScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    int idx = 0;
    if (loc.startsWith('/search')) idx = 1;
    else if (loc.startsWith('/favorites')) idx = 2;
    else if (loc.startsWith('/alerts')) idx = 3;
    else if (loc.startsWith('/profile')) idx = 4;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: child,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/search'),
        backgroundColor: const Color(0xFFF97316),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              onPressed: () => context.go('/'),
              icon: Icon(Icons.home, color: idx == 0 ? const Color(0xFFF97316) : Colors.grey),
            ),
            IconButton(
              onPressed: () => context.go('/search'),
              icon: Icon(Icons.search, color: idx == 1 ? const Color(0xFFF97316) : Colors.grey),
            ),
            const SizedBox(width: 40),
            IconButton(
              onPressed: () => context.go('/alerts'),
              icon: Icon(Icons.notifications_outlined, color: idx == 3 ? const Color(0xFFF97316) : Colors.grey),
            ),
            IconButton(
              onPressed: () => context.go('/profile'),
              icon: Icon(Icons.person_outline, color: idx == 4 ? const Color(0xFFF97316) : Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
