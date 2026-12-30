import 'dart:io';

/// Everything the citizen fills in on the report form before it is uploaded.
/// Kept separate from ReportModel because files are still on the phone.
class ReportDraft {
  String category;
  String subCategory = '';
  String description = '';

  // US-05
  List<File> photos = [];
  File? video;

  // US-06 / US-07
  double? latitude;
  double? longitude;
  String address = '';
  int? ward;

  // US-09 anonymous / US-50 confidential whistleblower
  bool isAnonymous = false;
  bool isConfidential = false;

  // category specific
  String? violationType; // US-17
  String plateNumber = ''; // US-16
  List<String> wasteTypes = []; // US-24
  String poleId = ''; // US-30 / US-31
  String? severity; // US-37
  String? waterDepth; // US-44

  DateTime capturedAt = DateTime.now(); // US-18 original capture time

  // US-32 true when the pole ID was checked (QR scan or typed + found)
  bool poleVerified = false;

  ReportDraft({required this.category});

  bool get hasMedia => photos.isNotEmpty || video != null;
  bool get hasLocation => latitude != null && longitude != null;
}
