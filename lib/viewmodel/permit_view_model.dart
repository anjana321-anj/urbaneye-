import 'package:flutter/material.dart';
import 'package:urban_eye/model/building_permit_model.dart';
import 'package:urban_eye/repository/permit_repo.dart';

enum PermitSearchBy { permitNumber, houseNumber, ward }

/// US-51 Building permit verification lookup
///  1. search by permit number, house number or ward
///  2. result shows permit status, approved floors and validity date
///  3. if no permit is found, a "Report this building" button is shown
class PermitViewModel extends ChangeNotifier {
  final PermitRepo _repo;

  PermitViewModel({required PermitRepo permitRepo}) : _repo = permitRepo;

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

  String _clean(Object e) => e.toString().replaceFirst("Exception: ", "");

  PermitSearchBy _searchBy = PermitSearchBy.permitNumber;

  PermitSearchBy get searchBy => _searchBy;

  void setSearchBy(PermitSearchBy value) {
    _searchBy = value;
    _results = [];
    _searched = false;
    notifyListeners();
  }

  List<BuildingPermitModel> _results = [];

  List<BuildingPermitModel> get results => _results;

  bool _searched = false;

  /// true after a search; with no results the "Report this building"
  /// button is shown (US-51.3).
  bool get searched => _searched;

  bool get notFound => _searched && _results.isEmpty;

  Future<void> search({String text = '', int? ward}) async {
    if (_searchBy == PermitSearchBy.ward && ward == null) {
      setErrorMessage("Select the ward number");
      return;
    }
    if (_searchBy != PermitSearchBy.ward && text.trim().isEmpty) {
      setErrorMessage(_searchBy == PermitSearchBy.permitNumber
          ? "Enter the permit number"
          : "Enter the house number");
      return;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      switch (_searchBy) {
        case PermitSearchBy.permitNumber:
          _results = await _repo.searchByPermitNumber(text);
          break;
        case PermitSearchBy.houseNumber:
          _results = await _repo.searchByHouseNumber(text);
          break;
        case PermitSearchBy.ward:
          _results = await _repo.searchByWard(ward!);
          break;
      }
      _searched = true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    } finally {
      setLoading(false);
    }
  }

  void reset() {
    _results = [];
    _searched = false;
    _error = "";
    notifyListeners();
  }

  // ---------------- Construction Admin ----------------

  Stream<List<BuildingPermitModel>> watchAll() => _repo.watchAll();

  Future<bool> savePermit(BuildingPermitModel permit) async {
    if (BuildingPermitModel.normalise(permit.permitNumber).length < 3) {
      setErrorMessage("Enter the permit number");
      return false;
    }
    if (permit.houseNumber.trim().isEmpty) {
      setErrorMessage("Enter the house number");
      return false;
    }
    if (permit.ward < 1) {
      setErrorMessage("Select the ward number");
      return false;
    }
    if (permit.approvedFloors < 1) {
      setErrorMessage("Approved floors must be 1 or more");
      return false;
    }
    if (permit.validUntil.isBefore(permit.issuedOn)) {
      setErrorMessage("Valid until must be after the issue date");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _repo.savePermit(permit);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> deletePermit(BuildingPermitModel permit) async {
    try {
      await _repo.deletePermit(permit.permitNumber);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    }
  }
}
