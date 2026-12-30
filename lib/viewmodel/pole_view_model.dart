import 'package:flutter/material.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/repository/pole_repo.dart';

/// US-32 QR code / pole ID scan
///  1. scanning a valid QR code fills the pole ID and location
///  2. the pole ID can be typed if the QR code is damaged
///  3. invalid IDs show an error message
/// The Streetlight Admin adds the poles and prints their QR codes.
class PoleViewModel extends ChangeNotifier {
  final PoleRepo _poleRepo;

  PoleViewModel({required PoleRepo poleRepo}) : _poleRepo = poleRepo;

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

  /// Returns the pole, or null with [error] set (US-32.3).
  Future<PoleModel?> lookup(String rawId, {bool fromQr = false}) async {
    final id = fromQr ? PoleModel.idFromQr(rawId) : PoleModel.normalise(rawId);
    if (!PoleModel.isValidFormat(id)) {
      setErrorMessage(fromQr
          ? "This QR code is not an UrbanEye pole code"
          : "Invalid pole ID. Use the ID printed on the pole, e.g. KMC-10-0231");
      return null;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      final pole = await _poleRepo.getPole(id);
      if (pole == null) {
        setErrorMessage("Invalid pole ID: $id was not found");
      }
      return pole;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return null;
    } finally {
      setLoading(false);
    }
  }

  // ---------------- Streetlight Admin ----------------

  Stream<List<PoleModel>> watchPoles() => _poleRepo.watchPoles();

  Future<bool> savePole(PoleModel pole) async {
    if (!PoleModel.isValidFormat(pole.poleId)) {
      setErrorMessage("Pole ID can use letters, numbers and dashes (4-30)");
      return false;
    }
    if (pole.ward < 1) {
      setErrorMessage("Select the ward number");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _poleRepo.savePole(pole);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> deletePole(PoleModel pole) async {
    try {
      await _poleRepo.deletePole(pole.poleId);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    }
  }
}
