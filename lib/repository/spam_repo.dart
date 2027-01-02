import 'package:urban_eye/model/user_model.dart';

/// Feature F01 - User Access & Security
/// US-04 Spam and abuse protection
///  1. at most 10 reports per hour per account
///  2. 3+ reports rejected as fake -> account flagged for review
///  3. Super Admin blocks / unblocks; blocked users cannot submit reports
///  4. abusive words are filtered (services/profanity_filter.dart)
abstract class SpamRepo {
  /// Throws a readable message when the user may not submit now.
  Future<void> checkCanSubmit(String userId);
  Future<void> recordFakeReport(String reporterId);

  Stream<List<UserModel>> watchFlagged();
  Stream<List<UserModel>> watchBlocked();
  Future<UserModel?> findByEmail(String email);
  Future<void> setBlocked(UserModel user, bool blocked, String reason, UserModel admin);
  Future<void> clearFlag(UserModel user);
}
