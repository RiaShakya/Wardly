
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../shared/models/user_model.dart';
import '../../shared/services/auth_services.dart';
import '../../shared/theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text('Please sign in.'),
      );
    }

    return StreamBuilder<UserModel?>(
      stream: AuthService().userStream(user.uid),
      builder: (context, snapshot) {
        final profile = snapshot.data;

        final name = profile?.name.isNotEmpty == true
            ? profile!.name
            : user.displayName ?? 'Citizen';

        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('My Profile'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const SizedBox(height: 15),

              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: kPrimary,
                      child: Text(
                        name.isNotEmpty
                            ? name[0].toUpperCase()
                            : 'C',
                        style: const TextStyle(
                          fontSize: 35,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Text(
                      'Citizen',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Container(
                decoration: cardDecoration(),
                child: Column(
                  children: [
                    profileTile(
                      Icons.person_outline,
                      'Full Name',
                      name,
                    ),

                    const Divider(height: 1),

                    profileTile(
                      Icons.email_outlined,
                      'Email',
                      profile?.email ?? user.email ?? '-',
                    ),

                    const Divider(height: 1),

                    profileTile(
                      Icons.phone_outlined,
                      'Phone Number',
                      profile?.phone ?? '-',
                    ),

                    const Divider(height: 1),

                    profileTile(
                      Icons.location_city_outlined,
                      'Ward',
                      profile?.ward.isNotEmpty == true
                          ? profile!.ward
                          : 'Ward No. 8, Mahalaxmi Municipality',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              OutlinedButton.icon(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Logout'),
                      content: const Text(
                        'Are you sure you want to logout?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await AuthService().logout();
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  minimumSize: const Size.fromHeight(50),
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget profileTile(
      IconData icon,
      String title,
      String value,
      ) {
    return ListTile(
      leading: Icon(icon, color: kPrimary),
      title: Text(title),
      subtitle: Text(value),
    );
  }
}
