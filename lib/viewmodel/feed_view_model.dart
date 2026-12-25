import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/feed_repo.dart';

/// US-14 Public issue feed (filter by category, ward and status)
/// US-58 Upvote / "I face this too"
class FeedViewModel extends ChangeNotifier {
  final FeedRepo _feedRepo;

  FeedViewModel({required FeedRepo feedRepo}) : _feedRepo = feedRepo;

  bool _loading = false;

  bool get loading => _loading;

  setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _error = "";

  String? get error => _error;

  setErrorMessage(String? value) {
    _error = value;
    notifyListeners();
  }

  List<ReportModel> _feed = [];

  // ---------------- filters ----------------

  String? _category;
  int? _ward;
  String? _status;

  String? get category => _category;
  int? get ward => _ward;
  String? get status => _status;

  bool get hasFilters => _category != null || _ward != null || _status != null;

  void setFilters({String? category, int? ward, String? status}) {
    _category = category;
    _ward = ward;
    _status = status;
    notifyListeners();
  }

  void clearFilters() => setFilters();

  List<ReportModel> get feed {
    return _feed.where((r) {
      if (_category != null && r.category != _category) return false;
      if (_ward != null && r.ward != _ward) return false;
      if (_status != null && r.status != _status) return false;
      return true;
    }).toList();
  }

  Future<void> getFeed() async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _feed = await _feedRepo.getPublicFeed();
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      setLoading(false);
    }
  }

  // ---------------- US-58 upvote ----------------

  final Set<String> _upvoting = {};

  bool isUpvoting(String reportId) => _upvoting.contains(reportId);

  Future<bool> upvote(String reportId, String userId) async {
    _upvoting.add(reportId);
    setErrorMessage(null);
    try {
      final updated = await _feedRepo.upvote(reportId, userId);
      final i = _feed.indexWhere((r) => r.id == reportId);
      if (i != -1) _feed[i] = updated;
      return true;
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
      return false;
    } finally {
      _upvoting.remove(reportId);
      notifyListeners();
    }
  }
}
