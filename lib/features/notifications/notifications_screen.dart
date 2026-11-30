import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/notifications_repository.dart';
import '../../core/widgets/asa_empty_state.dart';
final notificationsProvider = FutureProvider((ref)=> NotificationsRepository().list());
class NotificationsScreen extends ConsumerWidget { const NotificationsScreen({super.key}); @override Widget build(BuildContext context, WidgetRef ref){
  final notifs = ref.watch(notificationsProvider);
  return Scaffold(appBar: AppBar(title: const Text('Notifications'), actions:[TextButton(onPressed: () async { await NotificationsRepository().markAllRead(); ref.invalidate(notificationsProvider); }, child: const Text('Tout lu'))]), body: notifs.when(
    data: (list)=> list.isEmpty ? const AsaEmptyState(icon: Icons.notifications_none, title: 'Aucune notification', subtitle: 'Enregistrez une recherche avec alertes pour recevoir les nouvelles offres.') : ListView(children: list.map((n)=> ListTile(leading: CircleAvatar(backgroundColor: n.isRead ? Colors.grey.shade200 : Colors.amber, child: Icon(n.isRead ? Icons.notifications_none : Icons.notifications, color: Colors.white)), title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)), subtitle: Text(n.message), trailing: Text('${n.createdAt.day}/${n.createdAt.month}', style: const TextStyle(color: Colors.grey, fontSize: 12)), onTap: () async { await NotificationsRepository().markRead(n.id); ref.invalidate(notificationsProvider); if (n.jobId!=null && context.mounted) context.go('/job/${n.jobId}'); })).toList()),
    loading: ()=> const Center(child: CircularProgressIndicator()),
    error: (e,_)=> Center(child: Text('Erreur: $e')),
  ));
} }
