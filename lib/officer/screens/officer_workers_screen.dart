
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OfficerWorkersScreen extends StatefulWidget {
  const OfficerWorkersScreen({super.key});

  @override
  State<OfficerWorkersScreen> createState() =>
      _OfficerWorkersScreenState();
}

class _OfficerWorkersScreenState extends State<OfficerWorkersScreen> {
  static const Color green = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF102E25);

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String? _officerId = FirebaseAuth.instance.currentUser?.uid;

  String _searchText = '';

  Future<DocumentSnapshot<Map<String, dynamic>>> _getOfficer() async {
    if (_officerId == null) {
      throw Exception('No logged-in officer found.');
    }

    return _firestore.collection('officers').doc(_officerId).get();
  }

  Future<void> _changeAssignment({
    required String workerId,
    required bool assign,
  }) async {
    if (_officerId == null) return;

    try {
      await _firestore.collection('workers').doc(workerId).update({
        'assignedOfficerId': assign ? _officerId : null,
        'assignedAt':
        assign ? FieldValue.serverTimestamp() : null,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            assign
                ? 'Worker assigned successfully.'
                : 'Worker unassigned successfully.',
          ),
          backgroundColor: green,
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'permission-denied'
                ? 'Permission denied. Check your Firestore rules and worker ward details.'
                : 'Unable to update assignment: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final mutedColor =
        theme.textTheme.bodySmall?.color ??
            theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Workers'),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: textColor,
        elevation: 0,
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: _getOfficer(),
        builder: (context, officerSnapshot) {
          if (officerSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: green),
            );
          }

          if (officerSnapshot.hasError ||
              !officerSnapshot.hasData ||
              !officerSnapshot.data!.exists) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Unable to load your officer profile. '
                      'Please try again or contact the administrator.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final officerData = officerSnapshot.data!.data()!;
          final municipality =
              officerData['municipality']?.toString() ?? '';
          final wardNumber =
              officerData['wardNumber']?.toString() ?? '';
          final approved = officerData['approved'] == true;

          if (!approved) {
            return const Center(
              child: Text(
                'Your officer account is not approved yet.',
              ),
            );
          }

          if (municipality.isEmpty || wardNumber.isEmpty) {
            return const Center(
              child: Text(
                'Your municipality or ward assignment is missing.',
              ),
            );
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [darkGreen, green],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: Colors.white,
                      size: 27,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOUR ASSIGNED AREA',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '$municipality • Ward $wardNumber',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (value) {
                    setState(() => _searchText = value.trim().toLowerCase());
                  },
                  decoration: InputDecoration(
                    hintText: 'Search workers by name or email',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _firestore
                      .collection('workers')
                      .where('municipality', isEqualTo: municipality)
                      .where('wardNumber', isEqualTo: wardNumber)
                      .snapshots(),
                  builder: (context, workerSnapshot) {
                    if (workerSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: green),
                      );
                    }

                    if (workerSnapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'Unable to load workers.\n'
                                '${workerSnapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    final workers =
                        workerSnapshot.data?.docs ?? [];

                    final filteredWorkers = workers.where((doc) {
                      final data = doc.data();
                      final name =
                      (data['name'] ?? '').toString().toLowerCase();
                      final email =
                      (data['email'] ?? '').toString().toLowerCase();

                      return name.contains(_searchText) ||
                          email.contains(_searchText);
                    }).toList();

                    final assignedCount = workers.where((doc) {
                      return doc.data()['assignedOfficerId'] == _officerId;
                    }).length;

                    if (workers.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(25),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.people_outline_rounded,
                                size: 55,
                                color: mutedColor,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No workers found in your assigned ward.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: mutedColor),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Workers (${workers.length})',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ),
                              Text(
                                'Assigned: $assignedCount',
                                style: const TextStyle(
                                  color: green,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Expanded(
                          child: filteredWorkers.isEmpty
                              ? Center(
                            child: Text(
                              'No matching workers found.',
                              style: TextStyle(color: mutedColor),
                            ),
                          )
                              : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              16, 8, 16, 20,
                            ),
                            itemCount: filteredWorkers.length,
                            itemBuilder: (context, index) {
                              final doc = filteredWorkers[index];
                              final data = doc.data();

                              final name =
                              (data['name'] ?? 'Unnamed Worker')
                                  .toString();
                              final email =
                              (data['email'] ?? 'No email')
                                  .toString();
                              final isActive =
                                  data['isActive'] != false;
                              final assignedOfficerId =
                              data['assignedOfficerId'];
                              final isAssignedToMe =
                                  assignedOfficerId == _officerId;
                              final assignedElsewhere =
                                  assignedOfficerId != null &&
                                      assignedOfficerId != _officerId;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(
                                    color: theme.dividerColor
                                        .withValues(alpha: 0.12),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 23,
                                      backgroundColor:
                                      const Color(0xFFE8F5EC),
                                      child: const Icon(
                                        Icons.person_rounded,
                                        color: green,
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            style: TextStyle(
                                              color: textColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            email,
                                            style: TextStyle(
                                              color: mutedColor,
                                              fontSize: 11,
                                            ),
                                            maxLines: 1,
                                            overflow:
                                            TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            !isActive
                                                ? 'Inactive'
                                                : isAssignedToMe
                                                ? 'Assigned to you'
                                                : assignedElsewhere
                                                ? 'Assigned to another officer'
                                                : 'Available',
                                            style: TextStyle(
                                              color: !isActive
                                                  ? Colors.red
                                                  : isAssignedToMe
                                                  ? green
                                                  : assignedElsewhere
                                                  ? Colors.orange
                                                  : mutedColor,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(width: 8),

                                    if (isActive && isAssignedToMe)
                                      OutlinedButton(
                                        onPressed: () {
                                          _confirmAssignment(
                                            workerId: doc.id,
                                            workerName: name,
                                            assign: false,
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.red,
                                          side: const BorderSide(
                                            color: Colors.red,
                                          ),
                                          padding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 8,
                                          ),
                                        ),
                                        child: const Text(
                                          'Unassign',
                                          style: TextStyle(fontSize: 11),
                                        ),
                                      )
                                    else if (isActive &&
                                        !assignedElsewhere)
                                      ElevatedButton(
                                        onPressed: () {
                                          _confirmAssignment(
                                            workerId: doc.id,
                                            workerName: name,
                                            assign: true,
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: green,
                                          foregroundColor: Colors.white,
                                          padding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 9,
                                          ),
                                        ),
                                        child: Text(
                                          isAssignedToMe
                                              ? 'Assigned'
                                              : 'Assign',
                                          style: const TextStyle(
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                  ],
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
        },
      ),
    );
  }

  Future<void> _confirmAssignment({
    required String workerId,
    required String workerName,
    required bool assign,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(assign ? 'Assign Worker' : 'Unassign Worker'),
        content: Text(
          assign
              ? 'Do you want to assign $workerName to yourself?'
              : 'Do you want to unassign $workerName?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(assign ? 'Assign' : 'Unassign'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _changeAssignment(
        workerId: workerId,
        assign: assign,
      );
    }
  }
}
