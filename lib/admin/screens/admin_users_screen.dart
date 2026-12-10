
import 'package:flutter/material.dart';
import 'package:wardly_app/shared/services/api_service.dart';

// ============================================================
// PREMIUM THEME
// ============================================================

class _UserTheme {
  static const Color darkGreen = Color(0xFF102E25);
  static const Color deepGreen = Color(0xFF0B211B);
  static const Color green = Color(0xFF087F5B);
  static const Color emerald = Color(0xFF34C38F);
  static const Color background = Color(0xFFF3F7F5);
  static const Color textDark = Color(0xFF19372C);
  static const Color textGrey = Color(0xFF81928A);
  static const Color border = Color(0xFFE6EEE9);
}

String _userText(dynamic value, [String fallback = 'Not specified']) {
  if (value == null || value.toString().trim().isEmpty) {
    return fallback;
  }
  return value.toString();
}

bool _isApproved(dynamic value) {
  return value == true || value == 1 || value.toString() == '1';
}

// ============================================================
// MAIN ADMIN USERS SCREEN
// ============================================================

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: _UserTheme.background,
        body: SafeArea(
          child: Column(
            children: [
              const _UsersHeader(),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _UserTheme.border),
                ),
                child: TabBar(
                  indicator: BoxDecoration(
                    color: _UserTheme.darkGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: Colors.white,
                  unselectedLabelColor: _UserTheme.textGrey,
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: const [
                    Tab(
                      height: 48,
                      icon: Icon(Icons.people_alt_rounded, size: 19),
                      text: 'Citizens',
                    ),
                    Tab(
                      height: 48,
                      icon: Icon(Icons.engineering_rounded, size: 19),
                      text: 'Workers',
                    ),
                    Tab(
                      height: 48,
                      icon: Icon(Icons.shield_rounded, size: 19),
                      text: 'Officers',
                    ),
                  ],
                ),
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    _CitizensTab(),
                    _WorkersTab(),
                    _OfficersTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// PAGE HEADER
// ============================================================

class _UsersHeader extends StatelessWidget {
  const _UsersHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 23),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0B211B),
            Color(0xFF164B38),
            Color(0xFF087F5B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(27),
          bottomRight: Radius.circular(27),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15),
                  ),
                ),
                child: const Icon(
                  Icons.manage_accounts_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WARDLY',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.8,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'ADMINISTRATION PANEL',
                      style: TextStyle(
                        color: Color(0xFFB7D1C2),
                        fontSize: 9,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF34D399).withOpacity(0.13),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF34D399).withOpacity(0.3),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.shield_rounded,
                      color: Color(0xFFA7F3D0),
                      size: 13,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'ADMIN',
                      style: TextStyle(
                        color: Color(0xFFA7F3D0),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          const Text(
            'MANAGEMENT CENTER',
            style: TextStyle(
              color: Color(0xFF8DE2B8),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'User Management',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Manage citizens, workers and municipal officers.',
            style: TextStyle(
              color: Color(0xFFC1D9CB),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              const Icon(
                Icons.verified_user_rounded,
                color: Color(0xFF8DE2B8),
                size: 16,
              ),
              const SizedBox(width: 7),
              Text(
                'System-wide user administration',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// REUSABLE SEARCH BOX
// ============================================================

class _UserSearchBox extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final String hint;

  const _UserSearchBox({
    required this.onChanged,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _UserTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        onChanged: onChanged,
        style: const TextStyle(
          color: _UserTheme.textDark,
          fontSize: 13,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: _UserTheme.textGrey,
            fontSize: 12,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: _UserTheme.green,
            size: 22,
          ),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(
              color: _UserTheme.emerald,
              width: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SECTION HEADER
// ============================================================

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final int count;
  final IconData icon;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _UserTheme.border),
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: color.withOpacity(0.11),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _UserTheme.textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _UserTheme.textGrey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const Text(
                  'TOTAL',
                  style: TextStyle(
                    color: _UserTheme.textGrey,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================

class _EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _EmptyState({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45),
      child: Center(
        child: Column(
          children: [
            Container(
              height: 75,
              width: 75,
              decoration: BoxDecoration(
                color: const Color(0xFFE5F3EB),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                icon,
                color: _UserTheme.green,
                size: 34,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(
                color: _UserTheme.textDark,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _UserTheme.textGrey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ERROR STATE
// ============================================================

class _ErrorState extends StatelessWidget {
  final String message;

  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.redAccent,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _UserTheme.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pull down to refresh the list.',
              style: TextStyle(
                color: _UserTheme.textGrey,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// PROFILE CARD
// ============================================================

class _PersonCard extends StatelessWidget {
  final String name;
  final String email;
  final String phone;
  final String role;
  final String location;
  final IconData icon;
  final Color color;
  final Widget? footer;
  final VoidCallback? onTap;

  const _PersonCard({
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.location,
    required this.icon,
    required this.color,
    this.footer,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty
        ? name.trim()[0].toUpperCase()
        : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _UserTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 49,
                    width: 49,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.11),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: TextStyle(
                          color: color,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _UserTheme.textDark,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _UserTheme.textGrey,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            role.toUpperCase(),
                            style: TextStyle(
                              color: color,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    icon,
                    color: color.withOpacity(0.7),
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 13),
              const Divider(height: 1, color: _UserTheme.border),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.phone_outlined,
                    color: _UserTheme.textGrey,
                    size: 15,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      phone,
                      style: const TextStyle(
                        color: _UserTheme.textDark,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              if (location.isNotEmpty) ...[
                const SizedBox(height: 9),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: _UserTheme.textGrey,
                      size: 15,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        location,
                        style: const TextStyle(
                          color: _UserTheme.textDark,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (footer != null) ...[
                const SizedBox(height: 13),
                const Divider(height: 1, color: _UserTheme.border),
                const SizedBox(height: 11),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// CITIZENS TAB - SQL SERVER API
// ============================================================

class _CitizensTab extends StatefulWidget {
  const _CitizensTab();

  @override
  State<_CitizensTab> createState() => _CitizensTabState();
}

class _CitizensTabState extends State<_CitizensTab> {
  String searchQuery = '';
  late Future<List<dynamic>> citizensFuture;

  @override
  void initState() {
    super.initState();
    citizensFuture = ApiService.getAdminUsers(role: 'citizen');
  }

  Future<void> _refresh() async {
    final future = ApiService.getAdminUsers(role: 'citizen');

    setState(() {
      citizensFuture = future;
    });

    await future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: citizensFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: _UserTheme.green,
            ),
          );
        }

        if (snapshot.hasError) {
          return _ErrorState(
            message: 'Error loading citizens: ${snapshot.error}',
          );
        }

        final citizens = snapshot.data ?? [];

        final filtered = citizens.where((item) {
          final data = Map<String, dynamic>.from(item as Map);
          final query = searchQuery.toLowerCase().trim();

          final name = _userText(data['FullName'], '').toLowerCase();
          final email = _userText(data['Email'], '').toLowerCase();
          final phone = _userText(data['Phone'], '').toLowerCase();
          final uid = _userText(data['FirebaseUID'], '').toLowerCase();

          return name.contains(query) ||
              email.contains(query) ||
              phone.contains(query) ||
              uid.contains(query);
        }).toList();

        return RefreshIndicator(
          color: _UserTheme.green,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),
            children: [
              _SectionHeader(
                title: 'Citizens',
                subtitle: 'Registered citizen accounts',
                count: citizens.length,
                icon: Icons.people_alt_rounded,
                color: const Color(0xFF3478F6),
              ),
              const SizedBox(height: 14),
              _UserSearchBox(
                hint: 'Search by name, email, phone or UID...',
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                const _EmptyState(
                  title: 'No citizens found',
                  subtitle: 'Try changing your search keywords.',
                  icon: Icons.people_outline_rounded,
                ),
              ...filtered.map((item) {
                final data = Map<String, dynamic>.from(item as Map);

                return _PersonCard(
                  name: _userText(
                    data['FullName'],
                    'Unknown User',
                  ),
                  email: _userText(data['Email'], 'No email'),
                  phone: _userText(data['Phone'], 'No phone'),
                  role: 'Citizen',
                  location: 'Address: ${_userText(data['Address'], 'No address')}',
                  icon: Icons.person_rounded,
                  color: const Color(0xFF3478F6),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// WORKERS TAB - SQL SERVER API
// ============================================================
class _WorkersTab extends StatefulWidget {
  const _WorkersTab();

  @override
  State<_WorkersTab> createState() => _WorkersTabState();
}

class _WorkersTabState extends State<_WorkersTab> {
  String searchQuery = '';
  late Future<List<dynamic>> workersFuture;

  @override
  void initState() {
    super.initState();
    workersFuture = ApiService.getAdminUsers(role: 'worker');
  }

  Future<void> _refresh() async {
    final future = ApiService.getAdminUsers(role: 'worker');

    setState(() {
      workersFuture = future;
    });

    await future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: workersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: _UserTheme.green,
            ),
          );
        }

        if (snapshot.hasError) {
          return _ErrorState(
            message: 'Error loading workers: ${snapshot.error}',
          );
        }

        final workers = snapshot.data ?? [];

        final filtered = workers.where((item) {
          final data = Map<String, dynamic>.from(item as Map);
          final query = searchQuery.toLowerCase().trim();

          final name = _userText(data['FullName'], '').toLowerCase();
          final email = _userText(data['Email'], '').toLowerCase();
          final phone = _userText(data['Phone'], '').toLowerCase();
          final municipality =
          _userText(data['Municipality'], '').toLowerCase();
          final ward = _userText(data['WardNumber'], '').toLowerCase();
          final uid = _userText(data['FirebaseUID'], '').toLowerCase();

          return name.contains(query) ||
              email.contains(query) ||
              phone.contains(query) ||
              municipality.contains(query) ||
              ward.contains(query) ||
              uid.contains(query);
        }).toList();

        return RefreshIndicator(
          color: _UserTheme.green,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),
            children: [
              _SectionHeader(
                title: 'Workers',
                subtitle: 'Registered municipal field workers',
                count: workers.length,
                icon: Icons.engineering_rounded,
                color: const Color(0xFFE49A2D),
              ),
              const SizedBox(height: 14),
              _UserSearchBox(
                hint: 'Search by name, email, phone or ward...',
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                const _EmptyState(
                  title: 'No workers found',
                  subtitle: 'Try changing your search keywords.',
                  icon: Icons.engineering_outlined,
                ),
              ...filtered.map((item) {
                final data = Map<String, dynamic>.from(item as Map);

                final name = _userText(
                  data['FullName'],
                  'Unknown Worker',
                );

                final municipality = _userText(
                  data['Municipality'],
                  'Not specified',
                );

                final ward = _userText(
                  data['WardNumber'],
                  'Not specified',
                );

                return _PersonCard(
                  name: name,
                  email: _userText(data['Email'], 'No email'),
                  phone: _userText(data['Phone'], 'No phone'),
                  role: 'Worker',
                  location: '$municipality • Ward $ward',
                  icon: Icons.engineering_rounded,
                  color: const Color(0xFFE49A2D),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// OFFICERS TAB - SQL SERVER API
// ============================================================
class _OfficersTab extends StatefulWidget {
  const _OfficersTab();

  @override
  State<_OfficersTab> createState() => _OfficersTabState();
}

class _OfficersTabState extends State<_OfficersTab> {
  String searchQuery = '';
  late Future<List<dynamic>> officersFuture;

  @override
  void initState() {
    super.initState();
    officersFuture = ApiService.getAdminUsers(role: 'officer');
  }

  // IMPORTANT: setState callback must not return a Future.
  Future<void> _refresh() async {
    final future = ApiService.getAdminUsers(role: 'officer');

    setState(() {
      officersFuture = future;
    });

    await future;
  }

  bool _isRejected(Map<String, dynamic> data) {
    return _userText(data['ApprovalStatus'], '')
        .toLowerCase() ==
        'rejected';
  }

  // ----------------------------------------------------------
  // OFFICER DETAILS
  // ----------------------------------------------------------

  Future<void> _showOfficerDetails(
      BuildContext context,
      Map<String, dynamic> data,
      String uid,
      ) async {
    final name = _userText(data['FullName'], 'Unknown Officer');
    final email = _userText(data['Email'], 'No email');
    final municipality =
    _userText(data['Municipality'], 'Not specified');
    final ward = _userText(data['WardNumber'], 'Not specified');
    final phone = _userText(data['Phone'], 'No phone');
    final officerId = _userText(data['OfficerID'], 'Not specified');
    final approved = _isApproved(data['Approved']);
    final rejected = _isRejected(data);

    final status = approved
        ? 'Approved'
        : rejected
        ? 'Rejected'
        : 'Pending Approval';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 45,
                      width: 45,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4F3EA),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.shield_rounded,
                        color: _UserTheme.green,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Officer Details',
                        style: TextStyle(
                          color: _UserTheme.textDark,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _detailRow('Name', name),
                _detailRow('Officer ID', officerId),
                _detailRow('Email', email),
                _detailRow('Phone', phone),
                _detailRow('Municipality', municipality),
                _detailRow('Ward Number', ward),
                _detailRow('User UID', uid),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: approved
                        ? const Color(0xFFE4F5EB)
                        : rejected
                        ? const Color(0xFFFFEEEE)
                        : const Color(0xFFFFF2DC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        approved
                            ? Icons.verified_rounded
                            : rejected
                            ? Icons.cancel_rounded
                            : Icons.pending_actions_rounded,
                        color: approved
                            ? Colors.green
                            : rejected
                            ? Colors.redAccent
                            : Colors.orange,
                        size: 19,
                      ),
                      const SizedBox(width: 9),
                      Text(
                        '$status Officer',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: approved
                              ? Colors.green.shade800
                              : rejected
                              ? Colors.red.shade800
                              : Colors.orange.shade800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _UserTheme.darkGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _UserTheme.textGrey,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: _UserTheme.textDark,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // APPROVE / REJECT OFFICER
  // ----------------------------------------------------------

  Future<void> _changeApproval(
      BuildContext context,
      String firebaseUID,
      String name,
      bool approve,
      ) async {
    final action = approve ? 'approve' : 'reject';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            '${approve ? 'Approve' : 'Reject'} Officer?',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: _UserTheme.textDark,
            ),
          ),
          content: Text(
            'Are you sure you want to $action $name?',
            style: const TextStyle(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: _UserTheme.textGrey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                approve ? _UserTheme.green : Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(approve ? 'Approve' : 'Reject'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ApiService.updateOfficerApproval(
        firebaseUID: firebaseUID,
        approved: approve,
      );

      if (!context.mounted) return;

      // Reload the officers after the SQL Server update.
      await _refresh();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? '$name has been approved.'
                : '$name has been rejected.',
          ),
          backgroundColor:
          approve ? _UserTheme.green : Colors.orange.shade800,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update officer: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ----------------------------------------------------------
  // BUILD OFFICERS TAB
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: officersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: _UserTheme.green,
            ),
          );
        }

        if (snapshot.hasError) {
          return _ErrorState(
            message: 'Error loading officers: ${snapshot.error}',
          );
        }

        final officers = snapshot.data ?? [];

        final filtered = officers.where((item) {
          final data = Map<String, dynamic>.from(item as Map);
          final query = searchQuery.toLowerCase().trim();

          final name = _userText(data['FullName'], '').toLowerCase();
          final email = _userText(data['Email'], '').toLowerCase();
          final phone = _userText(data['Phone'], '').toLowerCase();
          final officerId =
          _userText(data['OfficerID'], '').toLowerCase();
          final municipality =
          _userText(data['Municipality'], '').toLowerCase();
          final ward = _userText(data['WardNumber'], '').toLowerCase();
          final uid = _userText(data['FirebaseUID'], '').toLowerCase();

          return name.contains(query) ||
              email.contains(query) ||
              phone.contains(query) ||
              officerId.contains(query) ||
              municipality.contains(query) ||
              ward.contains(query) ||
              uid.contains(query);
        }).toList();

        final pendingCount = officers.where((item) {
          final data = Map<String, dynamic>.from(item as Map);
          return !_isApproved(data['Approved']) && !_isRejected(data);
        }).length;

        return RefreshIndicator(
          color: _UserTheme.green,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),
            children: [
              _SectionHeader(
                title: 'Municipal Officers',
                subtitle: 'Review and manage officer accounts',
                count: officers.length,
                icon: Icons.shield_rounded,
                color: const Color(0xFF8061C9),
              ),
              const SizedBox(height: 12),

              // PENDING APPROVAL SUMMARY
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFFF4DF),
                      Color(0xFFFFE9C4),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFF6DCA9),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.pending_actions_rounded,
                        color: Color(0xFFD58A1F),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pending Approvals',
                            style: TextStyle(
                              color: Color(0xFF765019),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$pendingCount officer(s) awaiting review',
                            style: const TextStyle(
                              color: Color(0xFF99723A),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$pendingCount',
                      style: const TextStyle(
                        color: Color(0xFFD58A1F),
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              _UserSearchBox(
                hint: 'Search by name, email, officer ID or ward...',
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              if (filtered.isEmpty)
                const _EmptyState(
                  title: 'No officers found',
                  subtitle: 'Try changing your search keywords.',
                  icon: Icons.shield_outlined,
                ),

              ...filtered.map((item) {
                final data = Map<String, dynamic>.from(item as Map);

                final uid = _userText(data['FirebaseUID'], '');
                final name = _userText(
                  data['FullName'],
                  'Unknown Officer',
                );
                final email = _userText(data['Email'], 'No email');
                final phone = _userText(data['Phone'], 'No phone');
                final officerId =
                _userText(data['OfficerID'], 'Not specified');
                final municipality = _userText(
                  data['Municipality'],
                  'Not specified',
                );
                final wardNumber = _userText(
                  data['WardNumber'],
                  'Not specified',
                );

                final approved = _isApproved(data['Approved']);
                final rejected = _isRejected(data);

                final status = approved
                    ? 'Approved'
                    : rejected
                    ? 'Rejected'
                    : 'Pending Approval';

                final statusColor = approved
                    ? Colors.green
                    : rejected
                    ? Colors.redAccent
                    : Colors.orange;

                return _PersonCard(
                  name: name,
                  email: email,
                  phone: phone,
                  role: status,
                  location: '$municipality • Ward $wardNumber',
                  icon: Icons.shield_rounded,
                  color: const Color(0xFF8061C9),
                  footer: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Officer ID: $officerId',
                        style: const TextStyle(
                          color: _UserTheme.textDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Icon(
                            approved
                                ? Icons.verified_rounded
                                : rejected
                                ? Icons.cancel_rounded
                                : Icons.schedule_rounded,
                            color: statusColor,
                            size: 15,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              approved
                                  ? 'Officer account approved'
                                  : rejected
                                  ? 'Officer application rejected'
                                  : 'Waiting for admin approval',
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 11),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _UserTheme.green,
                              side: const BorderSide(
                                color: _UserTheme.border,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              _showOfficerDetails(
                                context,
                                data,
                                uid,
                              );
                            },
                            icon: const Icon(
                              Icons.visibility_outlined,
                              size: 16,
                            ),
                            label: const Text(
                              'Details',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),

                          // Approve pending or previously rejected officers.
                          if (!approved)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _UserTheme.green,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: uid.isEmpty
                                  ? null
                                  : () {
                                _changeApproval(
                                  context,
                                  uid,
                                  name,
                                  true,
                                );
                              },
                              icon: const Icon(
                                Icons.check_rounded,
                                size: 16,
                              ),
                              label: const Text(
                                'Approve',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),

                          // Reject an approved officer.
                          if (approved)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFEEEE),
                                foregroundColor: Colors.redAccent,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: uid.isEmpty
                                  ? null
                                  : () {
                                _changeApproval(
                                  context,
                                  uid,
                                  name,
                                  false,
                                );
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 16,
                              ),
                              label: const Text(
                                'Reject',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}