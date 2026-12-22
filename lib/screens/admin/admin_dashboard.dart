import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/auth_service.dart';
import '../../utils/file_downloader.dart';
import 'qr_generator_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  // Parking Logs filter state
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;
  String? selectedSlot;
  bool _isExporting = false;

  // Registered Users filter state
  String _userSearchQuery = '';
  String _userStatusFilter = 'all'; // all, approved, pending, rejected

  final List<String> months = [
    'All Months',
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  late final List<int> years = List.generate(
    5,
    (index) => DateTime.now().year - 2 + index,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Slot QR Codes',
            icon: const Icon(Icons.qr_code),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const QRGeneratorScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(
                  context,
                  kIsWeb ? '/login' : '/role',
                  arguments: kIsWeb ? 'Administrator' : null,
                );
              }
            },
          ),
        ],
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Pending Approvals', icon: Icon(Icons.how_to_reg)),
                Tab(text: 'Registered Users', icon: Icon(Icons.badge)),
                Tab(text: 'Parking Logs', icon: Icon(Icons.analytics)),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildPendingUsersTab(),
                  _buildRegisteredUsersTab(),
                  _buildLogsAndAnalyticsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= TAB 1: PENDING USERS =================
  Widget _buildPendingUsersTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('status', isEqualTo: 'pending')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error loading users: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final pendingUsers = snapshot.data!.docs;
        if (pendingUsers.isEmpty) {
          return const Center(child: Text('No pending registrations.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: pendingUsers.length,
          itemBuilder: (context, index) {
            final user = pendingUsers[index].data() as Map<String, dynamic>;
            final uid = pendingUsers[index].id;
            final cardUrl = user['okuCardUrl']?.toString() ?? '';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(child: Icon(Icons.person)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user['name'] ?? 'Unknown',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text('OKU ID: ${user['okuId'] ?? '-'} • Phone: ${user['phone'] ?? '-'}'),
                              Text('Email: ${user['email'] ?? '-'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (cardUrl.isNotEmpty)
                      Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            cardUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (c, e, s) =>
                                const Center(child: Text('Image Error')),
                          ),
                        ),
                      )
                    else
                      const Text(
                        'No OKU card uploaded.',
                        style: TextStyle(color: Colors.red),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          onPressed: () => _updateUserStatus(uid, 'approved'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          child: const Text(
                            'Approve',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => _updateUserStatus(uid, 'rejected'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text(
                            'Reject',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _updateUserStatus(String uid, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'status': status});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User $status successfully.'),
            backgroundColor: status == 'approved' ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update user: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ================= TAB 2: REGISTERED USERS LOG =================
  Widget _buildRegisteredUsersTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by Name, OKU ID, or Email...',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (val) =>
                      setState(() => _userSearchQuery = val.trim().toLowerCase()),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _userStatusFilter,
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('All Status')),
                  DropdownMenuItem(value: 'approved', child: Text('Approved')),
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
                ],
                onChanged: (val) => setState(() => _userStatusFilter = val!),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.download),
                label: const Text('Export Users CSV'),
                onPressed: _downloadRegisteredUsersCSV,
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where('role', isEqualTo: 'user')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              var users = snapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final status = data['status']?.toString() ?? 'pending';
                if (_userStatusFilter != 'all' && status != _userStatusFilter) {
                  return false;
                }
                if (_userSearchQuery.isNotEmpty) {
                  final name = (data['name'] ?? '').toString().toLowerCase();
                  final okuId = (data['okuId'] ?? '').toString().toLowerCase();
                  final email = (data['email'] ?? '').toString().toLowerCase();
                  return name.contains(_userSearchQuery) ||
                      okuId.contains(_userSearchQuery) ||
                      email.contains(_userSearchQuery);
                }
                return true;
              }).toList();

              // Sort newest registered first
              users.sort((a, b) {
                final tA = (a.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
                final tB = (b.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
                if (tA == null && tB == null) return 0;
                if (tA == null) return 1;
                if (tB == null) return -1;
                return tB.compareTo(tA);
              });

              if (users.isEmpty) {
                return const Center(child: Text('No registered users found.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final data = users[index].data() as Map<String, dynamic>;
                  final uid = users[index].id;
                  final status = data['status']?.toString() ?? 'pending';
                  final createdAt = data['createdAt'] as Timestamp?;
                  final regDate = createdAt != null
                      ? DateFormat('dd MMM yyyy, hh:mm a').format(createdAt.toDate())
                      : 'Unknown date';

                  final Color statusColor = status == 'approved'
                      ? Colors.green
                      : (status == 'rejected' ? Colors.red : Colors.orange);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: statusColor.withOpacity(0.15),
                        child: Icon(Icons.person, color: statusColor),
                      ),
                      title: Text(
                        '${data['name'] ?? 'Unknown'} (${data['okuId'] ?? '-'})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Email: ${data['email'] ?? '-'} • Phone: ${data['phone'] ?? '-'}\nRegistered: $regDate',
                      ),
                      isThreeLine: true,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      onTap: () => _showUserDetailsDialog(uid, data),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showUserDetailsDialog(String uid, Map<String, dynamic> user) {
    final cardUrl = user['okuCardUrl']?.toString() ?? '';
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(user['name'] ?? 'User Details'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('OKU ID: ${user['okuId'] ?? '-'}'),
                Text('Email: ${user['email'] ?? '-'}'),
                Text('Phone: ${user['phone'] ?? '-'}'),
                Text('Status: ${(user['status'] ?? 'pending').toString().toUpperCase()}'),
                const SizedBox(height: 12),
                const Text(
                  'Registered Vehicles:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                FutureBuilder<QuerySnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('vehicles')
                      .where('userId', isEqualTo: uid)
                      .get(),
                  builder: (context, snap) {
                    if (!snap.hasData) return const Text('Loading vehicles...');
                    if (snap.data!.docs.isEmpty) {
                      return const Text('No vehicles registered.');
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: snap.data!.docs.map((doc) {
                        final v = doc.data() as Map<String, dynamic>;
                        return Text(
                          '• ${v['plateNumber']} (${v['brand'] ?? ''} ${v['color'] ?? ''})',
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 12),
                if (cardUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      cardUrl,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadRegisteredUsersCSV() async {
    if (!kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV export is only available on the Admin Web version.'),
        ),
      );
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'user')
          .get();

      final List<List<dynamic>> rows = [
        ['UID', 'Name', 'OKU ID', 'Email', 'Phone', 'Status', 'Registered Date'],
      ];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status']?.toString() ?? 'pending';
        if (_userStatusFilter != 'all' && status != _userStatusFilter) continue;

        final createdAt = data['createdAt'] as Timestamp?;
        final dateStr = createdAt != null
            ? DateFormat('yyyy-MM-dd HH:mm').format(createdAt.toDate())
            : '-';

        rows.add([
          doc.id,
          data['name'] ?? '-',
          data['okuId'] ?? '-',
          data['email'] ?? '-',
          data['phone'] ?? '-',
          status,
          dateStr,
        ]);
      }

      final csvData = const ListToCsvConverter().convert(rows);
      final bytes = utf8.encode(csvData);
      final fileName = 'oku_registered_users_${_userStatusFilter}.csv';
      downloadFileWeb(bytes, fileName, 'text/csv;charset=utf-8;');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Downloaded $fileName')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ================= TAB 3: PARKING LOGS & ANALYTICS =================
  bool _matchesDateFilter(Map<String, dynamic> data) {
    if (data['startTime'] == null) return false;
    final date = (data['startTime'] as Timestamp).toDate();
    if (date.year != selectedYear) return false;
    if (selectedMonth != 0 && date.month != selectedMonth) return false;
    return true;
  }

  Widget _buildLogsAndAnalyticsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              DropdownButton<int>(
                value: selectedMonth,
                items: List.generate(months.length, (index) {
                  return DropdownMenuItem(
                    value: index,
                    child: Text(months[index]),
                  );
                }),
                onChanged: (val) => setState(() {
                  selectedMonth = val!;
                  selectedSlot = null;
                }),
              ),
              const SizedBox(width: 12),
              DropdownButton<int>(
                value: selectedYear,
                items: years.map((year) {
                  return DropdownMenuItem(
                    value: year,
                    child: Text(year.toString()),
                  );
                }).toList(),
                onChanged: (val) => setState(() {
                  selectedYear = val!;
                  selectedSlot = null;
                }),
              ),
              const Spacer(),
              ElevatedButton.icon(
                icon: _isExporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download),
                label: const Text('Export Logs CSV'),
                onPressed: _isExporting ? null : _downloadReportAsCSV,
              ),
            ],
          ),
        ),
        if (selectedSlot != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              children: [
                Text(
                  'Filtering by: $selectedSlot',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => setState(() => selectedSlot = null),
                  icon: const Icon(Icons.clear, size: 16),
                  label: const Text('Clear Filter'),
                ),
              ],
            ),
          ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('parking_sessions')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error loading logs: ${snapshot.error}'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              var filteredLogs = snapshot.data!.docs.where((doc) {
                return _matchesDateFilter(doc.data() as Map<String, dynamic>);
              }).toList();

              filteredLogs.sort((a, b) {
                final tA = ((a.data() as Map<String, dynamic>)['startTime'] as Timestamp).toDate();
                final tB = ((b.data() as Map<String, dynamic>)['startTime'] as Timestamp).toDate();
                return tB.compareTo(tA);
              });

              final Map<String, int> slotUsage = {};
              for (var doc in filteredLogs) {
                final slot = (doc.data() as Map<String, dynamic>)['slotId']?.toString() ?? 'Unknown';
                slotUsage[slot] = (slotUsage[slot] ?? 0) + 1;
              }
              final slotKeys = slotUsage.keys.toList()..sort();

              if (selectedSlot != null) {
                filteredLogs = filteredLogs.where((doc) {
                  return (doc.data() as Map<String, dynamic>)['slotId'] == selectedSlot;
                }).toList();
              }

              return Column(
                children: [
                  if (slotKeys.isNotEmpty)
                    Container(
                      height: 200,
                      padding: const EdgeInsets.all(16),
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          barTouchData: BarTouchData(
                            touchCallback: (FlTouchEvent event, barTouchResponse) {
                              if (event is! FlTapUpEvent ||
                                  barTouchResponse == null ||
                                  barTouchResponse.spot == null) {
                                return;
                              }
                              final idx = barTouchResponse.spot!.touchedBarGroupIndex;
                              if (idx < 0 || idx >= slotKeys.length) return;
                              final clickedSlot = slotKeys[idx];
                              setState(() {
                                selectedSlot =
                                    selectedSlot == clickedSlot ? null : clickedSlot;
                              });
                            },
                          ),
                          barGroups: List.generate(slotKeys.length, (index) {
                            final key = slotKeys[index];
                            final isSelected = selectedSlot == key;
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: slotUsage[key]!.toDouble(),
                                  color: isSelected ? Colors.orange : Colors.blue,
                                  width: 22,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            );
                          }),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final idx = value.toInt();
                                  if (idx < 0 || idx >= slotKeys.length) {
                                    return const SizedBox();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      slotKeys[idx],
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: true, reservedSize: 28),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                        ),
                      ),
                    ),
                  const Divider(),
                  if (filteredLogs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text('No logs found for this selection.'),
                    ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredLogs.length,
                      itemBuilder: (context, index) {
                        final log = filteredLogs[index].data() as Map<String, dynamic>;
                        final isActive = log['status'] == 'active';

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: ListTile(
                            leading: Icon(
                              log['isManual'] == true
                                  ? Icons.security
                                  : Icons.local_parking,
                              color: log['isManual'] == true
                                  ? Colors.orange
                                  : Colors.blue,
                            ),
                            title: Text(
                              'Slot: ${log['slotId'] ?? '-'} | Plate: ${log['plateNumber'] ?? '-'}',
                            ),
                            subtitle: Text('User: ${log['userEmail'] ?? '-'}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  isActive ? 'PARKED' : 'COMPLETED',
                                  style: TextStyle(
                                    color: isActive ? Colors.green : Colors.grey,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('dd MMM, hh:mm a').format(
                                    (log['startTime'] as Timestamp).toDate(),
                                  ),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _downloadReportAsCSV() async {
    if (!kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV export is only available on the Admin Web version.'),
        ),
      );
      return;
    }

    setState(() => _isExporting = true);
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('parking_sessions')
          .get();

      final matchingDocs = snapshot.docs.where((doc) {
        final data = doc.data();
        if (!_matchesDateFilter(data)) return false;
        if (selectedSlot != null && data['slotId'] != selectedSlot) return false;
        return true;
      }).toList();

      if (matchingDocs.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No logs to export for the selected filter.')),
          );
        }
        return;
      }

      matchingDocs.sort((a, b) {
        final tA = (a.data()['startTime'] as Timestamp).toDate();
        final tB = (b.data()['startTime'] as Timestamp).toDate();
        return tB.compareTo(tA);
      });

      final List<List<dynamic>> rows = [
        ['Session ID', 'Slot', 'Plate', 'User', 'Status', 'Start Time', 'End Time'],
      ];

      for (var doc in matchingDocs) {
        final data = doc.data();
        final start = data['startTime'] != null
            ? DateFormat('yyyy-MM-dd HH:mm').format((data['startTime'] as Timestamp).toDate())
            : '-';
        final end = data['endTime'] != null
            ? DateFormat('yyyy-MM-dd HH:mm').format((data['endTime'] as Timestamp).toDate())
            : '-';

        rows.add([
          doc.id,
          data['slotId'] ?? '-',
          data['plateNumber'] ?? '-',
          data['userEmail'] ?? '-',
          data['status'] ?? '-',
          start,
          end,
        ]);
      }

      final csvData = const ListToCsvConverter().convert(rows);
      final bytes = utf8.encode(csvData);

      final monthLabel = months[selectedMonth].replaceAll(' ', '_');
      final slotSuffix = selectedSlot != null ? '_$selectedSlot' : '';
      final fileName = 'oku_parking_${monthLabel}_$selectedYear$slotSuffix.csv';

      downloadFileWeb(bytes, fileName, 'text/csv;charset=utf-8;');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Downloaded $fileName')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }
}