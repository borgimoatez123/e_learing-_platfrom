import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/upload_service.dart';

class ImageUploadWidget extends StatefulWidget {
  final String assignmentId;
  final VoidCallback? onUploadSuccess;
  final Function(String)? onUploadError;

  const ImageUploadWidget({
    super.key,
    required this.assignmentId,
    this.onUploadSuccess,
    this.onUploadError,
  });

  @override
  State<ImageUploadWidget> createState() => _ImageUploadWidgetState();
}

class _ImageUploadWidgetState extends State<ImageUploadWidget> {
  final ImagePicker _picker = ImagePicker();
  final UploadService _uploadService = UploadService();
  
  File? _selectedImage;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _uploadStatus;

  Future<bool> _requestPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final storageStatus = await Permission.photos.request();
    
    return cameraStatus.isGranted && storageStatus.isGranted;
  }

  Future<void> _showImageSourceDialog() async {
    final hasPermissions = await _requestPermissions();
    if (!hasPermissions) {
      _showErrorSnackBar('Camera and storage permissions are required');
      return;
    }

    if (!mounted) return;
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF5A2BA9)),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF5A2BA9)),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _uploadStatus = null;
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick image: ${e.toString()}');
    }
  }

  Future<void> _uploadImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
      _uploadStatus = 'Uploading...';
    });

    try {
      final result = await _uploadService.uploadImage(
        assignmentId: widget.assignmentId,
        imageFile: _selectedImage!,
        onProgress: (progress) {
          setState(() {
            _uploadProgress = progress;
          });
        },
      );

      setState(() {
        _isUploading = false;
      });

      if (result['success']) {
        setState(() {
          _uploadStatus = 'Upload successful!';
          _selectedImage = null;
        });
        _showSuccessSnackBar(result['message'] ?? 'Image uploaded successfully!');
        widget.onUploadSuccess?.call();
      } else {
        setState(() {
          _uploadStatus = 'Upload failed';
        });
        final errorMessage = result['message'] ?? 'Upload failed';
        _showErrorSnackBar(errorMessage);
        widget.onUploadError?.call(errorMessage);
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
        _uploadStatus = 'Upload failed';
      });
      final errorMessage = 'Upload error: ${e.toString()}';
      _showErrorSnackBar(errorMessage);
      widget.onUploadError?.call(errorMessage);
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _uploadStatus = null;
      _uploadProgress = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.upload_file, size: 18, color: Colors.grey),
                SizedBox(width: 6),
                Text(
                  'Submit Assignment',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Image preview
            if (_selectedImage != null) ...[
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _selectedImage!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Selected: ${_selectedImage!.path.split('/').last}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: _removeImage,
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Remove image',
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            
            // Upload progress
            if (_isUploading) ...[
              LinearProgressIndicator(
                value: _uploadProgress,
                backgroundColor: Colors.grey.shade300,
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5A2BA9)),
              ),
              const SizedBox(height: 8),
              Text(
                '${(_uploadProgress * 100).toInt()}% uploaded',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),
            ],
            
            // Status message
            if (_uploadStatus != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _uploadStatus!.contains('successful') 
                      ? Colors.green.shade50 
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _uploadStatus!.contains('successful') 
                        ? Colors.green.shade200 
                        : Colors.orange.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _uploadStatus!.contains('successful') 
                          ? Icons.check_circle 
                          : Icons.info,
                      size: 16,
                      color: _uploadStatus!.contains('successful') 
                          ? Colors.green 
                          : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _uploadStatus!,
                        style: TextStyle(
                          fontSize: 12,
                          color: _uploadStatus!.contains('successful') 
                              ? Colors.green.shade700 
                              : Colors.orange.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isUploading ? null : _showImageSourceDialog,
                    icon: const Icon(Icons.add_a_photo),
                    label: Text(_selectedImage == null ? 'Select Image' : 'Change Image'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF5A2BA9),
                      side: const BorderSide(color: Color(0xFF5A2BA9)),
                    ),
                  ),
                ),
                if (_selectedImage != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isUploading ? null : _uploadImage,
                      icon: _isUploading 
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.upload),
                      label: Text(_isUploading ? 'Uploading...' : 'Upload'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5A2BA9),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}