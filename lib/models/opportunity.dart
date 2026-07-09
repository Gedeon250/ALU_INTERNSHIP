import 'package:cloud_firestore/cloud_firestore.dart';

enum WorkMode { remote, hybrid, onsite }

WorkMode workModeFromString(String value) {
  switch (value) {
    case 'hybrid':
      return WorkMode.hybrid;
    case 'onsite':
      return WorkMode.onsite;
    default:
      return WorkMode.remote;
  }
}

String workModeLabel(WorkMode mode) {
  switch (mode) {
    case WorkMode.remote:
      return 'Remote';
    case WorkMode.hybrid:
      return 'Hybrid';
    case WorkMode.onsite:
      return 'On-site';
  }
}

class Opportunity {
  final String id;
  final String startupId;
  final String startupName;
  final String? startupLogoUrl;
  final bool startupVerified;
  final String title;
  final String description;
  final String category; // Software, Marketing, Research, Design, Business...
  final List<String> skillsNeeded;
  final WorkMode workMode;
  final String location;
  final String duration; // e.g. "3 Months"
  final bool isPaid;
  final int slotsAvailable;
  final DateTime? deadline;
  final DateTime? createdAt;
  final bool isActive;

  Opportunity({
    required this.id,
    required this.startupId,
    required this.startupName,
    this.startupLogoUrl,
    this.startupVerified = false,
    required this.title,
    required this.description,
    required this.category,
    this.skillsNeeded = const [],
    this.workMode = WorkMode.remote,
    required this.location,
    required this.duration,
    this.isPaid = false,
    this.slotsAvailable = 1,
    this.deadline,
    this.createdAt,
    this.isActive = true,
  });

  factory Opportunity.fromMap(String id, Map<String, dynamic> map) {
    return Opportunity(
      id: id,
      startupId: map['startupId'] ?? '',
      startupName: map['startupName'] ?? '',
      startupLogoUrl: map['startupLogoUrl'],
      startupVerified: map['startupVerified'] ?? false,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'General',
      skillsNeeded: List<String>.from(map['skillsNeeded'] ?? const []),
      workMode: workModeFromString(map['workMode'] ?? 'remote'),
      location: map['location'] ?? '',
      duration: map['duration'] ?? '',
      isPaid: map['isPaid'] ?? false,
      slotsAvailable: map['slotsAvailable'] ?? 1,
      deadline: (map['deadline'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'startupId': startupId,
      'startupName': startupName,
      'startupLogoUrl': startupLogoUrl,
      'startupVerified': startupVerified,
      'title': title,
      'description': description,
      'category': category,
      'skillsNeeded': skillsNeeded,
      'workMode': workMode.name,
      'location': location,
      'duration': duration,
      'isPaid': isPaid,
      'slotsAvailable': slotsAvailable,
      'deadline': deadline != null ? Timestamp.fromDate(deadline!) : null,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'isActive': isActive,
    };
  }

  /// Simple skill-match score against a student's skill list (0.0 - 1.0),
  /// used to power "Recommended for you" on the Home screen.
  double matchScore(List<String> studentSkills) {
    if (skillsNeeded.isEmpty || studentSkills.isEmpty) return 0.0;
    final needed = skillsNeeded.map((s) => s.toLowerCase()).toSet();
    final has = studentSkills.map((s) => s.toLowerCase()).toSet();
    final overlap = needed.intersection(has).length;
    return overlap / needed.length;
  }
}
