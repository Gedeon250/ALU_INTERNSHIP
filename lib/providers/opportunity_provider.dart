import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/opportunity.dart';
import '../services/firestore_service.dart';

/// Drives the Discover feed: live Firestore stream + client-side
/// search/category filtering + bookmark state. Kept separate from
/// AuthProvider so opportunity data can be watched even before a
/// student's own profile has fully loaded.
class OpportunityProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();

  List<Opportunity> _all = [];
  List<String> savedIds = [];
  String selectedCategory = 'All Roles';
  String searchQuery = '';
  bool isLoading = true;
  String? errorMessage;

  StreamSubscription<List<Opportunity>>? _sub;
  StreamSubscription<List<String>>? _savedSub;

  List<Opportunity> get opportunities {
    return _all.where((o) {
      final matchesCategory = selectedCategory == 'All Roles' || o.category == selectedCategory;
      final q = searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          o.title.toLowerCase().contains(q) ||
          o.startupName.toLowerCase().contains(q) ||
          o.skillsNeeded.any((s) => s.toLowerCase().contains(q));
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<Opportunity> get savedOpportunities => _all.where((o) => savedIds.contains(o.id)).toList();

  void listen({String? studentUid}) {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    _sub = _service.watchOpportunities().listen(
      (items) {
        _all = items;
        isLoading = false;
        notifyListeners();
      },
      onError: (Object e) {
        // Without this, a stream error (e.g. a missing Firestore index or
        // a rules issue) leaves isLoading stuck at true forever — Discover
        // just spins/shimmers indefinitely with no indication anything
        // went wrong.
        isLoading = false;
        errorMessage = e.toString();
        notifyListeners();
      },
    );

    if (studentUid != null) {
      _savedSub?.cancel();
      _savedSub = _service.watchSavedIds(studentUid).listen((ids) {
        savedIds = ids;
        notifyListeners();
      });
    }
  }

  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  Future<void> toggleSaved(String uid, String opportunityId) async {
    final isSaved = savedIds.contains(opportunityId);
    await _service.toggleSaved(uid, opportunityId, !isSaved);
  }

  /// Recommended opportunities ranked by skill overlap with the student.
  List<Opportunity> recommendedFor(List<String> studentSkills) {
    final scored = _all.map((o) => MapEntry(o, o.matchScore(studentSkills))).where((e) => e.value > 0).toList();
    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).toList();
  }

  Future<String> createOpportunity(Opportunity opportunity) => _service.createOpportunity(opportunity);

  Future<void> deleteOpportunity(String id) => _service.deleteOpportunity(id);

  @override
  void dispose() {
    _sub?.cancel();
    _savedSub?.cancel();
    super.dispose();
  }
}
