import 'package:flutter/material.dart';
import 'package:mobile/config/routes/app_routes.dart';
import 'package:mobile/core/constants/app_colors.dart';
import 'package:mobile/features/ai_chat/ai_chat_screen.dart';
import 'package:mobile/features/appointments/appointments_screen.dart';
import 'package:mobile/features/emergency/emergency_screen.dart';
import 'package:mobile/features/health_history/health_history_screen.dart';
import 'package:mobile/features/medicine/medicine_screen.dart';
import 'package:mobile/features/reports/reports_screen.dart';
import 'package:mobile/services/auth_service.dart';
import 'package:mobile/shared/widgets/dashboard_card.dart';
import 'package:mobile/features/home/presentation/dashboard_section.dart';
import 'package:mobile/shared/widgets/feature_card.dart';
import 'package:mobile/shared/widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService.instance.clearToken();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final featureCards = [
      _FeatureRoute(icon: Icons.chat_bubble_outline_rounded, title: 'AI Chat', subtitle: 'Talk with your health assistant', screen: const AiChatScreen()),
      _FeatureRoute(icon: Icons.medication_rounded, title: 'Medicine Reminder', subtitle: 'Stay on top of your meds', screen: const MedicineScreen()),
      _FeatureRoute(icon: Icons.event_note_rounded, title: 'Appointments', subtitle: 'Track your care schedule', screen: const AppointmentsScreen()),
      _FeatureRoute(icon: Icons.description_outlined, title: 'Medical Reports', subtitle: 'Review your health records', screen: const ReportsScreen()),
      _FeatureRoute(icon: Icons.emergency_rounded, title: 'Emergency SOS', subtitle: 'Quick support when needed', screen: const EmergencyScreen()),
      _FeatureRoute(icon: Icons.history_rounded, title: 'Health History', subtitle: 'Review wellness progress', screen: const HealthHistoryScreen()),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('NURA'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [IconButton(onPressed: () => _logout(context), icon: const Icon(Icons.logout_rounded))],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
          children: [
            Text('Hello, Amina 👋', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('Your wellness dashboard is ready for today.', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 18),
            const DashboardSection(),
            const SizedBox(height: 18),
            const SectionHeader(title: 'Quick Actions', subtitle: 'Jump into your care tools'),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: featureCards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 1.0),
              itemBuilder: (context, index) {
                final card = featureCards[index];
                return FeatureCard(icon: card.icon, title: card.title, subtitle: card.subtitle, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => card.screen)));
              },
            ),
            const SizedBox(height: 18),
            DashboardCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Upcoming Appointment', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)), const SizedBox(height: 8), Text('Cardiology review with Dr. Amina Yusuf', style: Theme.of(context).textTheme.bodyLarge), const SizedBox(height: 8), Text('Tue, 18 Jul • 09:30', style: Theme.of(context).textTheme.bodyMedium)]),
            ),
            const SizedBox(height: 16),
            DashboardCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Today’s Medicines', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)), const SizedBox(height: 8), Text('• Vitamin D3 • 08:00', style: Theme.of(context).textTheme.bodyLarge), const SizedBox(height: 4), Text('• Blood pressure tablet • 13:00', style: Theme.of(context).textTheme.bodyLarge)]),
            ),
            const SizedBox(height: 16),
            DashboardCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Daily Health Tip', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)), const SizedBox(height: 8), Text('A short walk and a glass of water can make a big difference today.', style: Theme.of(context).textTheme.bodyLarge)]),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureRoute {
  const _FeatureRoute({required this.icon, required this.title, required this.subtitle, required this.screen});

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget screen;
}
