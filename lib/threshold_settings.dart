import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ThresholdSettingsScreen extends StatefulWidget {
  const ThresholdSettingsScreen({super.key});

  @override
  State<ThresholdSettingsScreen> createState() =>
      _ThresholdSettingsScreenState();
}

class _ThresholdSettingsScreenState extends State<ThresholdSettingsScreen> {
  final docRef = FirebaseFirestore.instance
      .collection('thresholds')
      .doc('default');

  final controllers = <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    _loadThresholds();
  }

  Future<void> _loadThresholds() async {
    final snapshot = await docRef.get();
    final data = snapshot.data()!;
    for (final key in data.keys) {
      controllers[key] = TextEditingController(text: data[key].toString());
    }
    setState(() {});
  }

  Future<void> _saveThresholds() async {
    final Map<String, int> updated = {};
    controllers.forEach((key, controller) {
      updated[key] = int.tryParse(controller.text) ?? 0;
    });
    await docRef.update(updated);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Thresholds updated')));
  }

  Widget buildField(String label, String key) {
    return TextField(
      controller: controllers[key],
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (controllers.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Threshold Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'Temperature',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            buildField('Warning', 'temp_warning'),
            buildField('Danger', 'temp_danger'),
            const SizedBox(height: 16),

            const Text(
              'Gas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            buildField('Warning', 'gas_warning'),
            buildField('Danger', 'gas_danger'),
            const SizedBox(height: 16),

            const Text(
              'Flood',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            buildField('Warning', 'flood_warning'),
            buildField('Danger', 'flood_danger'),
            const SizedBox(height: 16),

            const Text(
              'Vibration',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            buildField('Warning', 'vibration_warning'),
            buildField('Danger', 'vibration_danger'),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _saveThresholds,
              child: const Text('Save Thresholds'),
            ),
          ],
        ),
      ),
    );
  }
}
