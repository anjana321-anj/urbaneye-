import 'package:flutter/material.dart';
import 'package:urban_eye/model/repeat_offender.dart';
import 'package:urban_eye/repository/repeat_offender_repo.dart';

class RepeatOffenderViewModel extends ChangeNotifier {
  final RepeatOffenderRepo _repo;

  RepeatOffenderViewModel({required RepeatOffenderRepo offenderRepo}) : _repo = offenderRepo;

  bool _loading = false;
  String? _error;
  String _query = '';
  List<RepeatOffender> _offenders = [];

  bool get loading => _loading;
  String? get error => _error;

  List<RepeatOffender> get offenders {
    final query = RepeatOffender.normalizePlate(_query);
    return _offenders
        .where((o) =>
            RepeatOffender.normalizePlate(o.plateNumber).contains(query))
        .toList();
  }

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    _query = '';
    notifyListeners();
    try {
      _offenders = await _repo.getRepeatOffenders();
    } catch (e) {
      _error = 'Could not load vehicles: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
