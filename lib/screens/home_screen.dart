import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'result_screen.dart';
import '../models/car_record.dart';
import '../services/car_api_service.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<CarRecord> onRecordCreated;
  final ValueChanged<CarRecord> onToggleLike;

  const HomeScreen({
    super.key,
    required this.onRecordCreated,
    required this.onToggleLike,
  });

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  final CarApiService _apiService = CarApiService();

  File? _selectedImage;
  bool _isLoading = false;

  void openCamera() => _pickAndPredict(ImageSource.camera);

  Future<void> _pickAndPredict(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );

    if (pickedFile == null) return;

    setState(() {
      _selectedImage = File(pickedFile.path);
      _isLoading = true;
    });

    try {
      final rawRecord = await _apiService.predictCar(_selectedImage!);
      final permanentPath = await DatabaseService.instance.saveImagePermanently(
        _selectedImage!,
      );
      final record = rawRecord.copyWith(imagePath: permanentPath);

      if (!mounted) return;

      widget.onRecordCreated(record);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ResultScreen(record: record, onToggleLike: widget.onToggleLike),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Bağlantı hatası: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Hangi Aracı\nMerak Ediyorsun",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 40,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFDCE7FF), Color(0xFFD2F5EC)],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 195,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.85),
                      width: 1.5,
                    ),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.file(_selectedImage!, fit: BoxFit.cover),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.directions_car_filled_rounded,
                              size: 64,
                              color: AppColors.primary.withValues(alpha: 0.85),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Fotoğraf çek veya galeriden seç',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickAndPredict(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Kamerayla Tara'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickAndPredict(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Galeriden Seç'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (_isLoading)
            const Center(
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 10),
                  Text('Araç analiz ediliyor...'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
