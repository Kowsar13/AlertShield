import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AIRecommendationScreen extends StatelessWidget {
  const AIRecommendationScreen({super.key});

  String getRecommendation(Map<String, dynamic> data) {
    if (data['temperature'] > 40) {
      return '🔥 High temperature detected. Evacuate immediately.';
    }
    if (data['gas'] > 25) {
      return '☠️ Gas leak detected. Turn off main supply.';
    }
    if (data['flood'] > 4) {
      return '🌊 Flood risk detected. Move to higher ground.';
    }
    if (data['vibration'] > 6) {
      return '🫨 Strong vibration detected. Possible earthquake.';
    }
    return '✅ All conditions are normal. Stay alert.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Recommendations')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('sensors')
            .doc('live')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  getRecommendation(data),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
