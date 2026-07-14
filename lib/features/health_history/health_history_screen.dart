import 'package:flutter/material.dart';
import 'package:mobile/core/constants/app_colors.dart';
import 'package:mobile/shared/widgets/custom_app_bar.dart';
import 'package:mobile/shared/widgets/dashboard_card.dart';
import 'package:mobile/shared/widgets/empty_state_widget.dart';
import 'package:mobile/services/api_service.dart';


class HealthHistoryScreen extends StatelessWidget {
  const HealthHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Health History', subtitle: 'Your wellness timeline'),
      body: const Padding(padding: EdgeInsets.fromLTRB(20, 12, 20, 28), child: _HistoryList()),
      floatingActionButton: FloatingActionButton.extended(onPressed: () {}, icon: const Icon(Icons.note_alt_rounded), label: const Text('Add note')),
    );
  }
}

class _HistoryList extends StatefulWidget {
  const _HistoryList();

  @override
  State<_HistoryList> createState() => _HistoryListState();
}

class _HistoryListState extends State<_HistoryList> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];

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
      final reports = await ApiService.instance.listReports();
      final appointments = await ApiService.instance.listAppointments();
      final medicines = await ApiService.instance.listMedicines();

      final combined = <Map<String, dynamic>>[];
      for (final r in reports) {
        combined.add({'type': 'report', 'title': r['report_title'] ?? 'Report', 'date': r['report_date'] ?? r['created_at']});
      }
      for (final a in appointments) {
        combined.add({'type': 'appointment', 'title': a['doctor_name'] ?? 'Appointment', 'date': a['appointment_date'] ?? a['created_at']});
      }
      for (final m in medicines) {
        combined.add({'type': 'medicine', 'title': m['medicine_name'] ?? 'Medicine', 'date': m['start_date'] ?? m['created_at']});
      }

      combined.sort((a, b) => (b['date'] ?? '').toString().compareTo((a['date'] ?? '').toString()));
      setState(() => _items = combined);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Column(children: [Text('Error: $_error'), ElevatedButton(onPressed: _load, child: const Text('Retry'))]);
    if (_items.isEmpty) return EmptyStateWidget(icon: Icons.timeline_rounded, title: 'Your history is ready', description: 'Track checkups, trends, and saved notes in one place.');

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final item = _items[index];
          return DashboardCard(child: _HistoryItem(title: item['title'] ?? '-', date: item['date'] ?? '-'));
        },
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemCount: _items.length,
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({required this.title, required this.date});

  final String title;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.article_outlined, color: AppColors.primary)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)), Text(date, style: Theme.of(context).textTheme.bodyMedium)])),
      ],
    );
  }
}
