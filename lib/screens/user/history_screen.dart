import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../utils/app_strings.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.tr('parking_history')),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        actions: const [LanguageToggleButton()],
      ),
      body: user == null
          ? const Center(child: Text('Please log in to view history.'))
          : StreamBuilder<QuerySnapshot>(
              // Avoids Firestore composite index requirement by sorting client-side
              stream: FirebaseFirestore.instance
                  .collection('parking_sessions')
                  .where('userId', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final sessions = snapshot.data!.docs.toList();
                if (sessions.isEmpty) {
                  return Center(child: Text(AppStrings.tr('no_history')));
                }

                // Sort newest first safely
                sessions.sort((a, b) {
                  final tA =
                      (a.data() as Map<String, dynamic>)['startTime'] as Timestamp?;
                  final tB =
                      (b.data() as Map<String, dynamic>)['startTime'] as Timestamp?;
                  if (tA == null && tB == null) return 0;
                  if (tA == null) return 1;
                  if (tB == null) return -1;
                  return tB.compareTo(tA);
                });

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final data = sessions[index].data() as Map<String, dynamic>;
                    final slotId = data['slotId']?.toString() ?? 'Unknown';
                    final plate = data['plateNumber']?.toString() ?? 'Unknown';
                    final status = data['status']?.toString() ?? 'completed';
                    final isActive = status == 'active';

                    final Timestamp? start = data['startTime'];
                    final Timestamp? end = data['endTime'];

                    final startStr = start != null
                        ? DateFormat('dd MMM yyyy, hh:mm a').format(start.toDate())
                        : (AppStrings.isBM ? 'Menunggu masa...' : 'Pending timestamp');
                    final endStr = end != null
                        ? DateFormat('hh:mm a').format(end.toDate())
                        : null;

                    final inLabel = AppStrings.isBM ? 'Masuk' : 'In';
                    final outLabel = AppStrings.isBM ? 'Keluar' : 'Out';
                    final slotLabel = AppStrings.isBM ? 'Petak' : 'Slot';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isActive
                              ? Colors.green.shade100
                              : Colors.blue.shade100,
                          child: Icon(
                            isActive ? Icons.access_time : Icons.check_circle,
                            color: isActive ? Colors.green : Colors.blue,
                          ),
                        ),
                        title: Text(
                          '$slotLabel $slotId - $plate',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          endStr != null
                              ? '$inLabel: $startStr\n$outLabel: $endStr'
                              : '$inLabel: $startStr',
                        ),
                        isThreeLine: endStr != null,
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.green.shade100
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isActive
                                ? AppStrings.tr('active')
                                : AppStrings.tr('completed'),
                            style: TextStyle(
                              color: isActive
                                  ? Colors.green
                                  : Colors.grey.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}