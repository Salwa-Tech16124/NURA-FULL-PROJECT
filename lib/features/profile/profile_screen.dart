import 'package:flutter/material.dart';
import 'package:mobile/config/routes/app_routes.dart';
import 'package:mobile/core/constants/app_colors.dart';
import 'package:mobile/services/auth_service.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/shared/widgets/custom_app_bar.dart';
import 'package:mobile/shared/widgets/dashboard_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.instance.getProfile();
      setState(() => _profile = res);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout(BuildContext context) async {
    await AuthService.instance.clearToken();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Profile', subtitle: 'Manage your account'),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 28), children: [
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_error != null)
          Column(children: [Text('Error: $_error'), ElevatedButton(onPressed: _load, child: const Text('Retry'))])
        else if (_profile == null)
          Center(child: Text('No profile found', style: Theme.of(context).textTheme.bodyLarge))
        else ...[
          DashboardCard(
            child: Column(children: [
              const CircleAvatar(radius: 38, backgroundColor: AppColors.primary, child: Icon(Icons.person_rounded, size: 36, color: Colors.white)),
              const SizedBox(height: 12),
              Text(_profile!['full_name'] ?? '-', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(_profile!['email'] ?? '-', style: Theme.of(context).textTheme.bodyMedium),
            ]),
          ),
          const SizedBox(height: 16),
          _SettingTile(title: 'Notifications', subtitle: 'Stay updated about reminders', icon: Icons.notifications_none_rounded),
          const SizedBox(height: 10),
          _SettingTile(title: 'Privacy', subtitle: 'Control shared information', icon: Icons.lock_outline_rounded),
          const SizedBox(height: 10),
          _SettingTile(title: 'Preferences', subtitle: 'Customize your experience', icon: Icons.tune_rounded),
          const SizedBox(height: 20),
          FilledButton.icon(onPressed: () => _logout(context), icon: const Icon(Icons.logout_rounded), label: const Text('Logout'), style: FilledButton.styleFrom(backgroundColor: AppColors.primary)),
        ],
      ]),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.title, required this.subtitle, required this.icon});

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Row(
        children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: AppColors.primary)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)), Text(subtitle, style: Theme.of(context).textTheme.bodyMedium)])),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
