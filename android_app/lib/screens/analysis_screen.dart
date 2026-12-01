import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    String rawLabel = args?['label'] ?? 'Unknown';
    double confidence = args?['confidence'] ?? 0.0;

    // -----------------------------------------------
    // 1️⃣ NORMALIZE LABEL SO KEYS ALWAYS MATCH
    // -----------------------------------------------
    String label = normalizeLabel(rawLabel);

    double diseasePercent = confidence;
    double healthyPercent = (100 - confidence).clamp(0, 100);

    // -----------------------------------------------
    // 2️⃣ DISEASE CAUSES DATA
    // -----------------------------------------------
    final Map<String, String> diseaseCauses = {
      "BlackRot":
      "• Caused by the fungus Guignardia bidwellii.\n"
          "• Thrives in warm, humid weather.\n"
          "• Poor air circulation increases infection.\n"
          "• Spreads from leftover infected debris.\n",

      "ESCA":
      "• Caused by wood-infecting fungi.\n"
          "• Mainly affects older grapevines.\n"
          "• Enters through pruning wounds.\n"
          "• Drought and heat stress worsen symptoms.\n",

      "Leaf Blight":
      "• Caused by Pseudocercospora fungus.\n"
          "• Favors high humidity & rainfall.\n"
          "• Leaf wetness speeds up infection.\n"
          "• Overcrowded plants help disease spread.\n",

      "Healthy":
      "No disease detected.\n"
          "Your leaf looks healthy.\n"
          "Maintain pruning, irrigation, and keep monitoring.\n"
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text("📊 Disease Analysis Report"),
        backgroundColor: Colors.deepPurpleAccent,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ---------------------------
            // HEADER (Detection Summary)
            // ---------------------------
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF7F00FF), Color(0xFF9D4EDD)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Overall Detection Summary",
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Text("Detected: $label",
                      style: const TextStyle(color: Colors.white70, fontSize: 16)),
                  Text("Confidence: ${diseasePercent.toStringAsFixed(1)}%",
                      style: const TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ---------------------------
            // PIE CHART
            // ---------------------------
            Container(
              height: 260,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))
                ],
              ),
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 40,
                  sectionsSpace: 3,
                  sections: [
                    PieChartSectionData(
                      value: diseasePercent,
                      title: "${diseasePercent.toStringAsFixed(1)}%",
                      color: Colors.deepPurpleAccent,
                      radius: 55,
                      titleStyle: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    PieChartSectionData(
                      value: healthyPercent,
                      title: "${healthyPercent.toStringAsFixed(1)}%",
                      color: Colors.green,
                      radius: 55,
                      titleStyle: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ---------------------------
            // PERCENTAGE LIST
            // ---------------------------
            const Text(
              "Percentage Breakdown",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            _tile(label, diseasePercent, Colors.deepPurpleAccent),
            _tile("Healthy", healthyPercent, Colors.green),

            const SizedBox(height: 30),

            // ---------------------------
            // 📌 DISEASE CAUSES SECTION
            // ---------------------------
            buildCausesSection(label, diseaseCauses),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------
  // TILE WIDGET
  // ---------------------------------------------------
  Widget _tile(String title, double percent, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 3))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 6, backgroundColor: color),
              const SizedBox(width: 10),
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          Text("${percent.toStringAsFixed(1)}%",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ---------------------------------------------------
  // 📌 CAUSES SECTION WIDGET
  // ---------------------------------------------------
  Widget buildCausesSection(String disease, Map<String, String> diseaseCauses) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Why does $disease occur?",
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              diseaseCauses[disease] ?? "No data available.",
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------
// 3️⃣ LABEL NORMALIZATION FIX
// ---------------------------------------------------
String normalizeLabel(String label) {
  label = label.toLowerCase().replaceAll("_", "").replaceAll(" ", "");
  if (label.contains("blackrot")) return "BlackRot";
  if (label.contains("esca")) return "ESCA";
  if (label.contains("leafblight")) return "Leaf Blight";
  if (label.contains("healthy")) return "Healthy";

  return "Unknown";
}
