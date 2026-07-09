import 'package:cloud_firestore/cloud_firestore.dart';

enum VerificationStatus { pending, verified, rejected }

VerificationStatus verificationFromString(String value) {
  switch (value) {
    case 'verified':
      return VerificationStatus.verified;
    case 'rejected':
      return VerificationStatus.rejected;
    default:
      return VerificationStatus.pending;
  }
}

class Startup {
  final String id;
  final String ownerUid;
  final String name;
  final String description;
  final String sector;
  final String location;
  final String? logoUrl;
  final String? coverImageUrl;
  final String? website;
  final VerificationStatus status;
  final DateTime? createdAt;

  Startup({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.description,
    required this.sector,
    required this.location,
    this.logoUrl,
    this.coverImageUrl,
    this.website,
    this.status = VerificationStatus.pending,
    this.createdAt,
  });

  bool get isVerified => status == VerificationStatus.verified;

  factory Startup.fromMap(String id, Map<String, dynamic> map) {
    return Startup(
      id: id,
      ownerUid: map['ownerUid'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      sector: map['sector'] ?? '',
      location: map['location'] ?? '',
      logoUrl: map['logoUrl'],
      coverImageUrl: map['coverImageUrl'],
      website: map['website'],
      status: verificationFromString(map['status'] ?? 'pending'),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerUid': ownerUid,
      'name': name,
      'description': description,
      'sector': sector,
      'location': location,
      'logoUrl': logoUrl,
      'coverImageUrl': coverImageUrl,
      'website': website,
      'status': status.name,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}
