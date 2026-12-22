import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_strings.dart';

class MyVehiclesScreen extends StatelessWidget {
  const MyVehiclesScreen({super.key});

  Future<void> _confirmAndDeleteVehicle(
    BuildContext context,
    String userId,
    String docId,
    String plateNumber,
  ) async {
    try {
      // Prevent deleting a vehicle currently in an active parking session
      final activeSession = await FirebaseFirestore.instance
          .collection('parking_sessions')
          .where('userId', isEqualTo: userId)
          .where('plateNumber', isEqualTo: plateNumber)
          .where('status', isEqualTo: 'active')
          .get();

      if (activeSession.docs.isNotEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppStrings.isBM
                    ? 'Tidak boleh memadam $plateNumber semasa sesi parkir masih aktif.'
                    : 'Cannot delete $plateNumber while it has an active parking session.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      if (!context.mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(AppStrings.tr('delete_vehicle')),
          content: Text(
            AppStrings.tr('delete_vehicle_msg').replaceAll('{plate}', plateNumber),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(AppStrings.tr('cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(
                AppStrings.tr('delete'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await FirebaseFirestore.instance.collection('vehicles').doc(docId).delete();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppStrings.isBM
                    ? '$plateNumber telah dipadam.'
                    : '$plateNumber removed.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.tr('my_vehicles')),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        actions: [
          const LanguageToggleButton(),
          IconButton(
            tooltip: AppStrings.tr('add_vehicle'),
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, '/add_vehicle'),
          ),
        ],
      ),
      body: user == null
          ? const Center(child: Text('Please log in to view vehicles.'))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('vehicles')
                  .where('userId', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final vehicles = snapshot.data!.docs;
                if (vehicles.isEmpty) {
                  return Center(child: Text(AppStrings.tr('no_vehicles')));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: vehicles.length,
                  itemBuilder: (context, index) {
                    final vehicle = vehicles[index].data() as Map<String, dynamic>;
                    final docId = vehicles[index].id;
                    final plate = vehicle['plateNumber']?.toString() ?? 'Unknown';
                    final brand = vehicle['brand']?.toString() ?? '';
                    final color = vehicle['color']?.toString() ?? '';
                    final subtitle = [brand, color]
                        .where((s) => s.isNotEmpty)
                        .join(' • ');

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              const Color(0xFF0D47A1).withOpacity(0.1),
                          child: const Icon(
                            Icons.directions_car,
                            color: Color(0xFF0D47A1),
                          ),
                        ),
                        title: Text(
                          plate,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmAndDeleteVehicle(
                            context,
                            user.uid,
                            docId,
                            plate,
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