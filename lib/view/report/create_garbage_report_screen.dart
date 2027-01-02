import 'dart:io';
import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/services/media_upload_service.dart';

/// US-21: Reporting a garbage pile in public areas or ward roads.
class CreateGarbageReportScreen extends StatefulWidget {
  const CreateGarbageReportScreen({super.key});

  @override
  State<CreateGarbageReportScreen> createState() => _CreateGarbageReportScreenState();
}

class _CreateGarbageReportScreenState extends State<CreateGarbageReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descController = TextEditingController();
  final MediaUploadService _mediaService = MediaUploadService();

  File? _selectedPhoto;
  String _selectedPileSize = "Medium";
  bool _isHazardous = false;

  final List<String> _pileSizes = ["Small (< 1 bag)", "Medium (2-5 bags)", "Large (Pile/Dumpster)"];

  Future<void> _pickPhoto() async {
    final photo = await _mediaService.pickPhoto();
    if (photo != null) {
      setState(() => _selectedPhoto = photo);
    }
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report Garbage Pile")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Garbage Pile Size", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedPileSize,
                items: _pileSizes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) => setState(() => _selectedPileSize = val!),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text("Contains hazardous waste (e.g. medical, chemical, electronics)"),
                value: _isHazardous,
                onChanged: (val) => setState(() => _isHazardous = val ?? false),
                activeColor: AppColors.primary,
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _pickPhoto,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: _selectedPhoto != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(_selectedPhoto!, fit: BoxFit.cover),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.grey),
                            SizedBox(height: 8),
                            Text("Take photo of garbage pile", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
