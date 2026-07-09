import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/startup.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../main_shell.dart';

/// Lets a startup account fill in the fields (sector, location, about,
/// website) that post_opportunity_screen and the Discover feed display,
/// but which sign-up only leaves blank. Verification status is shown
/// read-only here — it's flipped by an admin from AdminDashboardScreen,
/// not by the startup itself.
///
/// With [firstRun] true, this doubles as the "Set up your startup"
/// step shown right after startup signup: no back button, sector/
/// location are required, and Save lands in MainShell instead of
/// popping back to a previous screen.
class EditStartupProfileScreen extends StatefulWidget {
  final bool firstRun;
  const EditStartupProfileScreen({super.key, this.firstRun = false});

  @override
  State<EditStartupProfileScreen> createState() => _EditStartupProfileScreenState();
}

class _EditStartupProfileScreenState extends State<EditStartupProfileScreen> {
  final _firestoreService = FirestoreService();

  late final String _startupId;
  late TextEditingController _nameController;
  final _sectorController = TextEditingController();
  final _locationController = TextEditingController();
  final _websiteController = TextEditingController();
  final _descController = TextEditingController();

  Startup? _startup;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppAuthProvider>().profile!;
    _startupId = profile.startupId ?? profile.uid;
    _nameController = TextEditingController(text: profile.name);
    _load();
  }

  Future<void> _load() async {
    final startup = await _firestoreService.fetchStartup(_startupId);
    if (startup != null) {
      _sectorController.text = startup.sector;
      _locationController.text = startup.location;
      _websiteController.text = startup.website ?? '';
      _descController.text = startup.description;
    }
    if (mounted) {
      setState(() {
        _startup = startup;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (widget.firstRun && (name.isEmpty || _sectorController.text.trim().isEmpty || _locationController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fill in name, sector, and location to continue')));
      return;
    }
    setState(() => _saving = true);
    try {
      await _firestoreService.updateStartup(_startupId, {
        'name': name,
        'sector': _sectorController.text.trim(),
        'location': _locationController.text.trim(),
        'website': _websiteController.text.trim().isEmpty ? null : _websiteController.text.trim(),
        'description': _descController.text.trim(),
      });
      // users/{uid}.name is what opportunities actually read as startupName,
      // so keep the two in sync when the startup renames itself.
      await _firestoreService.updateUserProfile(_startupId, {'name': name});
      if (!mounted) return;
      if (widget.firstRun) {
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const MainShell()), (route) => false);
      } else {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.firstRun,
        title: Text(widget.firstRun ? 'Set Up Your Startup' : 'Startup Profile'),
        actions: [
          TextButton(
            onPressed: _saving || _loading ? null : _save,
            child: _saving
                ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(widget.firstRun ? 'Continue' : 'Save'),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (widget.firstRun) ...[
                  Text('One last step before you post roles', style: AppTextStyles.body(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                ],
                _VerificationBadge(status: _startup?.status ?? VerificationStatus.pending),
                const SizedBox(height: 20),
                Text('Startup name', style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                TextField(controller: _nameController, decoration: const InputDecoration(hintText: 'Your startup name')),
                const SizedBox(height: 16),
                Text('Sector', style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                TextField(controller: _sectorController, decoration: const InputDecoration(hintText: 'e.g. Fintech, Robotics, EdTech')),
                const SizedBox(height: 16),
                Text('Location', style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                TextField(controller: _locationController, decoration: const InputDecoration(hintText: 'e.g. Kigali, Rwanda')),
                const SizedBox(height: 16),
                Text('Website', style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                TextField(controller: _websiteController, decoration: const InputDecoration(hintText: 'https://...')),
                const SizedBox(height: 16),
                Text('About', style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                TextField(
                  controller: _descController,
                  maxLines: 4,
                  decoration: const InputDecoration(hintText: 'What does your startup do?'),
                ),
                const SizedBox(height: 32),
              ],
            ),
    );
  }
}

class _VerificationBadge extends StatelessWidget {
  final VerificationStatus status;
  const _VerificationBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      VerificationStatus.verified => ('Verified startup', AppColors.success, Icons.verified),
      VerificationStatus.rejected => ('Verification rejected', AppColors.danger, Icons.cancel),
      VerificationStatus.pending => ('Verification pending', AppColors.warning, Icons.schedule),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: color))),
        ],
      ),
    );
  }
}
