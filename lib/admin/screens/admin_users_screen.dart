
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  static const Color green = Color(0xFF176B45);
  static const Color background = Color(0xFFF5F7F5);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: const Text(
            'User Management',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          foregroundColor: green,
          elevation: 0,
          bottom: const TabBar(
            labelColor: green,
            unselectedLabelColor: Colors.grey,
            indicatorColor: green,
            indicatorWeight: 3,
            tabs: [
              Tab(
                icon: Icon(Icons.people_alt_rounded),
                text: 'Citizens',
              ),
              Tab(
                icon: Icon(Icons.shield_rounded),
                text: 'Officers',
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _CitizensTab(),
            _OfficersTab(),
          ],
        ),
      ),
    );
  }
}

// REUSABLE SEARCH BAR

class _UserSearchBox extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final String hint;

  const _UserSearchBox({
    required this.onChanged,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(
          Icons.search,
          color: Color(0xFF176B45),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// CITIZENS TAB

class _CitizensTab extends StatefulWidget {
  const _CitizensTab();

  @override
  State<_CitizensTab> createState() => _CitizensTabState();
}

class _CitizensTabState extends State<_CitizensTab> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'citizen')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Error loading citizens.'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF176B45),
            ),
          );
        }

        final users = snapshot.data?.docs ?? [];

        final filteredUsers = users.where((document) {
          final data = document.data();

          final name = (data['name'] ?? '').toString().toLowerCase();
          final email = (data['email'] ?? '').toString().toLowerCase();
          final phone = (data['phone'] ?? '').toString().toLowerCase();
          final uid = document.id.toLowerCase();

          final query = searchQuery.toLowerCase().trim();

          return name.contains(query) ||
              email.contains(query) ||
              phone.contains(query) ||
              uid.contains(query);
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Total Citizens: ${users.length}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            _UserSearchBox(
              hint: 'Search citizens by name, email, phone or UID...',
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),

            const SizedBox(height: 16),

            if (filteredUsers.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text('No matching citizens found.'),
                ),
              ),

            ...filteredUsers.map((document) {
              final data = document.data();

              final name = data['name'] ?? 'Unknown User';
              final email = data['email'] ?? 'No email';
              final phone = data['phone'] ?? 'No phone';
              final address = data['address'] ?? 'No address';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.white,
                elevation: 1,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE0F2E9),
                    child: Text(
                      name.toString().isNotEmpty
                          ? name.toString()[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Color(0xFF176B45),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    name.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(email.toString()),
                        Text('Phone: $phone'),
                        Text('Address: $address'),
                        const SizedBox(height: 5),
                        const Text(
                          'CITIZEN',
                          style: TextStyle(
                            color: Color(0xFF176B45),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

// OFFICERS TAB

class _OfficersTab extends StatefulWidget {
  const _OfficersTab();

  @override
  State<_OfficersTab> createState() => _OfficersTabState();
}

class _OfficersTabState extends State<_OfficersTab> {
  String searchQuery = '';

  Future<void> _showOfficerDetails(
      BuildContext context,
      Map<String, dynamic> data,
      String uid,
      ) async {
    final name = data['name'] ?? 'Unknown Officer';
    final email = data['email'] ?? 'No email';
    final municipality = data['municipality'] ?? 'Not specified';
    final ward = data['wardNumber'] ?? 'Not specified';
    final phone = data['phone'] ?? 'No phone';
    final approved = data['approved'] == true;

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Officer Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: $name'),
            Text('Email: $email'),
            Text('Phone: $phone'),
            Text('Municipality: $municipality'),
            Text('Ward Number: $ward'),
            Text('User UID: $uid'),
            const SizedBox(height: 12),
            Text(
              approved ? 'Status: Approved' : 'Status: Pending',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: approved ? Colors.green : Colors.orange,
              ),
            ),
          ],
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

  Future<void> _changeApproval(
      BuildContext context,
      DocumentReference<Map<String, dynamic>> reference,
      String name,
      bool approve,
      ) async {
    final action = approve ? 'approve' : 'reject';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${approve ? 'Approve' : 'Reject'} Officer?'),
        content: Text(
          'Are you sure you want to $action $name?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: approve ? Colors.green : Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(approve ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await reference.update({'approved': approve});

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? '$name has been approved.'
                : '$name has been rejected.',
          ),
          backgroundColor: approve ? Colors.green : Colors.orange,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update officer: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('officers')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Error loading officers. Check Firestore Rules.'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF176B45),
            ),
          );
        }

        final officers = snapshot.data?.docs ?? [];

        final filteredOfficers = officers.where((document) {
          final data = document.data();

          final name = (data['name'] ?? '').toString().toLowerCase();
          final email = (data['email'] ?? '').toString().toLowerCase();
          final phone = (data['phone'] ?? '').toString().toLowerCase();
          final uid = document.id.toLowerCase();

          final query = searchQuery.toLowerCase().trim();

          return name.contains(query) ||
              email.contains(query) ||
              phone.contains(query) ||
              uid.contains(query);
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Total Officers: ${officers.length}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            _UserSearchBox(
              hint: 'Search officers by name, email, phone or UID...',
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),

            const SizedBox(height: 16),

            if (filteredOfficers.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text('No matching officers found.'),
                ),
              ),

            ...filteredOfficers.map((document) {
              final data = document.data();

              final name = data['name'] ?? 'Unknown Officer';
              final email = data['email'] ?? 'No email';
              final phone = data['phone'] ?? 'No phone';
              final municipality =
                  data['municipality'] ?? 'Not specified';
              final wardNumber =
                  data['wardNumber'] ?? 'Not specified';
              final approved = data['approved'] == true;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.white,
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFE0F2E9),
                          child: Text(
                            name.toString().isNotEmpty
                                ? name.toString()[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Color(0xFF176B45),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          name.toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(email.toString()),
                              Text('Phone: $phone'),
                              Text('Municipality: $municipality'),
                              Text('Ward Number: $wardNumber'),
                              const SizedBox(height: 8),
                              Text(
                                approved
                                    ? 'APPROVED'
                                    : 'PENDING APPROVAL',
                                style: TextStyle(
                                  color: approved
                                      ? Colors.green
                                      : Colors.orange,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const Divider(),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              _showOfficerDetails(
                                context,
                                data,
                                document.id,
                              );
                            },
                            icon: const Icon(Icons.visibility),
                            label: const Text('View Details'),
                          ),

                          if (!approved)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {
                                _changeApproval(
                                  context,
                                  document.reference,
                                  name.toString(),
                                  true,
                                );
                              },
                              icon: const Icon(Icons.check),
                              label: const Text('Approve'),
                            ),

                          if (approved)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {
                                _changeApproval(
                                  context,
                                  document.reference,
                                  name.toString(),
                                  false,
                                );
                              },
                              icon: const Icon(Icons.close),
                              label: const Text('Reject'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
