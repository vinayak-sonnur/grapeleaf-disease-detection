import 'dart:io';
import 'package:flutter/material.dart';
import '../services/local_auth_service.dart';
import 'signup_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? user;
  List<Map<String, dynamic>> predictions = [];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() {
    user = LocalAuthService.getCurrentUser();
    if (user != null) {
      predictions = LocalAuthService.getPredictionsForUser(user!['id']);
    } else {
      predictions = [];
    }
    setState(() {});
  }

  Future<void> _logout() async {
    await LocalAuthService.logout();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignupScreen()));
  }

  void _deletePrediction(String id) async {
    if (user == null) return;
    await LocalAuthService.deletePrediction(user!['id'], id);
    _loadUser();
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Scaffold(appBar: AppBar(title: const Text('Profile')), body: const Center(child: Text('No user logged in.')));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(user!['name'][0].toUpperCase())),
              title: Text(user!['name']),
              subtitle: Text(user!['email']),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Past Predictions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (predictions.isEmpty)
            const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('No predictions yet. Use Home to analyze a leaf.'))),
          ...predictions.map((p) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: p['imagePath'] != null ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(p['imagePath']), width: 56, height: 56, fit: BoxFit.cover)) : const Icon(Icons.image),
                title: Text('${p['label']} (${(p['confidence']).toStringAsFixed(1)}%)'),
                subtitle: Text(DateTime.parse(p['dateTime']).toLocal().toString()),
                trailing: IconButton(icon: const Icon(Icons.delete_forever, color: Colors.redAccent), onPressed: () => _deletePrediction(p['id'])),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) {
                      return AlertDialog(
                        title: Text(p['label']),
                        content: Column(mainAxisSize: MainAxisSize.min, children: [
                          if (p['imagePath'] != null) Image.file(File(p['imagePath']), height: 180, fit: BoxFit.cover),
                          const SizedBox(height: 8),
                          Text('Confidence: ${(p['confidence']).toStringAsFixed(2)}%'),
                          Text('Date: ${DateTime.parse(p['dateTime']).toLocal()}'),
                        ]),
                        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                      );
                    },
                  );
                },
              ),
            );
          }).toList(),
        ]),
      ),
    );
  }
}
