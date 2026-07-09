import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { student, startup, admin }

UserRole roleFromString(String value) {
  switch (value) {
    case 'startup':
      return UserRole.startup;
    case 'admin':
      return UserRole.admin;
    default:
      return UserRole.student;
  }
}

String roleToString(UserRole role) => role.name;

/// Represents both students and startup-owner accounts.
/// Startup-only fields (startupId) are null for students.
/// Student-only fields (cvUrl, portfolioUrl, skills) are optional for startups.
class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final UserRole role;
  final String? bio;
  final List<String> skills;
  final String? cvUrl;
  final String? cvFileName;
  final String? portfolioUrl;
  final String? linkedinUrl;
  final String? githubUrl;
  final String? major;
  final int? yearOfStudy;
  final String? startupId; // set if role == startup (owner link)
  final bool onboardingComplete;
  final DateTime? createdAt;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.role = UserRole.student,
    this.bio,
    this.skills = const [],
    this.cvUrl,
    this.cvFileName,
    this.portfolioUrl,
    this.linkedinUrl,
    this.githubUrl,
    this.major,
    this.yearOfStudy,
    this.startupId,
    this.onboardingComplete = false,
    this.createdAt,
  });

  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) {
    return UserProfile(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      role: roleFromString(map['role'] ?? 'student'),
      bio: map['bio'],
      skills: List<String>.from(map['skills'] ?? const []),
      cvUrl: map['cvUrl'],
      cvFileName: map['cvFileName'],
      portfolioUrl: map['portfolioUrl'],
      linkedinUrl: map['linkedinUrl'],
      githubUrl: map['githubUrl'],
      major: map['major'],
      yearOfStudy: map['yearOfStudy'],
      startupId: map['startupId'],
      onboardingComplete: map['onboardingComplete'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'role': roleToString(role),
      'bio': bio,
      'skills': skills,
      'cvUrl': cvUrl,
      'cvFileName': cvFileName,
      'portfolioUrl': portfolioUrl,
      'linkedinUrl': linkedinUrl,
      'githubUrl': githubUrl,
      'major': major,
      'yearOfStudy': yearOfStudy,
      'startupId': startupId,
      'onboardingComplete': onboardingComplete,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }

  UserProfile copyWith({
    String? name,
    String? photoUrl,
    String? bio,
    List<String>? skills,
    String? cvUrl,
    String? cvFileName,
    String? portfolioUrl,
    String? linkedinUrl,
    String? githubUrl,
    String? major,
    int? yearOfStudy,
    String? startupId,
    bool? onboardingComplete,
  }) {
    return UserProfile(
      uid: uid,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      cvUrl: cvUrl ?? this.cvUrl,
      cvFileName: cvFileName ?? this.cvFileName,
      portfolioUrl: portfolioUrl ?? this.portfolioUrl,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      githubUrl: githubUrl ?? this.githubUrl,
      major: major ?? this.major,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
      startupId: startupId ?? this.startupId,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      createdAt: createdAt,
    );
  }

  /// Profile completeness score, shown as a progress bar in Profile screen.
  double get completeness {
    int filled = 0;
    const total = 7;
    if (name.isNotEmpty) filled++;
    if (bio != null && bio!.isNotEmpty) filled++;
    if (skills.isNotEmpty) filled++;
    if (cvUrl != null) filled++;
    if (portfolioUrl != null) filled++;
    if (photoUrl != null) filled++;
    if (major != null) filled++;
    return filled / total;
  }
}
