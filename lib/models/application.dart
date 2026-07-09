import 'package:cloud_firestore/cloud_firestore.dart';

enum ApplicationStatus { applied, underReview, interviewing, accepted, rejected }

ApplicationStatus applicationStatusFromString(String value) {
  switch (value) {
    case 'underReview':
      return ApplicationStatus.underReview;
    case 'interviewing':
      return ApplicationStatus.interviewing;
    case 'accepted':
      return ApplicationStatus.accepted;
    case 'rejected':
      return ApplicationStatus.rejected;
    default:
      return ApplicationStatus.applied;
  }
}

String applicationStatusLabel(ApplicationStatus status) {
  switch (status) {
    case ApplicationStatus.applied:
      return 'Applied';
    case ApplicationStatus.underReview:
      return 'Under Review';
    case ApplicationStatus.interviewing:
      return 'Interviewing';
    case ApplicationStatus.accepted:
      return 'Accepted';
    case ApplicationStatus.rejected:
      return 'Rejected';
  }
}

class JobApplication {
  final String id;
  final String opportunityId;
  final String opportunityTitle;
  final String startupId;
  final String startupName;
  final String studentUid;
  final String studentName;
  final String? studentPhotoUrl;
  final String? studentCvUrl;
  final String? studentPortfolioUrl;
  final String coverNote;
  final ApplicationStatus status;
  final DateTime? appliedAt;
  final DateTime? updatedAt;

  JobApplication({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.startupId,
    required this.startupName,
    required this.studentUid,
    required this.studentName,
    this.studentPhotoUrl,
    this.studentCvUrl,
    this.studentPortfolioUrl,
    this.coverNote = '',
    this.status = ApplicationStatus.applied,
    this.appliedAt,
    this.updatedAt,
  });

  factory JobApplication.fromMap(String id, Map<String, dynamic> map) {
    return JobApplication(
      id: id,
      opportunityId: map['opportunityId'] ?? '',
      opportunityTitle: map['opportunityTitle'] ?? '',
      startupId: map['startupId'] ?? '',
      startupName: map['startupName'] ?? '',
      studentUid: map['studentUid'] ?? '',
      studentName: map['studentName'] ?? '',
      studentPhotoUrl: map['studentPhotoUrl'],
      studentCvUrl: map['studentCvUrl'],
      studentPortfolioUrl: map['studentPortfolioUrl'],
      coverNote: map['coverNote'] ?? '',
      status: applicationStatusFromString(map['status'] ?? 'applied'),
      appliedAt: (map['appliedAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'opportunityId': opportunityId,
      'opportunityTitle': opportunityTitle,
      'startupId': startupId,
      'startupName': startupName,
      'studentUid': studentUid,
      'studentName': studentName,
      'studentPhotoUrl': studentPhotoUrl,
      'studentCvUrl': studentCvUrl,
      'studentPortfolioUrl': studentPortfolioUrl,
      'coverNote': coverNote,
      'status': status.name,
      'appliedAt': appliedAt != null ? Timestamp.fromDate(appliedAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
