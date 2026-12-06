
import 'package:flutter/material.dart';
import '../../shared/services/api_service.dart';

class OfficerWorkersScreen extends StatefulWidget {
  const OfficerWorkersScreen({super.key});

  @override
  State<OfficerWorkersScreen> createState() =>
      _OfficerWorkersScreenState();
}

class _OfficerWorkersScreenState extends State<OfficerWorkersScreen> {
  static const Color green = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF102E25);
  static const Color background = Color(0xFFF5F8F7);

  final TextEditingController searchController =
  TextEditingController();

  List<dynamic> workers = [];
  bool isLoading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadWorkers();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadWorkers() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final result = await ApiService.getOfficerTeamWorkers();

      if (!mounted) return;

      setState(() {
        workers = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  List<dynamic> get filteredWorkers {
    if (searchQuery.trim().isEmpty) return workers;

    return workers.where((worker) {
      final name = (worker['name'] ?? '').toString().toLowerCase();
      final email = (worker['email'] ?? '').toString().toLowerCase();

      return name.contains(searchQuery.toLowerCase()) ||
          email.contains(searchQuery.toLowerCase());
    }).toList();
  }

  int get assignedCount {
    return workers.where((worker) =>
    worker['isAssignedToMe'] == true ||
        worker['isAssignedToMe'] == 1).length;
  }

  int get availableCount {
    return workers.where((worker) =>
    worker['assignedOfficerId'] == null).length;
  }

  Future<void> assignWorker(Map<String, dynamic> worker) async {
    final workerId = worker['workerId']?.toString();

    if (workerId == null || workerId.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Assign Worker'),
        content: Text(
          'Do you want to add ${worker['name']} to your team?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Assign'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ApiService.assignWorkerToOfficer(workerId: workerId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Worker successfully added to your team.'),
          backgroundColor: green,
        ),
      );

      await loadWorkers();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> removeWorker(Map<String, dynamic> worker) async {
    final workerId = worker['workerId']?.toString();

    if (workerId == null || workerId.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Remove Worker'),
        content: Text(
          'Are you sure you want to remove ${worker['name']} from your team?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ApiService.unassignWorkerFromOfficer(workerId: workerId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Worker removed from your team.'),
          backgroundColor: green,
        ),
      );

      await loadWorkers();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  bool isTrue(dynamic value) {
    return value == true || value == 1;
  }

  Widget buildSummaryCard(
      String title,
      int count,
      IconData icon,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 17,
          horizontal: 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: green, size: 25),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildWorkerCard(Map<String, dynamic> worker) {
    final name = (worker['name'] ?? 'Unknown Worker').toString();
    final email = (worker['email'] ?? '').toString();
    final phone = (worker['phone'] ?? '').toString();

    final assignedToMe = isTrue(worker['isAssignedToMe']);
    final assignedElsewhere = isTrue(worker['assignedElsewhere']);
    final active = isTrue(worker['isActive']);

    final assigned = assignedToMe || assignedElsewhere;

    final Color statusColor = !active
        ? Colors.red
        : assignedToMe
        ? green
        : assignedElsewhere
        ? Colors.orange
        : Colors.blueGrey;

    final String statusText = !active
        ? 'Inactive'
        : assignedToMe
        ? 'Assigned to you'
        : assignedElsewhere
        ? 'Assigned to another officer'
        : 'Available';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: green.withOpacity(0.10),
                child: const Icon(
                  Icons.person,
                  color: green,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: darkGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    if (phone.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        phone,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              if (assignedToMe)
                OutlinedButton.icon(
                  onPressed: () => removeWorker(worker),
                  icon: const Icon(Icons.person_remove_outlined, size: 16),
                  label: const Text('Remove'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                  ),
                )
              else if (!assigned && active)
                ElevatedButton.icon(
                  onPressed: () => assignWorker(worker),
                  icon: const Icon(Icons.person_add_alt_1, size: 16),
                  label: const Text('Assign'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 10,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'My Workers',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: loadWorkers,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh workers',
          ),
        ],
      ),
      body: RefreshIndicator(
        color: green,
        onRefresh: loadWorkers,
        child: isLoading
            ? const Center(
          child: CircularProgressIndicator(color: green),
        )
            : ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [green, darkGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WORKER MANAGEMENT',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 9),
                  Text(
                    'Manage Your Team',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Assign workers from your municipality and ward to your team.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),

            Row(
              children: [
                buildSummaryCard(
                  'Total Workers',
                  workers.length,
                  Icons.groups_outlined,
                ),
                const SizedBox(width: 10),
                buildSummaryCard(
                  'My Team',
                  assignedCount,
                  Icons.group_outlined,
                ),
                const SizedBox(width: 10),
                buildSummaryCard(
                  'Available',
                  availableCount,
                  Icons.person_search_outlined,
                ),
              ],
            ),

            const SizedBox(height: 22),

            const Text(
              'Workers in Your Ward',
              style: TextStyle(
                color: darkGreen,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() => searchQuery = value);
              },
              decoration: InputDecoration(
                hintText: 'Search workers by name or email...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: green,
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    setState(() => searchQuery = '');
                  },
                  icon: const Icon(Icons.close),
                )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 17),

            if (filteredWorkers.isEmpty)
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No workers found',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: darkGreen,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      searchQuery.isNotEmpty
                          ? 'Try another search.'
                          : 'There are no workers registered in your ward yet.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...filteredWorkers.map(
                    (worker) => buildWorkerCard(
                  Map<String, dynamic>.from(worker),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
