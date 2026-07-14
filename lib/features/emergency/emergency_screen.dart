import 'package:flutter/material.dart';
import 'package:mobile/core/constants/app_colors.dart';
import 'package:mobile/shared/widgets/custom_app_bar.dart';
import 'package:mobile/shared/widgets/dashboard_card.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Emergency SOS', subtitle: 'Quick help when you need it'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          DashboardCard(
            child: Column(
              children: [
                const Icon(Icons.emergency_rounded, color: AppColors.secondary, size: 50),
                const SizedBox(height: 12),
                Text('Tap to alert your emergency contacts', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('This is a placeholder flow for the UI; it does not send a real alert yet.', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.warning_amber_rounded),
                    label: const Text('Send SOS'),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.secondary, minimumSize: const Size.fromHeight(52)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(title: 'Emergency contacts', items: ['Dr. Amina Yusuf', 'Family Care Line']),
          const SizedBox(height: 12),
          _SectionCard(title: 'Nearby hospital', items: ['NURA Medical Center • 8 min away', 'City General • 14 min away']),
          const SizedBox(height: 12),
          DashboardCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Emergency instructions', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)), const SizedBox(height: 8), Text('Stay calm, call emergency services if needed, and share your location with your contacts.', style: Theme.of(context).textTheme.bodyMedium)]),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)), const SizedBox(height: 10), ...items.map((item) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [const Icon(Icons.chevron_right_rounded, color: AppColors.primary), const SizedBox(width: 6), Expanded(child: Text(item, style: Theme.of(context).textTheme.bodyMedium))])))]),
    );
  }
}
