import 'package:flutter/material.dart';
import 'package:mobile/core/constants/app_colors.dart';
import 'package:mobile/shared/widgets/custom_app_bar.dart';
import 'package:mobile/shared/widgets/dashboard_card.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/services/dashboard_state.dart';


class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Medical Reports', subtitle: 'Review your records and uploads'),
      body: const Padding(padding: EdgeInsets.fromLTRB(20, 12, 20, 28), child: _ReportsList()),
      floatingActionButton: FloatingActionButton.extended(onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final created = await showDialog<bool>(context: context, builder: (_) => const _AddReportDialog());
        if (created == true) {
          DashboardState.instance.notify();
          messenger.showSnackBar(const SnackBar(content: Text('Report created')));
        }
      }, icon: const Icon(Icons.upload_file_rounded), label: const Text('Upload')),
    );
  }
}

class _ReportsList extends StatefulWidget {
  const _ReportsList();

  @override
  State<_ReportsList> createState() => _ReportsListState();
}

class _ReportsListState extends State<_ReportsList> {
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
      final res = await ApiService.instance.listReports();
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
    if (_items.isEmpty) return Center(child: Text('No reports', style: Theme.of(context).textTheme.bodyLarge));

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final item = _items[index] as Map<String, dynamic>;
          return _ReportCard(name: item['report_title'] ?? '-', category: item['report_type'] ?? '-', date: item['report_date'] ?? '-');
        },
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemCount: _items.length,
      ),
    );
  }
}

class _AddReportDialog extends StatefulWidget {
  const _AddReportDialog();

  @override
  State<_AddReportDialog> createState() => _AddReportDialogState();
}

class _AddReportDialogState extends State<_AddReportDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtl = TextEditingController();
  final _typeCtl = TextEditingController();
  final _dateCtl = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Upload Report'),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(controller: _titleCtl, decoration: const InputDecoration(labelText: 'Title'), validator: (v) => (v == null || v.isEmpty) ? 'Required' : null),
              const SizedBox(height: 8),
              TextFormField(controller: _typeCtl, decoration: const InputDecoration(labelText: 'Type')),
              const SizedBox(height: 8),
              TextFormField(controller: _dateCtl, decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)')),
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
          await ApiService.instance.createReport({
            'report_title': _titleCtl.text,
            'report_type': _typeCtl.text,
            'report_date': _dateCtl.text,
            'description': null,
            'file_path': null,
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

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.name, required this.category, required this.date});

  final String name;
  final String category;
  final String date;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Row(
        children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.description_outlined, color: AppColors.primary)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)), Text('$category • $date', style: Theme.of(context).textTheme.bodyMedium)])),
          IconButton(onPressed: () {}, icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18)),
        ],
      ),
    );
  }
}
