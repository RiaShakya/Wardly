
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../shared/services/auth_services.dart';
import '../../shared/services/api_service.dart';
import '../../shared/screens/role_selection_screen.dart';

class CitizenProfileScreen extends StatefulWidget {
  const CitizenProfileScreen({super.key});

  @override
  State<CitizenProfileScreen> createState() =>
      _CitizenProfileScreenState();
}

class _CitizenProfileScreenState
    extends State<CitizenProfileScreen> {
  static const Color primaryGreen = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF183B2A);
  static const Color backgroundColor = Color(0xFFF4F8F5);
  static const Color textColor = Color(0xFF202B25);

  late Future<dynamic> profileFuture;

  @override
  void initState() {
    super.initState();
    profileFuture = ApiService.getMyProfile();
  }

  // EXTRACT PROFILE FROM API RESPONSE
  Map<String, dynamic> _extractProfile(dynamic result) {
    if (result is! Map) {
      throw Exception('Invalid profile response.');
    }

    Map<String, dynamic> profile =
    Map<String, dynamic>.from(result);

    for (int i = 0; i < 4; i++) {
      final nested = profile['user'] ??
          profile['profile'] ??
          profile['data'];

      if (nested is Map) {
        profile = Map<String, dynamic>.from(nested);
      } else {
        break;
      }
    }

    return profile;
  }

  // GET PROFILE VALUE
  String _getValue(
      Map<String, dynamic> profile,
      String field, {
        String fallback = '',
      }) {
    for (final entry in profile.entries) {
      if (entry.key.toLowerCase() == field.toLowerCase()) {
        final value = entry.value;

        if (value != null &&
            value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }
    }

    return fallback;
  }

  // LOGOUT
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text(
          'Are you sure you want to log out of your account?',
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await AuthService().logout();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const RoleSelectionScreen(),
      ),
          (route) => false,
    );
  }

  // PROFILE INFORMATION TILE
  Widget _profileTile(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: primaryGreen,
            size: 21,
          ),
          const SizedBox(width: 13),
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
                const SizedBox(height: 5),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: const TextStyle(
                    color: textColor,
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

  // INFORMATION CARD
  Widget _buildCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  // CITIZEN PROFILE CONTENT
  Widget _buildProfile(
      Map<String, dynamic> data,
      User user,
      ) {
    final name = _getValue(
      data,
      'FullName',
      fallback: 'Citizen',
    );

    final email = _getValue(
      data,
      'Email',
      fallback: user.email ?? '',
    );

    final phone = _getValue(data, 'Phone');
    final municipality = _getValue(data, 'Municipality');
    final ward = _getValue(data, 'WardNumber');
    final address = _getValue(data, 'Address');

    final initials = name.trim().isEmpty
        ? 'C'
        : name.trim().split(RegExp(r'\s+')).length > 1
        ? '${name.trim().split(RegExp(r'\s+')).first[0]}${name.trim().split(RegExp(r'\s+')).last[0]}'
        : name.trim()[0];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 8),

        // PROFILE HEADER
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            vertical: 28,
            horizontal: 20,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primaryGreen, darkGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: Colors.white,
                child: Text(
                  initials.toUpperCase(),
                  style: const TextStyle(
                    color: primaryGreen,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Icon(
                    Icons.verified,
                    color: Colors.white,
                    size: 19,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                email,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'CITIZEN ACCOUNT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 23),

        // PERSONAL INFORMATION
        _buildCard(
          title: 'Personal Information',
          children: [
            _profileTile(
              Icons.person_outline,
              'Full Name',
              name,
            ),
            _profileTile(
              Icons.email_outlined,
              'Email Address',
              email,
            ),
            _profileTile(
              Icons.phone_outlined,
              'Phone Number',
              phone,
            ),
          ],
        ),

        const SizedBox(height: 17),

        // ACCOUNT INFORMATION
        _buildCard(
          title: 'Account Information',
          children: [
            _profileTile(
              Icons.person_pin_outlined,
              'Account Role',
              'Citizen',
            ),
            _profileTile(
              Icons.location_city_outlined,
              'Municipality',
              municipality,
            ),
            _profileTile(
              Icons.location_on_outlined,
              'Ward Number',
              ward.isEmpty ? '' : 'Ward $ward',
            ),
            _profileTile(
              Icons.home_outlined,
              'Address',
              address,
            ),
            _profileTile(
              Icons.security_outlined,
              'Authentication',
              'Firebase Authentication',
            ),
          ],
        ),

        const SizedBox(height: 25),

        // LOGOUT BUTTON
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text(
              'Log Out',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              side: BorderSide(
                color: Colors.red.shade200,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Please sign in to view your profile.',
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        surfaceTintColor: backgroundColor,
        centerTitle: true,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                profileFuture = ApiService.getMyProfile();
              });
            },
            icon: const Icon(
              Icons.refresh,
              color: textColor,
            ),
            tooltip: 'Refresh profile',
          ),
        ],
      ),
      body: FutureBuilder<dynamic>(
        future: profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryGreen,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 42,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load profile information.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          profileFuture =
                              ApiService.getMyProfile();
                        });
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('Citizen profile not found.'),
            );
          }

          try {
            final data = _extractProfile(snapshot.data);
            return _buildProfile(data, user);
          } catch (e) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Unable to read profile information: $e',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
