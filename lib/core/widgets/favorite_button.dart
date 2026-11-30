import 'package:flutter/material.dart';
import '../../data/repositories/favorites_repository.dart';
class FavoriteButton extends StatefulWidget { final String jobId; const FavoriteButton({super.key, required this.jobId}); @override State<FavoriteButton> createState()=>_S(); }
class _S extends State<FavoriteButton> { bool fav=false; bool loading=true;
  @override void initState(){ super.initState(); FavoritesRepository().isFavorite(widget.jobId).then((v){ if(mounted) setState((){fav=v; loading=false;}); }); }
  @override Widget build(BuildContext context)=> IconButton(icon: Icon(fav? Icons.favorite : Icons.favorite_border, color: fav? Colors.red : null), onPressed: () async { await FavoritesRepository().toggle(widget.jobId); setState(()=>fav=!fav); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(fav? 'Ajoute aux favoris' : 'Retire des favoris'))); });
}
