import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
class CategoryBadge extends StatelessWidget { final String label; const CategoryBadge({super.key, required this.label}); @override Widget build(BuildContext context){ final c = AppColors.categoryColors[label] ?? AppColors.primary; return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(100)), child: Text(label, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600))); } }
