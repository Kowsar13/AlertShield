import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'profile.dart';
import 'public_alerts.dart';
import 'ai_screen.dart';

class DashboardScreen extends StatefulWidget {
  final ValueNotifier<ThemeMode> themeNotifier;

  const DashboardScreen({super.key, required this.themeNotifier});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const SensorDashboard(),
      const PublicAlertsScreen(),
      const AIRecommendationScreen(),
      ProfileScreen(themeNotifier: widget.themeNotifier),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('AlertShield'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: screens[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.public), label: 'Alerts'),
          BottomNavigationBarItem(icon: Icon(Icons.psychology), label: 'AI'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

/* ================= DASHBOARD ================= */

class SensorDashboard extends StatelessWidget {
  const SensorDashboard({super.key});

  Color getColor({
    required int value,
    required int warning,
    required int danger,
  }) {
    if (value >= danger) return Colors.red;
    if (value >= warning) return Colors.orange;
    return Colors.green;
  }

  Widget sensorCard(String title, int value, Color color) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: color,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('thresholds')
          .doc('default')
          .snapshots(),
      builder: (context, thresholdSnap) {
        if (!thresholdSnap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final t = thresholdSnap.data!.data() as Map<String, dynamic>;

        // ✅ SAFE DEFAULTS
        final tempW = t['temp_warning'] ?? 35;
        final tempD = t['temp_danger'] ?? 40;
        final gasW = t['gas_warning'] ?? 15;
        final gasD = t['gas_danger'] ?? 25;
        final floodW = t['flood_warning'] ?? 2;
        final floodD = t['flood_danger'] ?? 4;
        final vibW = t['vibration_warning'] ?? 3;
        final vibD = t['vibration_danger'] ?? 6;

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('sensors')
              .doc('live')
              .snapshots(),
          builder: (context, sensorSnap) {
            if (!sensorSnap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final d = sensorSnap.data!;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    sensorCard(
                      'Temperature',
                      d['temperature'],
                      getColor(
                        value: d['temperature'],
                        warning: tempW,
                        danger: tempD,
                      ),
                    ),
                    sensorCard(
                      'Gas',
                      d['gas'],
                      getColor(value: d['gas'], warning: gasW, danger: gasD),
                    ),
                    sensorCard(
                      'Flood',
                      d['flood'],
                      getColor(
                        value: d['flood'],
                        warning: floodW,
                        danger: floodD,
                      ),
                    ),
                    sensorCard(
                      'Vibration',
                      d['vibration'],
                      getColor(
                        value: d['vibration'],
                        warning: vibW,
                        danger: vibD,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                const Text(
                  'Alert History',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('alert_history')
                      .orderBy('time', descending: true)
                      .snapshots(),
                  builder: (context, historySnap) {
                    if (!historySnap.hasData) {
                      return const CircularProgressIndicator();
                    }
                    if (historySnap.data!.docs.isEmpty) {
                      return const Text('No alerts recorded');
                    }
                    return Column(
                      children: historySnap.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.warning,
                              color: Colors.red,
                            ),
                            title: Text('${data['type']} - ${data['level']}'),
                            subtitle: Text(data['message']),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
