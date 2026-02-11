import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PublicAlertsScreen extends StatefulWidget {
  const PublicAlertsScreen({super.key});

  @override
  State<PublicAlertsScreen> createState() => _PublicAlertsScreenState();
}

class _PublicAlertsScreenState extends State<PublicAlertsScreen> {
  String selectedArea = 'Dhaka';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownButton<String>(
            value: selectedArea,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: 'Dhaka', child: Text('Dhaka')),
              DropdownMenuItem(value: 'Sylhet', child: Text('Sylhet')),
              DropdownMenuItem(value: 'Khulna', child: Text('Khulna')),
            ],
            onChanged: (value) {
              setState(() {
                selectedArea = value!;
              });
            },
          ),
        ),
        Expanded(
          child: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('public_alerts')
                .doc(selectedArea)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Center(child: Text('No public alerts available'));
              }

              final data = snapshot.data!.data() as Map<String, dynamic>;
              final message = data['message'] ?? 'No message provided';

              return Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  color: isDark ? Colors.red.shade800 : Colors.red.shade100,
                  elevation: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      message,
                      style: TextStyle(
                        fontSize: 18,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
