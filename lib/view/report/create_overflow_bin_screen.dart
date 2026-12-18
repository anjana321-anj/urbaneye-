import 'dart:io';
import 'package:flutter/material.dart';
import 'package:urban_eye/services/media_upload_service.dart';

/// US-22: Reporting an overflowing public waste bin.
class CreateOverflowBinScreen extends StatefulWidget {
  const CreateOverflowBinScreen({super.key});

  @override
  State<CreateOverflowBinScreen> createState() => _CreateOverflowBinScreenState();
}

class _CreateOverflowBinScreenState extends State<CreateOverflowBinScreen> {
  final TextEditingController _binCodeController = TextEditingController();
  final MediaUploadService _mediaService = MediaUploadService();

  File? _photo;
  double _overflowSeverity = 2; // 1: Mild, 2: Heavy, 3: Severe Spill

  Future<void> _takePhoto() async {
    final file = await _mediaService.pickPhoto();
    if (file != null) {
      setState(() => _photo = file);
    }
  }

  @override
  void dispose() {
    _binCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report Overflowing Bin")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _binCodeController,
              decoration: const InputDecoration(
                labelText: "Bin Identifier / Location Tag (Optional)",
                border: OutlineInputBorder(),
                hintText: "e.g. BIN-W4-082",
              ),
            ),
            const SizedBox(height: 20),
            const Text("Overflow Severity Level", style: TextStyle(fontWeight: FontWeight.bold)),
            Slider(
              value: _overflowSeverity,
              min: 1,
              max: 3,
              divisions: 2,
              label: _overflowSeverity == 1
                  ? "Mild Overflow"
                  : _overflowSeverity == 2
                      ? "Heavy Overflow"
                      : "Severe Waste Spill",
              onChanged: (val) => setState(() => _overflowSeverity = val),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _takePhoto,
              icon: const Icon(Icons.camera_alt),
              label: Text(_photo == null ? "Attach Bin Photo" : "Retake Photo"),
            ),
          ],
        ),
      ),
    );
  }
}
