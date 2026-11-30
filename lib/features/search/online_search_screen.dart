import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/widgets/internet_banner.dart';
import 'search_screen.dart';
class OnlineSearchScreen extends StatefulWidget { const OnlineSearchScreen({super.key}); @override State<OnlineSearchScreen> createState()=>_S(); }
class _S extends State<OnlineSearchScreen> { bool online = true;
  @override void initState(){ super.initState(); _check(); Connectivity().onConnectivityChanged.listen((r){ setState(()=> online = r.isNotEmpty && !r.contains(ConnectivityResult.none)); }); }
  Future<void> _check() async { final r = await Connectivity().checkConnectivity(); setState(()=> online = r.isNotEmpty && !r.contains(ConnectivityResult.none)); }
  @override Widget build(BuildContext context)=> Scaffold(body: Column(children:[ InternetBanner(isOnline: online, onRetry: _check), const Expanded(child: SearchScreen()) ]));
}
