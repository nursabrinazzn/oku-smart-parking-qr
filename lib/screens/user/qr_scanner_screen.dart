import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/app_strings.dart';
import '../../main.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );
  bool _isProcessing = false;

  static const List<String> _validSlots = ['OKU-01', 'OKU-02', 'OKU-03', 'OKU-04'];

  String _getRtdbSlotKey(String slotId) {
    final number = int.tryParse(slotId.replaceAll(RegExp(r'[^0-9]'), ''));
    return number != null ? 'slot_$number' : slotId.toLowerCase();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? qrData = barcodes.first.rawValue;
    if (qrData == null || qrData.trim().isEmpty) return;

    setState(() => _isProcessing = true);
    await _processParkingSession(qrData.trim().toUpperCase());
  }

  Future<void> _processParkingSession(String slotId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showError('You are not logged in.');
      return;
    }

    if (!_validSlots.contains(slotId)) {
      _showError(AppStrings.tr('invalid_qr').replaceAll('{slot}', slotId));
      return;
    }

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (userDoc.exists && userDoc.data() != null) {
        final status = userDoc.data()!['status']?.toString() ?? 'pending';
        if (status != 'approved') {
          _showError(
            status == 'rejected'
                ? AppStrings.tr('account_rejected')
                : AppStrings.tr('not_approved'),
          );
          return;
        }
      }

      var activeSessionQuery = await FirebaseFirestore.instance
          .collection('parking_sessions')
          .where('userId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'active')
          .get();

      if (activeSessionQuery.docs.isNotEmpty) {
        _showError(AppStrings.tr('already_parked'));
        return;
      }

      var slotOccupiedQuery = await FirebaseFirestore.instance
          .collection('parking_sessions')
          .where('slotId', isEqualTo: slotId)
          .where('status', isEqualTo: 'active')
          .get();

      if (slotOccupiedQuery.docs.isNotEmpty) {
        _showError(AppStrings.tr('slot_occupied').replaceAll('{slot}', slotId));
        return;
      }

      var vehicleQuery = await FirebaseFirestore.instance
          .collection('vehicles')
          .where('userId', isEqualTo: user.uid)
          .get();

      if (vehicleQuery.docs.isEmpty) {
        _showError(AppStrings.tr('no_vehicle_reg'));
        return;
      }

      if (!mounted) return;
      _showVehicleSelectionDialog(user, slotId, vehicleQuery.docs);
    } catch (e) {
      _showError('Error: $e');
    }
  }

  void _showVehicleSelectionDialog(
    User user,
    String slotId,
    List<QueryDocumentSnapshot> vehicles,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('${AppStrings.tr('select_vehicle')} ($slotId)'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: vehicles.length,
              itemBuilder: (context, index) {
                var v = vehicles[index].data() as Map<String, dynamic>;
                final plate = v['plateNumber']?.toString() ?? 'Unknown';
                return ListTile(
                  leading: const Icon(Icons.directions_car, color: Color(0xFF0D47A1)),
                  title: Text(plate),
                  subtitle: Text('${v['brand'] ?? ''} - ${v['color'] ?? ''}'),
                  onTap: () async {
                    Navigator.pop(dialogContext);
                    await _startParkingSession(user, slotId, plate);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                if (mounted) {
                  setState(() => _isProcessing = false);
                }
              },
              child: Text(AppStrings.tr('cancel')),
            ),
          ],
        );
      },
    );
  }

  Future<void> _startParkingSession(
    User user,
    String slotId,
    String plateNumber,
  ) async {
    try {
      await FirebaseFirestore.instance.collection('parking_sessions').add({
        'userId': user.uid,
        'userEmail': user.email,
        'slotId': slotId,
        'plateNumber': plateNumber,
        'status': 'active',
        'startTime': FieldValue.serverTimestamp(),
      });

      final rtdbKey = _getRtdbSlotKey(slotId);
      await rtdb.ref('parking_slots/$rtdbKey/is_occupied').set(true);

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            title: Text(AppStrings.tr('gate_opening')),
            content: Text(
              AppStrings.tr('session_started')
                  .replaceAll('{slot}', slotId)
                  .replaceAll('{plate}', plateNumber),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.pop(context);
                },
                child: Text(AppStrings.tr('ok')),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      _showError('Error: $e');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _isProcessing = false);
      });
    }
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.tr('scan_qr_title')),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        actions: [
          const LanguageToggleButton(),
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => cameraController.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => cameraController.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: _onDetect,
            errorBuilder: (context, error) {
              return ColoredBox(
                color: const Color(0xFF101820),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.videocam_off, color: Colors.red, size: 54),
                        const SizedBox(height: 12),
                        Text(
                          'Camera Error: ${error.errorCode.name}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          error.errorDetails?.message ??
                              'Please allow Camera permission in App Settings.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        if (error.errorDetails?.code case final String code) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Error code: $code',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => cameraController.start(),
                          icon: const Icon(Icons.refresh),
                          label: Text(AppStrings.tr('retry_camera')),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          if (!_isProcessing)
            Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green, width: 4),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          if (_isProcessing)
            Container(
              color: Colors.black.withOpacity(0.7),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.tr('processing'),
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            bottom: 40,
            left: 16,
            right: 16,
            child: Text(
              AppStrings.tr('point_camera'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                backgroundColor: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}