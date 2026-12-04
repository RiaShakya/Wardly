
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const Color emerald = Color(0xFF087F5B);
const Color darkGreen = Color(0xFF102E25);
const Color pageColor = Color(0xFFF3F7F5);

class AdminWorkersScreen extends StatefulWidget {
  const AdminWorkersScreen({super.key});

  @override
  State<AdminWorkersScreen> createState() =>
      _AdminWorkersScreenState();
}

class _AdminWorkersScreenState extends State<AdminWorkersScreen> {
  String selectedStatus = 'All';
  String searchQuery = '';

  final List<String> statuses = [
    'All',
    'Active',
    'Inactive',
  ];

  String getWorkerName(Map<String, dynamic> data) {
    return (data['name'] ??
        data['fullName'] ??
        data['workerName'] ??
        'Unnamed Worker')
        .toString();
  }

  // The isActive field takes priority over older status fields.
  String getWorkerStatus(Map<String, dynamic> data) {
    if (data.containsKey('isActive')) {
      return data['isActive'] == false ? 'Inactive' : 'Active';
    }

    if (data.containsKey('active')) {
      return data['active'] == false ? 'Inactive' : 'Active';
    }

    final status =
    (data['status'] ?? '').toString().toLowerCase();

    return status == 'inactive' ? 'Inactive' : 'Active';
  }

  Future<void> toggleWorkerStatus(
      String id,
      String name,
      bool currentlyActive,
      ) async {
    final newStatus = !currentlyActive;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            newStatus ? 'Reactivate Worker?' : 'Deactivate Worker?',
            style: const TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            newStatus
                ? 'Are you sure you want to reactivate $name?'
                : 'Are you sure you want to deactivate $name?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                newStatus ? emerald : Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: Text(
                newStatus ? 'Reactivate' : 'Deactivate',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await FirebaseFirestore.instance
          .collection('workers')
          .doc(id)
          .update({
        'isActive': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? '$name has been reactivated.'
                : '$name has been deactivated.',
          ),
          backgroundColor: newStatus ? emerald : Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update worker status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('workers')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Error loading workers: ${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: emerald,
                ),
              );
            }

            final documents = snapshot.data?.docs ?? [];

            final workers = documents.where((doc) {
              final data =
              doc.data() as Map<String, dynamic>;

              final name = getWorkerName(data).toLowerCase();
              final email =
              (data['email'] ?? '').toString().toLowerCase();
              final status = getWorkerStatus(data);
              final query = searchQuery.toLowerCase();

              final matchesSearch =
                  name.contains(query) ||
                      email.contains(query) ||
                      doc.id.toLowerCase().contains(query);

              final matchesStatus =
                  selectedStatus == 'All' ||
                      selectedStatus == status;

              return matchesSearch && matchesStatus;
            }).toList();

            final total = documents.length;

            final active = documents.where((doc) {
              return getWorkerStatus(
                doc.data() as Map<String, dynamic>,
              ) ==
                  'Active';
            }).length;

            final inactive = documents.where((doc) {
              return getWorkerStatus(
                doc.data() as Map<String, dynamic>,
              ) ==
                  'Inactive';
            }).length;

            return Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      const Text(
                        'Worker Overview',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: darkGreen,
                        ),
                      ),
                      const SizedBox(height: 13),

                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.65,
                        children: [
                          _summaryCard(
                            'Total Workers',
                            total,
                            Icons.groups,
                          ),
                          _summaryCard(
                            'Active',
                            active,
                            Icons.verified_user,
                          ),
                          _summaryCard(
                            'Inactive',
                            inactive,
                            Icons.person_off,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Manage Workers',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: darkGreen,
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value.trim();
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search workers...',
                          prefixIcon: const Icon(
                            Icons.search,
                            color: emerald,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE4ECE7),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: statuses.map((status) {
                            final selected =
                                selectedStatus == status;

                            return Padding(
                              padding:
                              const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(status),
                                selected: selected,
                                selectedColor: emerald,
                                backgroundColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : darkGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) {
                                  setState(() {
                                    selectedStatus = status;
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      if (workers.isEmpty)
                        _emptyState()
                      else
                        ...workers.map((doc) {
                          final data =
                          doc.data() as Map<String, dynamic>;

                          return _workerCard(doc.id, data);
                        }),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 14, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [darkGreen, Color(0xFF176B45)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 5),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WARDLY  /  ADMINISTRATION',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Worker Management',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'View and manage field workers',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.badge_outlined,
            color: Colors.white,
            size: 34,
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
      String title,
      int count,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE4ECE7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: emerald, size: 22),
              Text(
                count.toString(),
                style: const TextStyle(
                  color: darkGreen,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF52645B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _workerCard(
      String id,
      Map<String, dynamic> data,
      ) {
    final name = getWorkerName(data);
    final status = getWorkerStatus(data);

    final email = data['email']?.toString() ?? 'Not provided';
    final phone = data['phone']?.toString() ?? 'Not provided';
    final municipality =
        data['municipality']?.toString() ?? 'Not assigned';
    final ward = data['wardNumber']?.toString() ?? 'Not assigned';

    final isActive = status == 'Active';
    final statusColor = isActive ? emerald : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE4ECE7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE2F1E9),
                child: Icon(
                  Icons.person,
                  color: emerald,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: darkGreen,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          _workerInfo(Icons.email_outlined, email),
          const SizedBox(height: 7),
          _workerInfo(Icons.phone_outlined, phone),
          const SizedBox(height: 7),
          _workerInfo(Icons.location_city, municipality),
          const SizedBox(height: 7),
          _workerInfo(Icons.location_on_outlined, 'Ward $ward'),
          const SizedBox(height: 7),
          _workerInfo(Icons.fingerprint, 'ID: $id'),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                toggleWorkerStatus(
                  id,
                  name,
                  isActive,
                );
              },
              icon: Icon(
                isActive
                    ? Icons.person_off_outlined
                    : Icons.person_add_alt_1,
                size: 18,
              ),
              label: Text(
                isActive
                    ? 'Deactivate Worker'
                    : 'Reactivate Worker',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor:
                isActive ? Colors.red : emerald,
                side: BorderSide(
                  color: isActive ? Colors.red : emerald,
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _workerInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: emerald),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF66766D),
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 48,
            color: Color(0xFF9AAFA3),
          ),
          SizedBox(height: 12),
          Text(
            'No workers found',
            style: TextStyle(
              color: darkGreen,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Worker records will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF7B8B82),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
