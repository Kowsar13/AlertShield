import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AIRecommendationScreen extends StatelessWidget {
  const AIRecommendationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('sensors')
          .doc('live')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final d = snapshot.data!;
        final List<String> recommendations = [];

        // Temperature
        if (d['temperature'] >= 40) {
          recommendations.add(
            '🔥 High temperature detected. Evacuate immediately.',
          );
        } else if (d['temperature'] >= 35) {
          recommendations.add('⚠️ Temperature is high. Stay alert.');
        }

        // Gas
        if (d['gas'] >= 25) {
          recommendations.add(
            '☠️ Gas leak detected. Turn off supply and ventilate.',
          );
        } else if (d['gas'] >= 15) {
          recommendations.add('⚠️ Gas levels rising. Check for leaks.');
        }

        // Flood
        if (d['flood'] >= 4) {
          recommendations.add(
            '🌊 Flood danger detected. Move to higher ground.',
          );
        } else if (d['flood'] >= 2) {
          recommendations.add(
            '⚠️ Flood risk increasing. Monitor water levels.',
          );
        }

        // Vibration
        if (d['vibration'] >= 6) {
          recommendations.add(
            '🏚️ Strong vibrations detected. Evacuate immediately.',
          );
        } else if (d['vibration'] >= 3) {
          recommendations.add('⚠️ Unusual vibrations detected. Stay cautious.');
        }

        if (recommendations.isEmpty) {
          recommendations.add('✅ All conditions are normal.');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: recommendations.length,
          itemBuilder: (context, index) {
            return Card(
              elevation: 6,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  recommendations[index],
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
