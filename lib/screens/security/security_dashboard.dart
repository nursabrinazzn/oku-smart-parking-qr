import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../utils/app_strings.dart';
import '../../main.dart';

class SecurityDashboard extends StatelessWidget {
  const SecurityDashboard({super.key});

  String _getRtdbSlotKey(String slotId) {
    final number = int.tryParse(slotId.replaceAll(RegExp(r'[^0-9]'), ''));
    return number != null ? 'slot_$number' : slotId.toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> allSlots = ['OKU-01', 'OKU-02', 'OKU-03', 'OKU-04'];

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.tr('security_dashboard')),
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        actions: [
          const LanguageToggleButton(),
          IconButton(
            tooltip: AppStrings.tr('verify_plate'),
            icon: const Icon(Icons.search),
            onPressed: () => _showPlateVerificationDialog(context),
          ),
          IconButton(
            tooltip: AppStrings.tr('logout'),
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/role');
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              AppStrings.tr('realtime_monitoring'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('parking_sessions')
                  .where('status', isEqualTo: 'active')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final Map<String, Map<String, dynamic>> occupiedSlots = {};
                for (var doc in snapshot.data!.docs) {
                  final rawData = doc.data() as Map<String, dynamic>;
                  final slotId = rawData['slotId']?.toString();
                  if (slotId != null) {
                    occupiedSlots[slotId] = {
                      ...rawData,
                      'docId': doc.id,
                    };
                  }
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: allSlots.length,
                  itemBuilder: (context, index) {
                    final slotId = allSlots[index];
                    final isOccupied = occupiedSlots.containsKey(slotId);
                    final sessionData = occupiedSlots[slotId];

                    return Card(
                      elevation: 4,
                      color: isOccupied ? Colors.red.shade50 : Colors.green.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isOccupied ? Colors.red : Colors.green,
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isOccupied ? Icons.cancel : Icons.check_circle,
                              size: 30,
                              color: isOccupied ? Colors.red : Colors.green,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              slotId,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              isOccupied
                                  ? AppStrings.tr('occupied')
                                  : AppStrings.tr('vacant'),
                              style: TextStyle(
                                color: isOccupied ? Colors.red : Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const Divider(),
                            if (isOccupied && sessionData != null) ...[
                              Text(
                                '${AppStrings.tr('plate_label')}: ${sessionData['plateNumber'] ?? '-'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                sessionData['isManual'] == true
                                    ? AppStrings.tr('guest_manual')
                                    : AppStrings.tr('user_app'),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: sessionData['isManual'] == true
                                      ? Colors.orange
                                      : Colors.blue,
                                ),
                              ),
                              const Spacer(),
                              SizedBox(
                                width: double.infinity,
                                height: 32,
                                child: ElevatedButton(
                                  onPressed: () => _confirmCheckout(
                                    context,
                                    sessionData['docId'],
                                    slotId,
                                    sessionData['plateNumber']?.toString() ?? '-',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    AppStrings.tr('checkout_btn'),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ] else ...[
                              const Spacer(),
                              SizedBox(
                                width: double.infinity,
                                height: 35,
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      _showManualOverrideDialog(context, slotId),
                                  icon: const Icon(Icons.lock_open, size: 14),
                                  label: Text(
                                    AppStrings.tr('manual_open'),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showPlateVerificationDialog(BuildContext context) {
    final searchController = TextEditingController();
    String? resultMessage;
    bool? isValidUser;
    bool isSearching = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(AppStrings.tr('verify_plate')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: searchController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: AppStrings.tr('plate_number'),
                  hintText: 'e.g. W1234A',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (isSearching) const CircularProgressIndicator(),
              if (resultMessage != null && !isSearching)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (isValidUser == true)
                        ? Colors.green.shade50
                        : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: (isValidUser == true) ? Colors.green : Colors.red,
                    ),
                  ),
                  child: Text(
                    resultMessage!,
                    style: TextStyle(
                      color: (isValidUser == true)
                          ? Colors.green.shade900
                          : Colors.red.shade900,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppStrings.tr('close')),
            ),
            ElevatedButton(
              onPressed: isSearching
                  ? null
                  : () async {
                      final plate = searchController.text
                          .replaceAll(RegExp(r'\s+'), '')
                          .toUpperCase();
                      if (plate.isEmpty) return;

                      setDialogState(() {
                        isSearching = true;
                        resultMessage = null;
                      });

                      try {
                        final vehicleSnap = await FirebaseFirestore.instance
                            .collection('vehicles')
                            .where('plateNumber', isEqualTo: plate)
                            .get();

                        if (vehicleSnap.docs.isEmpty) {
                          setDialogState(() {
                            isValidUser = false;
                            resultMessage = AppStrings.isBM
                                ? '❌ Plat $plate TIDAK berdaftar dalam sistem.'
                                : '❌ Plate $plate is NOT registered in the system.';
                          });
                        } else {
                          final vData = vehicleSnap.docs.first.data();
                          final userId = vData['userId']?.toString() ?? '';
                          final userDoc = await FirebaseFirestore.instance
                              .collection('users')
                              .doc(userId)
                              .get();

                          if (!userDoc.exists) {
                            setDialogState(() {
                              isValidUser = false;
                              resultMessage = AppStrings.isBM
                                  ? '❌ Rekod pemilik tidak dijumpai.'
                                  : '❌ Owner record not found.';
                            });
                          } else {
                            final uData = userDoc.data()!;
                            final status = uData['status'] ?? 'pending';
                            final approved = status == 'approved';
                            setDialogState(() {
                              isValidUser = approved;
                              if (AppStrings.isBM) {
                                resultMessage = approved
                                    ? '✅ KENDERAAN OKU SAH\nPemilik: ${uData['name']}\nNo. OKU: ${uData['okuId']}\nKenderaan: ${vData['brand'] ?? ''} ${vData['color'] ?? ''}'
                                    : '⚠️ AKAUN BELUM DISAHKAN\nPemilik: ${uData['name']}\nStatus: ${status.toString().toUpperCase()}';
                              } else {
                                resultMessage = approved
                                    ? '✅ VERIFIED OKU VEHICLE\nOwner: ${uData['name']}\nOKU ID: ${uData['okuId']}\nVehicle: ${vData['brand'] ?? ''} ${vData['color'] ?? ''}'
                                    : '⚠️ UNAPPROVED ACCOUNT\nOwner: ${uData['name']}\nStatus: ${status.toString().toUpperCase()}';
                              }
                            });
                          }
                        }
                      } catch (e) {
                        setDialogState(() {
                          isValidUser = false;
                          resultMessage = 'Error: $e';
                        });
                      } finally {
                        setDialogState(() => isSearching = false);
                      }
                    },
              child: Text(AppStrings.tr('verify_btn')),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmCheckout(
    BuildContext parentContext,
    String docId,
    String slotId,
    String plateNumber,
  ) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: Text('${AppStrings.tr('checkout_btn')} $slotId?'),
        content: Text(
          AppStrings.tr('checkout_confirm').replaceAll('{plate}', plateNumber),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.tr('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await _checkoutSession(parentContext, docId, slotId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(
              AppStrings.tr('checkout_btn'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _checkoutSession(
    BuildContext context,
    String docId,
    String slotId,
  ) async {
    try {
      final rtdbKey = _getRtdbSlotKey(slotId);
      await rtdb.ref('parking_slots/$rtdbKey/is_occupied').set(false);

      await FirebaseFirestore.instance
          .collection('parking_sessions')
          .doc(docId)
          .update({
        'status': 'completed',
        'endTime': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.tr('checkout_msg')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showManualOverrideDialog(BuildContext parentContext, String slotId) {
    final plateController = TextEditingController();

    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: Text('${AppStrings.tr('manual_entry')}: $slotId'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.tr('enter_guest_details')),
            const SizedBox(height: 16),
            TextField(
              controller: plateController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: AppStrings.tr('plate_number'),
                hintText: 'e.g. ABC 1234',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.tr('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              final plate = plateController.text.trim().toUpperCase();
              if (plate.isEmpty) {
                ScaffoldMessenger.of(parentContext).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.tr('enter_plate')),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext);

              try {
                await FirebaseFirestore.instance.collection('parking_sessions').add({
                  'userId': 'GUEST',
                  'userEmail': 'Guest (Manual)',
                  'slotId': slotId,
                  'plateNumber': plate,
                  'status': 'active',
                  'startTime': FieldValue.serverTimestamp(),
                  'isManual': true,
                });

                final rtdbKey = _getRtdbSlotKey(slotId);
                await rtdb.ref('parking_slots/$rtdbKey/is_occupied').set(true);

                if (parentContext.mounted) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    SnackBar(
                      content: Text('$slotId → $plate'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (parentContext.mounted) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text(
              AppStrings.tr('open_gate'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}