import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/opportunity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/opportunity_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/skill_chip.dart';

const _categories = ['Software', 'Marketing', 'Design', 'Research', 'Business', 'Operations'];

class PostOpportunityScreen extends StatefulWidget {
  const PostOpportunityScreen({super.key});

  @override
  State<PostOpportunityScreen> createState() => _PostOpportunityScreenState();
}

class _PostOpportunityScreenState extends State<PostOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  final _durationController = TextEditingController(text: '3 Months');
  final _slotsController = TextEditingController(text: '1');
  final _skillController = TextEditingController();
  final List<String> _skills = [];
  String _category = _categories.first;
  WorkMode _workMode = WorkMode.remote;
  bool _isPaid = true;
  bool _posting = false;

  void _addSkill() {
    final v = _skillController.text.trim();
    if (v.isEmpty || _skills.contains(v)) return;
    setState(() {
      _skills.add(v);
      _skillController.clear();
    });
  }

  Future<void> _post() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = context.read<AppAuthProvider>().profile!;
    final opportunityProvider = context.read<OpportunityProvider>();
    final startupId = profile.startupId ?? profile.uid;
    setState(() => _posting = true);
    try {
      final startup = await FirestoreService().fetchStartup(startupId);
      final opportunity = Opportunity(
        id: '',
        startupId: startupId,
        startupName: profile.name,
        startupVerified: startup?.isVerified ?? false,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        category: _category,
        skillsNeeded: _skills,
        workMode: _workMode,
        location: _locationController.text.trim(),
        duration: _durationController.text.trim(),
        isPaid: _isPaid,
        slotsAvailable: int.tryParse(_slotsController.text) ?? 1,
      );
      await opportunityProvider.createOpportunity(opportunity);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opportunity posted!')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post an Opportunity')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'Role title, e.g. Junior Web Developer'),
              validator: (v) => v == null || v.isEmpty ? 'Enter a title' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descController,
              maxLines: 5,
              decoration: const InputDecoration(hintText: 'Describe the role, responsibilities, and impact...'),
              validator: (v) => v == null || v.isEmpty ? 'Enter a description' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(hintText: 'Location, e.g. Kigali, Rwanda'),
              validator: (v) => v == null || v.isEmpty ? 'Enter a location' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(controller: _durationController, decoration: const InputDecoration(hintText: 'Duration')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _slotsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Slots'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SegmentedButton<WorkMode>(
              segments: const [
                ButtonSegment(value: WorkMode.remote, label: Text('Remote')),
                ButtonSegment(value: WorkMode.hybrid, label: Text('Hybrid')),
                ButtonSegment(value: WorkMode.onsite, label: Text('On-site')),
              ],
              selected: {_workMode},
              onSelectionChanged: (s) => setState(() => _workMode = s.first),
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              value: _isPaid,
              onChanged: (v) => setState(() => _isPaid = v),
              title: const Text('Paid stipend'),
              activeColor: AppColors.red,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: _skills.map((s) => SkillChip(label: s, onDeleted: () => setState(() => _skills.remove(s)))).toList()),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _skillController,
                    decoration: const InputDecoration(hintText: 'Add a required skill'),
                    onSubmitted: (_) => _addSkill(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _addSkill, icon: const Icon(Icons.add), style: IconButton.styleFrom(backgroundColor: AppColors.navy)),
              ],
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _posting ? null : _post,
              child: _posting
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Post Opportunity'),
            ),
          ],
        ),
      ),
    );
  }
}
