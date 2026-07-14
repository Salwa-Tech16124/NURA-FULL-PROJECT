import 'package:flutter/material.dart';
import 'package:mobile/shared/widgets/dashboard_card.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/services/dashboard_state.dart';
import 'package:mobile/core/constants/app_colors.dart';

class DashboardSection extends StatefulWidget {
  const DashboardSection({super.key});

  @override
  State<DashboardSection> createState() => _DashboardSectionState();
}

class _DashboardSectionState extends State<DashboardSection> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _load();
    DashboardState.instance.addListener(_load);
  }

  @override
  void dispose() {
    DashboardState.instance.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.instance.getDashboard();
      setState(() => _data = res);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return DashboardCard(child: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return DashboardCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Health Summary', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Failed to load dashboard', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.red)),
            const SizedBox(height: 8),
            Text(_error!, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(children: [ElevatedButton(onPressed: _load, child: const Text('Retry'))]),
          ],
        ),
      );
    }

    if (_data == null) {
      return DashboardCard(child: Text('No dashboard available', style: Theme.of(context).textTheme.bodyLarge));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: DashboardCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Health Summary', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Row(children: [const Icon(Icons.favorite_rounded, color: AppColors.secondary), const SizedBox(width: 8), Text('Score: ${_data!['health_score']}', style: Theme.of(context).textTheme.bodyLarge)]),
          const SizedBox(height: 6),
          Row(children: [const Icon(Icons.medication_rounded, color: AppColors.primary), const SizedBox(width: 8), Text('Medicines today: ${_data!['today_medicines_count']}', style: Theme.of(context).textTheme.bodyLarge)]),
          const SizedBox(height: 6),
          Row(children: [const Icon(Icons.event_available_rounded, color: AppColors.primary), const SizedBox(width: 8), Text('Upcoming appointments: ${_data!['upcoming_appointments_count']}', style: Theme.of(context).textTheme.bodyLarge)]),
          const SizedBox(height: 8),
          Text(_data!['daily_health_tip'] ?? '', style: Theme.of(context).textTheme.bodyMedium),
        ]),
      ),
    );
  }
}
