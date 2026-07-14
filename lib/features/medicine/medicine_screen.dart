import 'package:flutter/material.dart';
import 'package:mobile/core/constants/app_colors.dart';
import 'package:mobile/shared/widgets/custom_app_bar.dart';
import 'package:mobile/shared/widgets/dashboard_card.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/services/dashboard_state.dart';

class MedicineScreen extends StatelessWidget {
  const MedicineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Medicine Reminder', subtitle: 'Stay consistent with your plan'),
      body: const Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: _MedicineList(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // Open add medicine dialog and refresh via returned value
          final messenger = ScaffoldMessenger.of(context);
          final created = await showDialog<bool>(context: context, builder: (_) => const _AddMedicineDialog());
          if (created == true) {
            DashboardState.instance.notify();
            messenger.showSnackBar(const SnackBar(content: Text('Medicine added')));
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add medicine'),
      ),
    );
  }
}

class _MedicineList extends StatefulWidget {
  const _MedicineList();

  @override
  State<_MedicineList> createState() => _MedicineListState();
}

class _MedicineListState extends State<_MedicineList> {
  bool _loading = true;
  String? _error;
  List<dynamic> _items = [];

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
      final res = await ApiService.instance.listMedicines();
      setState(() => _items = res);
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
    if (_items.isEmpty) return Center(child: Text('No medicines found', style: Theme.of(context).textTheme.bodyLarge));

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final item = _items[index] as Map<String, dynamic>;
          return _MedicineCard(time: item['reminder_time'] ?? '--:--', name: item['medicine_name'] ?? '-', dosage: item['dosage'] ?? '-', status: item['status'] ?? '-');
        },
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemCount: _items.length,
      ),
    );
  }
}

class _AddMedicineDialog extends StatefulWidget {
  const _AddMedicineDialog();

  @override
  State<_AddMedicineDialog> createState() => _AddMedicineDialogState();
}

class _AddMedicineDialogState extends State<_AddMedicineDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtl = TextEditingController();
  final _dosageCtl = TextEditingController();
  final _frequencyCtl = TextEditingController(text: 'daily');
  final _reminderCtl = TextEditingController(text: '08:00');
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Medicine'),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(controller: _nameCtl, decoration: const InputDecoration(labelText: 'Name'), validator: (v) => (v == null || v.isEmpty) ? 'Required' : null),
              const SizedBox(height: 8),
              TextFormField(controller: _dosageCtl, decoration: const InputDecoration(labelText: 'Dosage'), validator: (v) => (v == null || v.isEmpty) ? 'Required' : null),
              const SizedBox(height: 8),
              TextFormField(controller: _frequencyCtl, decoration: const InputDecoration(labelText: 'Frequency')),
              const SizedBox(height: 8),
              TextFormField(controller: _reminderCtl, decoration: const InputDecoration(labelText: 'Reminder time (HH:MM)')),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _loading
                ? null
                : () async {
                    if (!_formKey.currentState!.validate()) return;
                    final navigator = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);
                    setState(() => _loading = true);
                    try {
                      await ApiService.instance.createMedicine({
                        'medicine_name': _nameCtl.text,
                        'dosage': _dosageCtl.text,
                        'frequency': _frequencyCtl.text,
                        'reminder_time': _reminderCtl.text,
                        'start_date': DateTime.now().toIso8601String().split('T').first,
                        'end_date': DateTime.now().add(const Duration(days: 7)).toIso8601String().split('T').first,
                        'notes': null,
                        'status': 'scheduled',
                      });
                      if (!mounted) return;
                      navigator.pop(true);
                    } catch (e) {
                      setState(() => _loading = false);
                      if (!mounted) return;
                      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
                    }
                  },
          child: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Create'),
        ),
      ],
    );
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.time, required this.name, required this.dosage, required this.status});

  final String time;
  final String name;
  final String dosage;
  final String status;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.medication_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text(dosage, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(time, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Chip(
                label: Text(status),
                backgroundColor: AppColors.surfaceVariant.withValues(alpha: 0.8),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
