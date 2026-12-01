import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../services/tflite_service.dart';
import '../services/local_auth_service.dart';
import '../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _tfliteService = TFLiteService();
  File? _image;
  bool _isModelLoaded = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeModel();
  }

  Future<void> _initializeModel() async {
    try {
      await _tfliteService.loadModel();
      setState(() => _isModelLoaded = true);
      debugPrint("✅ Model loaded successfully");
    } catch (e) {
      debugPrint("❌ Model load error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Model load failed: $e")));
      }
    }
  }

  Future<void> _pickImageGallery() async {
    if (!_isModelLoaded) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Model not loaded yet.")));
      return;
    }
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    await _handlePickedFile(File(picked.path));
  }

  Future<void> _pickImageCamera() async {
    if (!_isModelLoaded) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Model not loaded yet.")));
      return;
    }
    final picked = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 640, maxHeight: 640);
    if (picked == null) return;
    await _handlePickedFile(File(picked.path));
  }

  Future<void> _handlePickedFile(File original) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final saved = await _saveImageToAppDir(original);
      setState(() {
        _image = saved;
      });
      await _processImage();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Image error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<File> _saveImageToAppDir(File original) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${original.path.split('/').last}';
    final newPath = '${dir.path}/$fileName';
    final newFile = await original.copy(newPath);
    return newFile;
  }

  Future<void> _processImage() async {
    if (_image == null) return;
    try {
      final detections = await _tfliteService.runInference(_image!);
      await interpretDetections(detections);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Prediction error: $e")));
    }
  }

  Future<void> interpretDetections(List<Map<String, dynamic>> detections) async {
    String label;
    double confidence;
    String? solution;

    if (detections.isEmpty) {
      label = 'Healthy';
      confidence = 100.0;
      solution = diseaseSolutions['Healthy'];
    } else {
      detections.sort((a, b) => (b['confidence']).compareTo(a['confidence']));
      final top = detections.first;
      label = top['label'];
      confidence = (top['confidence'] * 100);
      final normalized = label.toLowerCase();
      if (normalized.contains('black')) {
        solution = diseaseSolutions['BlackRot'];
      } else if (normalized.contains('esca')) {
        solution = diseaseSolutions['ESCA'];
      } else if (normalized.contains('leaf') || normalized.contains('blight')) {
        solution = diseaseSolutions['Leaf Blight'];
      } else {
        solution = diseaseSolutions['Healthy'];
      }
    }

    // Save prediction locally for current user (if any)
    final currentUser = LocalAuthService.getCurrentUser();
    final userId = currentUser?['id'];
    if (userId != null && _image != null) {
      await LocalAuthService.savePredictionForUser(
        userId: userId,
        label: label,
        confidence: confidence,
        imagePath: _image!.path,
      );
    }

    // Navigate to result screen
    if (!mounted) return;
    Navigator.pushNamed(context, '/result', arguments: {
      'label': label,
      'confidence': confidence,
      'solution': solution,
      'image': _image!.path,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("🍇 Grapevine Disease Detection"),
        backgroundColor: Colors.deepPurpleAccent,
        centerTitle: true,
        elevation: 3,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            tooltip: 'Profile',
          )
        ],
      ),
      body: Center(
        child: _isModelLoaded
            ? SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  width: double.infinity,
                  child: Column(
                    children: [
                      _image != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          _image!,
                          height: 250,
                          fit: BoxFit.contain,
                        ),
                      )
                          : const Icon(
                        Icons.image,
                        size: 120,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _image == null ? "Upload leaf image" : "Image selected",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _pickImageGallery,
                    icon: const Icon(Icons.photo),
                    label: const Text("Gallery"),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _pickImageCamera,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Camera"),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              if (_isLoading)
                Column(
                  children: const [
                    CircularProgressIndicator(color: Colors.deepPurpleAccent),
                    SizedBox(height: 15),
                    Text("Analyzing image...", style: TextStyle(fontSize: 16, color: Colors.black54)),
                  ],
                ),
            ],
          ),
        )
            : const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.deepPurpleAccent),
            SizedBox(height: 20),
            Text("Loading AI model...\nPlease wait", textAlign: TextAlign.center, style: TextStyle(fontSize: 16))
          ],
        ),
      ),
    );
  }
}
