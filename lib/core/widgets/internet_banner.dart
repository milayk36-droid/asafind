import 'package:flutter/material.dart';
import '../services/app_config.dart';
class InternetBanner extends StatelessWidget { final bool isOnline; final VoidCallback onRetry; const InternetBanner({super.key, required this.isOnline, required this.onRetry});
  @override Widget build(BuildContext context){
    if (isOnline) return const SizedBox.shrink();
    return Container(width: double.infinity, color: Colors.red.shade700, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), child: Row(children:[
      const Icon(Icons.wifi_off, color: Colors.white, size: 20),
      const SizedBox(width: 8),
      const Expanded(child: Text(AppConfig.noInternetMessage, style: TextStyle(color: Colors.white, fontSize: 13))),
      TextButton(onPressed: onRetry, child: const Text('Actualiser', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
    ]));
  }
}
