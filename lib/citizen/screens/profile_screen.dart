
import 'package:flutter/material.dart';

import '../../shared/services/api_service.dart';
import '../../shared/services/auth_services.dart';
import '../../shared/screens/role_selection_screen.dart';

class CitizenProfileScreen extends StatefulWidget {
  const CitizenProfileScreen({super.key});

  @override
  State<CitizenProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<CitizenProfileScreen> {
  Map<String, dynamic>? profile;

  bool isLoading = true;
  String? errorMessage;

  final Color primaryGreen = const Color(0xFF07834B);
  final Color darkGreen = const Color(0xFF075B38);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // LOAD CITIZEN PROFILE FROM SQL SERVER
  Future<void> _loadProfile() async {
    try {
      final response = await ApiService.getMyProfile();

      if (response is! Map) {
        throw Exception('Invalid profile response.');
      }

      final Map<String, dynamic> responseData =
      Map<String, dynamic>.from(response);

      // Supports either a direct profile or a wrapped API response.
      final dynamic profileData =
          responseData['user'] ??
              responseData['profile'] ??
              responseData['data'] ??
              responseData;

      if (profileData is! Map) {
        throw Exception('Citizen profile not found.');
      }

      if (!mounted) return;

      setState(() {
        profile = Map<String, dynamic>.from(profileData);
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // GET PROFILE VALUE
  String _getValue(List<String> keys, {String fallback = 'Not provided'}) {
    for (final key in keys) {
      final value = profile?[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return fallback;
  }

  // LOGOUT CONFIRMATION
  Future<void> _showLogoutDialog(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to log out of your account?',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await AuthService().logout();

      if (!context.mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const RoleSelectionScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to log out: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loadProfile,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh profile',
          ),
        ],
      ),
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(color: primaryGreen),
      )
          : errorMessage != null
          ? _buildError()
          : _buildProfile(),
    );
  }

  // ERROR DISPLAY
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_circle_outlined,
              size: 65,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to load profile',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadProfile,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PROFILE CONTENT
  Widget _buildProfile() {
    final fullName = _getValue(
      ['FullName', 'fullName', 'name'],
      fallback: 'Citizen',
    );

    final email = _getValue(['Email', 'email']);
    final phone = _getValue(['Phone', 'phone']);
    final municipality = _getValue(['Municipality', 'municipality']);
    final ward = _getValue(['WardNumber', 'wardNumber']);
    final address = _getValue(['Address', 'address']);

    return RefreshIndicator(
      onRefresh: _loadProfile,
      color: primaryGreen,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // PROFILE HEADER
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryGreen, darkGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 43,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    size: 48,
                    color: primaryGreen,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'CITIZEN ACCOUNT',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Personal Information',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263238),
            ),
          ),

          const SizedBox(height: 14),

          _buildInfoCard(
            icon: Icons.person_outline,
            title: 'Full Name',
            value: fullName,
          ),

          _buildInfoCard(
            icon: Icons.email_outlined,
            title: 'Email Address',
            value: email,
          ),

          _buildInfoCard(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            value: phone,
          ),

          const SizedBox(height: 20),

          const Text(
            'Ward Information',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263238),
            ),
          ),

          const SizedBox(height: 14),

          _buildInfoCard(
            icon: Icons.location_city_outlined,
            title: 'Municipality',
            value: municipality,
          ),

          _buildInfoCard(
            icon: Icons.location_on_outlined,
            title: 'Ward Number',
            value: ward,
          ),

          _buildInfoCard(
            icon: Icons.home_outlined,
            title: 'Address',
            value: address,
          ),

          const SizedBox(height: 28),

          // LOGOUT BUTTON
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => _showLogoutDialog(context),
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                'Log Out',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  // REUSABLE INFORMATION CARD
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: primaryGreen.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: primaryGreen),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF263238),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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
