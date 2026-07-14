import 'package:flutter/material.dart';
import 'package:mobile/core/constants/app_colors.dart';
import 'package:mobile/shared/widgets/custom_app_bar.dart';
import 'package:mobile/shared/widgets/dashboard_card.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/services/dashboard_state.dart';


class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Appointments', subtitle: 'Plan your appointments with ease'),
      body: const Padding(padding: EdgeInsets.fromLTRB(20, 12, 20, 28), child: _AppointmentsList()),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final created = await showDialog<bool>(context: context, builder: (_) => const _AddAppointmentDialog());
          if (created == true) {
            DashboardState.instance.notify();
            messenger.showSnackBar(const SnackBar(content: Text('Appointment created')));
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Book appointment'),
      ),
    );
  }
}

class _AppointmentsList extends StatefulWidget {
  const _AppointmentsList();

  @override
  State<_AppointmentsList> createState() => _AppointmentsListState();
}

class _AppointmentsListState extends State<_AppointmentsList> {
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
      final res = await ApiService.instance.listAppointments();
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
    if (_items.isEmpty) return Center(child: Text('No appointments', style: Theme.of(context).textTheme.bodyLarge));

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final item = _items[index] as Map<String, dynamic>;
          return _DoctorCard(name: item['doctor_name'] ?? '-', specialty: item['specialization'] ?? '-', time: item['appointment_time'] ?? '-');
        },
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemCount: _items.length,
      ),
    );
  }
}

class _AddAppointmentDialog extends StatefulWidget {
  const _AddAppointmentDialog();

  @override
  State<_AddAppointmentDialog> createState() => _AddAppointmentDialogState();
}

class _AddAppointmentDialogState extends State<_AddAppointmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _doctorCtl = TextEditingController();
  final _specCtl = TextEditingController();
  final _hospitalCtl = TextEditingController();
  final _dateCtl = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
  final _timeCtl = TextEditingController(text: '09:00');
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Book Appointment'),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(controller: _doctorCtl, decoration: const InputDecoration(labelText: 'Doctor name'), validator: (v) => (v == null || v.isEmpty) ? 'Required' : null),
              const SizedBox(height: 8),
              TextFormField(controller: _specCtl, decoration: const InputDecoration(labelText: 'Specialization')),
              const SizedBox(height: 8),
              TextFormField(controller: _hospitalCtl, decoration: const InputDecoration(labelText: 'Hospital')),
              const SizedBox(height: 8),
              TextFormField(controller: _dateCtl, decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)')),
              const SizedBox(height: 8),
              TextFormField(controller: _timeCtl, decoration: const InputDecoration(labelText: 'Time (HH:MM)')),
            ]),
          ),
        ),
      ),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), ElevatedButton(onPressed: _loading ? null : () async {
        if (!_formKey.currentState!.validate()) return;
        final navigator = Navigator.of(context);
        final messenger = ScaffoldMessenger.of(context);
        setState(() => _loading = true);
        try {
          await ApiService.instance.createAppointment({
            'doctor_name': _doctorCtl.text,
            'specialization': _specCtl.text,
            'hospital': _hospitalCtl.text,
            'appointment_date': _dateCtl.text,
            'appointment_time': _timeCtl.text,
            'status': 'scheduled',
          });
          if (!mounted) return;
          navigator.pop(true);
        } catch (e) {
          setState(() => _loading = false);
          if (!mounted) return;
          messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
        }
      }, child: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Create'))],
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({required this.name, required this.specialty, required this.time});

  final String name;
  final String specialty;
  final String time;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Row(
        children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.person_rounded, color: AppColors.primary)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)), Text(specialty, style: Theme.of(context).textTheme.bodyMedium)])),
          Text(time, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
