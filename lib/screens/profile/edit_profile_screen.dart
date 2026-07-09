import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/skill_chip.dart';

/// This screen is the core of "hireability" for a student: it's where
/// their CV, portfolio link, and skills get attached to their profile
/// so that when they apply, a startup has something real to evaluate.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _firestoreService = FirestoreService();
  final _storageService = StorageService();
  final _imagePicker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _majorController;
  late TextEditingController _portfolioController;
  late TextEditingController _linkedinController;
  late TextEditingController _githubController;
  final _skillController = TextEditingController();
  List<String> _skills = [];

  bool _savingPhoto = false;
  bool _savingCv = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<AppAuthProvider>().profile!;
    _nameController = TextEditingController(text: p.name);
    _bioController = TextEditingController(text: p.bio ?? '');
    _majorController = TextEditingController(text: p.major ?? '');
    _portfolioController = TextEditingController(text: p.portfolioUrl ?? '');
    _linkedinController = TextEditingController(text: p.linkedinUrl ?? '');
    _githubController = TextEditingController(text: p.githubUrl ?? '');
    _skills = List.from(p.skills);
  }

  Future<void> _pickPhoto() async {
    final image = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image == null) return;
    final uid = context.read<AppAuthProvider>().profile!.uid;
    setState(() => _savingPhoto = true);
    try {
      final url = await _storageService.uploadProfilePhoto(uid: uid, file: File(image.path));
      await _firestoreService.updateUserProfile(uid, {'photoUrl': url});
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_friendlyUploadError(e))));
    } finally {
      if (mounted) setState(() => _savingPhoto = false);
    }
  }

  Future<void> _pickCv() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'doc', 'docx']);
    if (result == null || result.files.single.path == null) return;
    final uid = context.read<AppAuthProvider>().profile!.uid;
    final file = File(result.files.single.path!);
    final fileName = result.files.single.name;
    setState(() => _savingCv = true);
    try {
      final url = await _storageService.uploadCv(uid: uid, file: file, fileName: fileName);
      await _firestoreService.updateUserProfile(uid, {'cvUrl': url, 'cvFileName': fileName});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CV uploaded successfully')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_friendlyUploadError(e))));
    } finally {
      if (mounted) setState(() => _savingCv = false);
    }
  }

  /// Firebase Storage errors reach here as raw FirebaseException codes
  /// (e.g. this project intentionally stays on the free Spark plan,
  /// where Storage isn't provisioned — every upload fails with some
  /// storage-side error). Map to something a user can actually act on
  /// instead of dumping the exception object in a SnackBar.
  String _friendlyUploadError(Object e) {
    if (e is FirebaseException) {
      switch (e.code) {
        case 'unauthorized':
          return 'You don\'t have permission to upload right now.';
        case 'canceled':
          return 'Upload canceled.';
        case 'object-not-found':
        case 'unknown':
          return 'File storage isn\'t available for this app right now. Try again later.';
        default:
          return 'Upload failed (${e.code}). Check your connection and try again.';
      }
    }
    return 'Upload failed. Check your connection and try again.';
  }

  void _addSkill() {
    final value = _skillController.text.trim();
    if (value.isEmpty || _skills.contains(value)) return;
    setState(() {
      _skills.add(value);
      _skillController.clear();
    });
  }

  Future<void> _save() async {
    final uid = context.read<AppAuthProvider>().profile!.uid;
    setState(() => _saving = true);
    try {
      await _firestoreService.updateUserProfile(uid, {
        'name': _nameController.text.trim(),
        'bio': _bioController.text.trim(),
        'major': _majorController.text.trim(),
        'portfolioUrl': _portfolioController.text.trim().isEmpty ? null : _portfolioController.text.trim(),
        'linkedinUrl': _linkedinController.text.trim().isEmpty ? null : _linkedinController.text.trim(),
        'githubUrl': _githubController.text.trim().isEmpty ? null : _githubController.text.trim(),
        'skills': _skills,
      });
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppAuthProvider>().profile!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: GestureDetector(
              onTap: _savingPhoto ? null : _pickPhoto,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: AppColors.chipBackground,
                    backgroundImage: profile.photoUrl != null ? NetworkImage(profile.photoUrl!) : null,
                    child: _savingPhoto
                        ? const CircularProgressIndicator()
                        : (profile.photoUrl == null ? const Icon(Icons.camera_alt, color: AppColors.navy) : null),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: AppColors.red, shape: BoxShape.circle),
                      child: const Icon(Icons.edit, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Full name', style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          TextField(controller: _nameController, decoration: const InputDecoration(hintText: 'Your name')),
          const SizedBox(height: 16),
          Text('Major / Field of study', style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          TextField(controller: _majorController, decoration: const InputDecoration(hintText: 'e.g. Software Engineering')),
          const SizedBox(height: 16),
          Text('Bio', style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          TextField(controller: _bioController, maxLines: 3, decoration: const InputDecoration(hintText: 'A short intro about yourself...')),
          const SizedBox(height: 24),

          Text('SKILLS', style: AppTextStyles.caption()),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _skills.map((s) => SkillChip(label: s, onDeleted: () => setState(() => _skills.remove(s)))).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _skillController,
                  decoration: const InputDecoration(hintText: 'e.g. Flutter, Figma, SQL'),
                  onSubmitted: (_) => _addSkill(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: _addSkill, icon: const Icon(Icons.add), style: IconButton.styleFrom(backgroundColor: AppColors.navy)),
            ],
          ),
          const SizedBox(height: 28),

          Text('CV / RESUME', style: AppTextStyles.caption()),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              children: [
                const Icon(Icons.description, color: AppColors.navy),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    profile.cvFileName ?? 'No CV uploaded yet',
                    style: AppTextStyles.body(weight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _savingCv
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : TextButton(onPressed: _pickCv, child: Text(profile.cvUrl != null ? 'Replace' : 'Upload')),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text('PORTFOLIO & LINKS', style: AppTextStyles.caption()),
          const SizedBox(height: 10),
          TextField(
            controller: _portfolioController,
            decoration: const InputDecoration(hintText: 'Portfolio URL (e.g. Behance, personal site)'),
          ),
          const SizedBox(height: 12),
          TextField(controller: _githubController, decoration: const InputDecoration(hintText: 'GitHub profile URL')),
          const SizedBox(height: 12),
          TextField(controller: _linkedinController, decoration: const InputDecoration(hintText: 'LinkedIn profile URL')),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
