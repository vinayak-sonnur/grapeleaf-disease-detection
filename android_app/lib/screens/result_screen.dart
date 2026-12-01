import 'dart:io';
import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final String label = args['label'] ?? "Unknown";
    final double confidence = args['confidence'] ?? 0.0;
    final String solution = args['solution'] ?? "No solution available";
    final String imagePath = args['image'];

    return Scaffold(
      appBar: AppBar(
        title: const Text("🔍 Prediction Result"),
        automaticallyImplyLeading: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [
                    Colors.deepPurpleAccent,
                    Colors.deepPurple.shade200,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(blurRadius: 12, spreadRadius: 2, color: Colors.deepPurple.withOpacity(0.2)),
                ],
              ),
              child: Column(
                children: [
                  const Text("Predicted Disease", style: TextStyle(fontSize: 18, color: Colors.white70, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 10),
                  Text(label.toUpperCase(), style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(File(imagePath), height: 260, fit: BoxFit.cover)),
            const SizedBox(height: 25),
            const Text("Model Confidence", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: confidence / 100, minHeight: 10, backgroundColor: Colors.grey.shade300, valueColor: AlwaysStoppedAnimation(Colors.deepPurpleAccent)),
            const SizedBox(height: 8),
            Text("${confidence.toStringAsFixed(2)}%", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: Colors.white, boxShadow: [BoxShadow(blurRadius: 10, offset: const Offset(0, 3), color: Colors.black.withOpacity(0.08))]),
              child: Column(
                children: [
                  Row(children: const [Icon(Icons.medical_services, size: 28, color: Colors.deepPurpleAccent), SizedBox(width: 10), Text("Recommended Solution", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurpleAccent))]),
                  const SizedBox(height: 12),
                  Text(solution, textAlign: TextAlign.left, style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87)),
                ],
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.arrow_back),
              label: const Text("Back to Home"),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14), backgroundColor: Colors.deepPurpleAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/analysis', arguments: {'label': label, 'confidence': confidence, 'image': imagePath});
              },
              icon: const Icon(Icons.analytics),
              label: const Text("View Detailed Analysis"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurpleAccent, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            )
          ],
        ),
      ),
    );
  }
}
