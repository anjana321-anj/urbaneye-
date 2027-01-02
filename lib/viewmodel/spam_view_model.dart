import 'package:flutter/material.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/spam_repo.dart';

/// US-04 Spam and abuse protection (Super Admin side)
/// Flagged accounts (3+ fake reports) are reviewed; the Super Admin can
/// block or unblock any citizen account.
class SpamViewModel extends ChangeNotifier {
  final SpamRepo _spamRepo;

  SpamViewModel({required SpamRepo spamRepo}) : _spamRepo = spamRepo;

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

  Stream<List<UserModel>> watchFlagged() => _spamRepo.watchFlagged();

  Stream<List<UserModel>> watchBlocked() => _spamRepo.watchBlocked();

  UserModel? _found;

  UserModel? get found => _found;

  bool _searched = false;

  bool get searched => _searched;

  Future<void> search(String email) async {
    if (!email.contains('@')) {
      setErrorMessage("Enter the email of the account");
      return;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      _found = await _spamRepo.findByEmail(email);
      _searched = true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    } finally {
      setLoading(false);
    }
  }

  Future<bool> setBlocked(
      UserModel user, bool blocked, String reason, UserModel admin) async {
    if (!user.isCitizen) {
      setErrorMessage("Only citizen accounts can be blocked here");
      return false;
    }
    if (blocked && reason.trim().length < 3) {
      setErrorMessage("Enter the reason for blocking");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _spamRepo.setBlocked(user, blocked, reason, admin);
      if (_found?.id == user.id) {
        _found!.isBlocked = blocked;
        _found!.blockReason = blocked ? reason.trim() : null;
      }
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> clearFlag(UserModel user) async {
    try {
      await _spamRepo.clearFlag(user);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    }
  }
}
