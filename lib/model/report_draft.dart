import 'dart:io';

class ReportDraft {
  String category;
  String subCategory = '';
  String description = '';

  List<File> photos = [];
  File? video;

  double? latitude;
  double? longitude;
  String address = '';
  int? ward;

  bool isAnonymous = false;

  List<String> wasteTypes = [];
  String? severity;

  DateTime capturedAt = DateTime.now();

  ReportDraft({required this.category});

  bool get hasMedia => photos.isNotEmpty || video != null;
  bool get hasLocation => latitude != null && longitude != null;
}