import 'dart:io';

import 'package:flutter/material.dart';

/// Preview of a picked photo ([file] set) or video ([file] null),
/// with a small remove button.
class MediaThumb extends StatelessWidget {
  final File? file;
  final VoidCallback onRemove;

  const MediaThumb({super.key, this.file, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: file != null
                ? Image.file(file!, width: 96, height: 96, fit: BoxFit.cover)
                : Container(
                    width: 96,
                    height: 96,
                    color: Colors.black87,
                    child: const Icon(
                      Icons.play_circle_outline,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
          ),
          Positioned(
            right: 4,
            top: 4,
            child: InkWell(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
