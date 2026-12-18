import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/visit.dart';
import '../../providers/visit_provider.dart';
import '../../theme/app_theme.dart';

class LogVisitScreen extends StatefulWidget {
  const LogVisitScreen({super.key});
  @override
  State<LogVisitScreen> createState() => _LogVisitScreenState();
}

class _LogVisitScreenState extends State<LogVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopController = TextEditingController();
  final _noteController = TextEditingController();
  VisitOutcome? _outcome;
  bool _saving = false;

  @override
  void dispose() { _shopController.dispose(); _noteController.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_outcome == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose a visit outcome.'))); return; }
    setState(() => _saving = true);
    try {
      await context.read<VisitProvider>().addVisit(shopName: _shopController.text, outcome: _outcome!, note: _noteController.text);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) { setState(() => _saving = false); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save this visit. Please try again.'))); }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)), title: const Text("TODAY'S VISITS", style: TextStyle(fontSize: 12, letterSpacing: 1.1, fontWeight: FontWeight.w700))),
        body: SafeArea(child: Form(key: _formKey, child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
          const Text('Log a visit', style: TextStyle(fontSize: 30, letterSpacing: -.7, fontWeight: FontWeight.w700, color: AppTheme.slate)),
          const SizedBox(height: 6),
          const Text('Capture the details of your shop visit.', style: TextStyle(color: AppTheme.muted, fontSize: 14)),
          const SizedBox(height: 28),
          const _FieldLabel('Shop name', required: true),
          const SizedBox(height: 9),
          TextFormField(controller: _shopController, textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.next, decoration: const InputDecoration(hintText: 'Enter shop name'), validator: (value) => (value == null || value.trim().isEmpty) ? 'Shop name is required' : null),
          const SizedBox(height: 24),
          const _FieldLabel('Visit outcome', required: true),
          const SizedBox(height: 10),
          Wrap(spacing: 9, runSpacing: 9, children: VisitOutcome.values.map((outcome) => ChoiceChip(
            label: Text(outcome.label), selected: _outcome == outcome,
            onSelected: (_) => setState(() => _outcome = outcome),
            selectedColor: AppTheme.slate,
            labelStyle: TextStyle(color: _outcome == outcome ? Colors.white : AppTheme.slate, fontWeight: FontWeight.w500, fontSize: 13),
            side: BorderSide(color: _outcome == outcome ? AppTheme.slate : const Color(0xFFD8DEE6)),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          )).toList()),
          const SizedBox(height: 24),
          const _FieldLabel('Visit notes'),
          const SizedBox(height: 9),
          TextFormField(controller: _noteController, maxLines: 5, minLines: 4, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(hintText: 'Add relevant details about this visit...', alignLabelWithHint: true)),
          const SizedBox(height: 8),
          const Text('Optional · Keep it brief and useful.', style: TextStyle(fontSize: 12, color: AppTheme.muted)),
          const SizedBox(height: 28),
          SizedBox(height: 54, child: FilledButton(onPressed: _saving ? null : _save, style: FilledButton.styleFrom(backgroundColor: AppTheme.slate, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: _saving ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save visit', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)))),
          const SizedBox(height: 12),
          const Center(child: Text('Your visit will be saved on this device.', style: TextStyle(fontSize: 12, color: AppTheme.muted))),
        ]))),
      );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {this.required = false});
  final String label; final bool required;
  @override
  Widget build(BuildContext context) => Row(children: [Text(label, style: const TextStyle(color: AppTheme.slate, fontSize: 14, fontWeight: FontWeight.w600)), if (required) const Text(' *', style: TextStyle(color: AppTheme.red, fontWeight: FontWeight.w700))]);
}
