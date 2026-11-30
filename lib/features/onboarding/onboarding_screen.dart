import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
class OnboardingScreen extends StatefulWidget { const OnboardingScreen({super.key}); @override State<OnboardingScreen> createState()=>_S(); }
class _S extends State<OnboardingScreen> {
  int i=0;
  final pages=[
    ("Recherche d'emploi", "Trouvez des CDI, CDD, temps partiel a Madagascar.", Icons.work_outline),
    ("Stages", "Stages academiques, professionnels et de fin d'etudes.", Icons.school_outlined),
    ("Travail en ligne", "Teletravail, freelance et missions internationales.", Icons.laptop),
  ];
  @override Widget build(BuildContext context){
    final p=pages[i];
    return Scaffold(body: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(children:[
      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: ()=>context.go('/'), child: const Text('Passer'))),
      const Spacer(),
      Icon(p.$3, size:96, color: const Color(0xFF2563EB)),
      const SizedBox(height:24),
      Text(p.$1, style: Theme.of(context).textTheme.displayMedium, textAlign: TextAlign.center),
      const SizedBox(height:12),
      Text(p.$2, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
      const Spacer(),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (idx)=>Container(margin: const EdgeInsets.all(4), width: i==idx?24:8, height:8, decoration: BoxDecoration(color: i==idx? const Color(0xFF2563EB): Colors.grey[300], borderRadius: BorderRadius.circular(10))))),
      const SizedBox(height:24),
      ElevatedButton(onPressed: (){ if(i<2) setState(()=>i++); else context.go('/'); }, child: Text(i<2?'Suivant':'Commencer')),
    ]))));
  }
}
