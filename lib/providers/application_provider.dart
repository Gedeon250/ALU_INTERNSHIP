import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/application.dart';
import '../models/opportunity.dart';
import '../models/user_profile.dart';
import '../services/firestore_service.dart';

/// Drives the "Applications" tab and the apply form. The student's
/// CV/portfolio links are pulled straight from their UserProfile at
/// submission time, so a startup reviewing an application always sees
/// the CV the student had on file when they applied.
class ApplicationProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();

  List<JobApplication> applications = [];
  bool isLoading = true;
  String? errorMessage;
  StreamSubscription<List<JobApplication>>? _sub;

  void listenForStudent(String studentUid) => _listen(_service.watchApplicationsForStudent(studentUid));

  void listenForStartup(String startupId) => _listen(_service.watchApplicationsForStartup(startupId));

  void _listen(Stream<List<JobApplication>> stream) {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    _sub = stream.listen(
      (items) {
        applications = items;
        isLoading = false;
        notifyListeners();
      },
      onError: (Object e) {
        isLoading = false;
        errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  int countByStatus(ApplicationStatus status) => applications.where((a) => a.status == status).length;

  Future<bool> apply({
    required Opportunity opportunity,
    required UserProfile student,
    required String coverNote,
  }) async {
    final alreadyApplied = await _service.hasApplied(student.uid, opportunity.id);
    if (alreadyApplied) return false;

    final application = JobApplication(
      id: '',
      opportunityId: opportunity.id,
      opportunityTitle: opportunity.title,
      startupId: opportunity.startupId,
      startupName: opportunity.startupName,
      studentUid: student.uid,
      studentName: student.name,
      studentPhotoUrl: student.photoUrl,
      studentCvUrl: student.cvUrl,
      studentPortfolioUrl: student.portfolioUrl,
      coverNote: coverNote,
      status: ApplicationStatus.applied,
    );
    await _service.submitApplication(application);
    return true;
  }

  Future<void> updateStatus(String applicationId, ApplicationStatus status) {
    return _service.updateApplicationStatus(applicationId, status);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
