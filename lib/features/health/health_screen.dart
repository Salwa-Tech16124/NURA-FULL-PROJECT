import 'package:flutter/material.dart';
import 'package:mobile/core/constants/app_colors.dart';
import 'package:mobile/shared/widgets/custom_app_bar.dart';
import 'package:mobile/shared/widgets/dashboard_card.dart';
import 'package:mobile/shared/widgets/section_header.dart';

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Health Overview', subtitle: 'Stay on top of your wellness'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          DashboardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.favorite_rounded, color: AppColors.secondary),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Today’s wellness score', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                  ],
                ),
                const SizedBox(height: 14),
                Text('92%', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, color: AppColors.secondary)),
                const SizedBox(height: 6),
                Text('Balanced hydration, movement, and sleep trends.', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Daily activity', subtitle: 'Your health habits at a glance'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatChip(icon: Icons.water_drop_rounded, value: '2.1L', label: 'Water'),
              _StatChip(icon: Icons.directions_walk_rounded, value: '8.4k', label: 'Steps'),
              _StatChip(icon: Icons.bedtime_rounded, value: '7.5h', label: 'Sleep'),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Wellness notes', subtitle: 'Keep your routine consistent'),
          const SizedBox(height: 12),
          DashboardCard(
            child: Column(
              children: [
                _NoteRow(title: 'Hydration', subtitle: 'Drink a glass before lunch', icon: Icons.water_drop_rounded),
                const SizedBox(height: 12),
                _NoteRow(title: 'Movement', subtitle: '10-minute walk after dinner', icon: Icons.directions_walk_rounded),
                const SizedBox(height: 12),
                _NoteRow(title: 'Recovery', subtitle: 'Deep breathing before bed', icon: Icons.self_improvement_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border.withValues(alpha: 0.28))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)), Text(label, style: Theme.of(context).textTheme.bodyMedium)]),
        ],
      ),
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.title, required this.subtitle, required this.icon});

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: AppColors.primary)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)), Text(subtitle, style: Theme.of(context).textTheme.bodyMedium)])),
      ],
    );
  }
}
