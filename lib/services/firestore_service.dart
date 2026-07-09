import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/application.dart';
import '../models/opportunity.dart';
import '../models/startup.dart';

/// All Firestore reads/writes for opportunities, startups, applications,
/// and saved/bookmarked opportunities live here. Screens never talk to
/// FirebaseFirestore directly — they go through this service via the
/// Provider classes, which keeps the data layer swappable and testable.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _opportunities => _db.collection('opportunities');
  CollectionReference get _startups => _db.collection('startups');
  CollectionReference get _applications => _db.collection('applications');
  CollectionReference get _users => _db.collection('users');

  // ---------------- Opportunities ----------------

  /// Live stream of active opportunities, newest first. Firestore's
  /// snapshot listener is what makes the Discover feed update in
  /// real time the instant a startup posts a new role.
  Stream<List<Opportunity>> watchOpportunities({String? category}) {
    Query query = _opportunities.where('isActive', isEqualTo: true).orderBy('createdAt', descending: true);
    if (category != null && category != 'All Roles') {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map(
          (snap) => snap.docs.map((d) => Opportunity.fromMap(d.id, d.data() as Map<String, dynamic>)).toList(),
        );
  }

  Stream<Opportunity?> watchOpportunity(String id) {
    return _opportunities.doc(id).snapshots().map(
          (d) => d.exists ? Opportunity.fromMap(d.id, d.data() as Map<String, dynamic>) : null,
        );
  }

  Stream<List<Opportunity>> watchOpportunitiesForStartup(String startupId) {
    return _opportunities
        .where('startupId', isEqualTo: startupId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Opportunity.fromMap(d.id, d.data() as Map<String, dynamic>)).toList());
  }

  Future<String> createOpportunity(Opportunity opportunity) async {
    final doc = await _opportunities.add(opportunity.toMap());
    return doc.id;
  }

  Future<void> updateOpportunity(String id, Map<String, dynamic> data) => _opportunities.doc(id).update(data);

  Future<void> deleteOpportunity(String id) => _opportunities.doc(id).delete();

  // ---------------- Startups ----------------

  Future<String> createStartup(Startup startup) async {
    final doc = await _startups.add(startup.toMap());
    return doc.id;
  }

  Future<Startup?> fetchStartup(String id) async {
    final doc = await _startups.doc(id).get();
    return doc.exists ? Startup.fromMap(doc.id, doc.data() as Map<String, dynamic>) : null;
  }

  Stream<Startup?> watchStartup(String id) {
    return _startups.doc(id).snapshots().map(
          (d) => d.exists ? Startup.fromMap(d.id, d.data() as Map<String, dynamic>) : null,
        );
  }

  Future<void> updateStartup(String id, Map<String, dynamic> data) => _startups.doc(id).update(data);

  Stream<List<Startup>> watchAllStartups() {
    return _startups.orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) => Startup.fromMap(d.id, d.data() as Map<String, dynamic>)).toList(),
        );
  }

  // ---------------- Applications ----------------

  Future<String> submitApplication(JobApplication application) async {
    final doc = await _applications.add(application.toMap());
    return doc.id;
  }

  Stream<List<JobApplication>> watchApplicationsForStudent(String studentUid) {
    return _applications
        .where('studentUid', isEqualTo: studentUid)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => JobApplication.fromMap(d.id, d.data() as Map<String, dynamic>)).toList());
  }

  Stream<List<JobApplication>> watchApplicationsForOpportunity(String opportunityId) {
    return _applications
        .where('opportunityId', isEqualTo: opportunityId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => JobApplication.fromMap(d.id, d.data() as Map<String, dynamic>)).toList());
  }

  Future<void> updateApplicationStatus(String applicationId, ApplicationStatus status) {
    return _applications.doc(applicationId).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> hasApplied(String studentUid, String opportunityId) async {
    final snap = await _applications
        .where('studentUid', isEqualTo: studentUid)
        .where('opportunityId', isEqualTo: opportunityId)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  // ---------------- Saved / bookmarked opportunities ----------------
  // Stored as a subcollection: users/{uid}/saved/{opportunityId}

  Future<void> toggleSaved(String uid, String opportunityId, bool isSaved) async {
    final ref = _users.doc(uid).collection('saved').doc(opportunityId);
    if (isSaved) {
      await ref.set({'savedAt': FieldValue.serverTimestamp()});
    } else {
      await ref.delete();
    }
  }

  Stream<List<String>> watchSavedIds(String uid) {
    return _users.doc(uid).collection('saved').snapshots().map((snap) => snap.docs.map((d) => d.id).toList());
  }

  // ---------------- Profile updates ----------------

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) => _users.doc(uid).update(data);

  /// Simple stats used on the Home screen "Your Progress" cards.
  Future<Map<String, int>> fetchStudentStats(String uid) async {
    final apps = await _applications.where('studentUid', isEqualTo: uid).get();
    int applied = apps.docs.length;
    int interviewing = 0;
    int offers = 0;
    for (final doc in apps.docs) {
      final status = applicationStatusFromString((doc.data() as Map<String, dynamic>)['status'] ?? 'applied');
      if (status == ApplicationStatus.interviewing) interviewing++;
      if (status == ApplicationStatus.accepted) offers++;
    }
    return {'applied': applied, 'interviewing': interviewing, 'offers': offers};
  }
}
