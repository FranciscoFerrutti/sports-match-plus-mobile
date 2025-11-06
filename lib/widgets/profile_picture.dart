import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';

/// Profile avatar with optional existing image and in-place edit (gallery picker).
/// Emits the selected [File] and whether it was updated via [onImageSelected].
class ProfilePicture extends StatefulWidget {
  final User user;
  final String? base64Image;
  final void Function(File? image, bool updated)? onImageSelected;

  const ProfilePicture({
    super.key,
    required this.user,
    this.base64Image,
    this.onImageSelected,
  });

  @override
  State<ProfilePicture> createState() => _ProfilePictureState();
}

class _ProfilePictureState extends State<ProfilePicture> {
  File? _selectedImage;
  bool _updated = false;
  Uint8List? _decodedImageBytes;

  @override
  void initState() {
    super.initState();
    _loadInitialImage();
  }

  /// Decodes the initial base64 image if provided.
  void _loadInitialImage() {
    if (widget.base64Image != null && widget.base64Image!.isNotEmpty) {
      try {
        _decodedImageBytes = base64Decode(widget.base64Image!);
      } catch (_) {
        _decodedImageBytes = null; // Si el base64 está corrupto
      }
    }
  }

  /// Opens the gallery and updates the avatar with the picked image.
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final newImage = File(image.path);
      setState(() {
        _selectedImage = newImage;
        _updated = true;
      });
      widget.onImageSelected?.call(newImage, true);
    }
  }

  /// Builds a circular avatar with an edit button overlay.
  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    ImageProvider? imageProvider;
    if (_selectedImage != null) {
      imageProvider = FileImage(_selectedImage!);
    } else if (_decodedImageBytes != null) {
      imageProvider = MemoryImage(_decodedImageBytes!);
    }

    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 70,
            backgroundColor: Colors.grey[300],
            backgroundImage: imageProvider,
            child: imageProvider == null
                ? Text(
              user.initials,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            )
                : null,
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
