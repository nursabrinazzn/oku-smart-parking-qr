import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../utils/app_strings.dart';
import '../../main.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  final _authService = AuthService();
  String _userName = 'User';
  String _accountStatus = 'approved';
  bool _isLoading = true;
  bool _isCheckingOut = false;

  String _getRtdbSlotKey(String slotId) {
    final number = int.tryParse(slotId.replaceAll(RegExp(r'[^0-9]'), ''));
    return number != null ? 'slot_$number' : slotId.toLowerCase();
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data() as Map<String, dynamic>;
          _userName = data['name'] ?? 'User';
          _accountStatus = data['status'] ?? 'approved';
        }
      }
    } catch (e) {
      debugPrint('Failed to load user data: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleCheckOut(String docId, String slotId) async {
    if (_isCheckingOut) return;
    setState(() => _isCheckingOut = true);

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

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.tr('checkout_msg')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCheckingOut = false);
      }
    }
  }

  Widget _buildStatusBadge() {
    final bool isApproved = _accountStatus == 'approved';
    final bool isRejected = _accountStatus == 'rejected';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isApproved
            ? Colors.green.shade100
            : (isRejected ? Colors.red.shade100 : Colors.orange.shade100),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isApproved
            ? AppStrings.tr('verified')
            : (isRejected
                ? AppStrings.tr('rejected')
                : AppStrings.tr('pending_approval')),
        style: TextStyle(
          color: isApproved
              ? Colors.green
              : (isRejected ? Colors.red : Colors.orange.shade800),
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.tr('dashboard')),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        actions: [
          const LanguageToggleButton(),
          IconButton(
            tooltip: AppStrings.tr('logout'),
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _authService.logout();
              if (mounted) Navigator.pushReplacementNamed(context, '/role');
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 35,
                            backgroundColor: Color(0xFF0D47A1),
                            child: Icon(Icons.person, size: 40, color: Colors.white),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${AppStrings.tr('welcome_user')}, $_userName!',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                _buildStatusBadge(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (user != null)
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('parking_sessions')
                          .where('userId', isEqualTo: user.uid)
                          .where('status', isEqualTo: 'active')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const SizedBox();
                        }

                        var session = snapshot.data!.docs.first.data()
                            as Map<String, dynamic>;
                        String docId = snapshot.data!.docs.first.id;
                        String slotId = session['slotId']?.toString() ?? 'OKU-01';

                        return Card(
                          color: Colors.green.shade50,
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: Colors.green.shade300, width: 2),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.local_parking,
                                      color: Colors.green,
                                      size: 30,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${AppStrings.tr('parking_at')} $slotId',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          Text(
                                            '${AppStrings.tr('vehicle')}: ${session['plateNumber'] ?? '-'}',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _isCheckingOut
                                        ? null
                                        : () => _handleCheckOut(docId, slotId),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    child: _isCheckingOut
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(
                                            AppStrings.tr('check_out'),
                                            style: const TextStyle(color: Colors.white),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.1,
                      children: [
                        _buildMenuItem(
                          context,
                          icon: Icons.qr_code_scanner,
                          label: AppStrings.tr('scan_qr'),
                          color: Colors.orange,
                          route: '/qr_scanner',
                        ),
                        _buildMenuItem(
                          context,
                          icon: Icons.directions_car,
                          label: AppStrings.tr('my_vehicles'),
                          color: Colors.blue,
                          route: '/my_vehicles',
                        ),
                        _buildMenuItem(
                          context,
                          icon: Icons.add_circle,
                          label: AppStrings.tr('add_vehicle'),
                          color: Colors.green,
                          route: '/add_vehicle',
                        ),
                        _buildMenuItem(
                          context,
                          icon: Icons.history,
                          label: AppStrings.tr('history'),
                          color: Colors.purple,
                          route: '/history',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required String route,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, size: 35, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}