import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import 'category_badge.dart';
import '../../data/models/job.dart';
class JobCard extends StatelessWidget { final Job job; final VoidCallback? onTap; final VoidCallback? onFavorite; final bool isFavorite; const JobCard({super.key, required this.job, this.onTap, this.onFavorite, this.isFavorite=false});
  @override Widget build(BuildContext context)=> Card(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
    Row(children:[Expanded(child: CategoryBadge(label: job.category)), IconButton(icon: Icon(isFavorite? Icons.bookmark : Icons.bookmark_border, color: isFavorite? AppColors.action : AppColors.textSecondary), onPressed: onFavorite)]),
    const SizedBox(height: 10), Text(job.title, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 4), Text(job.company, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
    const SizedBox(height: 10), Wrap(spacing: 8, runSpacing: 6, children:[_chip(Icons.location_on_outlined, job.location), _chip(Icons.work_outline, job.employmentType), _chip(Icons.laptop, job.workMode)]),
    const SizedBox(height: 10), Row(children:[const Icon(Icons.source, size: 14, color: AppColors.textSecondary), const SizedBox(width: 4), Text('Source : ${job.source}', style: Theme.of(context).textTheme.bodySmall)]),
  ]))));
  Widget _chip(IconData i, String l)=> Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(100), border: Border.all(color: AppColors.border)), child: Row(mainAxisSize: MainAxisSize.min, children:[Icon(i, size: 14, color: AppColors.textSecondary), const SizedBox(width: 4), Text(l, style: const TextStyle(fontSize: 12))]));
}
