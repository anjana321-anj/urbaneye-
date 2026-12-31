import 'dart:io';

import 'package:flutter/services.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:path_provider/path_provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/ai_suggestion.dart';

class AiVisionService {
  static const String categoryModel = 'assets/models/category_model.tflite';
  static const String potholeModel = 'assets/models/pothole_model.tflite';

  static const Duration timeout = Duration(seconds: AppRules.aiTimeoutSeconds);

  static const Map<String, String> _labelToCategory = {
    'garbage': Categories.waste,
    'waste': Categories.waste,
    'plastic': Categories.waste,
    'bag': Categories.waste,
    'bottle': Categories.waste,
    'road': Categories.road,
    'asphalt': Categories.road,
    'soil': Categories.road,
  };

  static Future<String?> _modelPath(String asset) async {
    try {
      final data = await rootBundle.load(asset);
      final dir = await getApplicationSupportDirectory();
      final file = File("${dir.path}/${asset.split('/').last}");
      if (!await file.exists() || await file.length() != data.lengthInBytes) {
        await file.writeAsBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          flush: true,
        );
      }
      return file.path;
    } catch (_) {
      return null;
    }
  }

  static Future<List<ImageLabel>> _label(File photo, String? modelPath) async {
    final labeler = ImageLabeler(
      options: modelPath == null
          ? ImageLabelerOptions(confidenceThreshold: 0.4)
          : LocalLabelerOptions(confidenceThreshold: 0.2, modelPath: modelPath),
    );
    try {
      final labels = await labeler.processImage(InputImage.fromFile(photo));
      labels.sort((a, b) => b.confidence.compareTo(a.confidence));
      return labels;
    } finally {
      labeler.close();
    }
  }

  static Future<AiSuggestion> suggestCategory(File photo) async {
    final watch = Stopwatch()..start();
    try {
      return await _suggestCategory(photo, watch).timeout(timeout);
    } catch (_) {
      return AiSuggestion(confidence: 0, fromTrainedModel: false, took: watch.elapsed);
    }
  }

  static Future<AiSuggestion> _suggestCategory(File photo, Stopwatch watch) async {
    final path = await _modelPath(categoryModel);
    final labels = await _label(photo, path);
    final names = labels.take(5).map((l) => l.label).toList();

    if (path != null) {
      for (final l in labels) {
        final key = l.label.trim();
        if (Categories.all.any((c) => c.key == key)) {
          return AiSuggestion(
            category: key,
            confidence: l.confidence,
            fromTrainedModel: true,
            labels: names,
            took: watch.elapsed,
          );
        }
      }
    }

    final score = <String, double>{};
    for (final l in labels) {
      final text = l.label.toLowerCase();
      for (final entry in _labelToCategory.entries) {
        if (text.contains(entry.key)) {
          score[entry.value] = (score[entry.value] ?? 0) + l.confidence;
          break;
        }
      }
    }
    if (score.isEmpty) {
      return AiSuggestion(
          confidence: 0, fromTrainedModel: false, labels: names, took: watch.elapsed);
    }
    final best = score.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return AiSuggestion(
      category: best.key,
      confidence: best.value.clamp(0, 1).toDouble(),
      fromTrainedModel: false,
      labels: names,
      took: watch.elapsed,
    );
  }

  static AiSuggestion fromPotholeLabel(String label, double confidence,
      {List<String> labels = const [], Duration took = Duration.zero}) {
    switch (label.trim().toLowerCase()) {
      case 'pothole_minor':
        return AiSuggestion(subCategory: "Pothole", severity: Categories.severityMinor,
            confidence: confidence, fromTrainedModel: true, labels: labels, took: took);
      case 'pothole_major':
        return AiSuggestion(subCategory: "Pothole", severity: Categories.severityMajor,
            confidence: confidence, fromTrainedModel: true, labels: labels, took: took);
      case 'pothole_dangerous':
        return AiSuggestion(subCategory: "Pothole", severity: Categories.severityDangerous,
            confidence: confidence, fromTrainedModel: true, labels: labels, took: took);
      case 'crack':
        return AiSuggestion(subCategory: "Crack", severity: Categories.severityMinor,
            confidence: confidence, fromTrainedModel: true, labels: labels, took: took);
      default:
        return AiSuggestion(
            confidence: confidence, fromTrainedModel: true, labels: labels, took: took);
    }
  }

  static Future<AiSuggestion> detectPothole(File photo) async {
    final watch = Stopwatch()..start();
    try {
      return await _detectPothole(photo, watch).timeout(timeout);
    } catch (_) {
      return AiSuggestion(confidence: 0, fromTrainedModel: false, took: watch.elapsed);
    }
  }

  static Future<AiSuggestion> _detectPothole(File photo, Stopwatch watch) async {
    final path = await _modelPath(potholeModel);
    if (path == null) {
      final labels = await _label(photo, null);
      final names = labels.take(5).map((l) => l.label).toList();
      final road = labels.where((l) {
        final t = l.label.toLowerCase();
        return t.contains('road') || t.contains('asphalt') || t.contains('soil');
      }).toList();
      return AiSuggestion(
        subCategory: road.isEmpty ? null : "Pothole",
        confidence: road.isEmpty ? 0 : road.first.confidence * 0.6,
        fromTrainedModel: false,
        labels: names,
        took: watch.elapsed,
      );
    }
    final labels = await _label(photo, path);
    if (labels.isEmpty) {
      return AiSuggestion(confidence: 0, fromTrainedModel: true, took: watch.elapsed);
    }
    final top = labels.first;
    return fromPotholeLabel(
      top.label,
      top.confidence,
      labels: labels.take(3).map((l) => l.label).toList(),
      took: watch.elapsed,
    );
  }
}