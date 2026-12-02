
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminMunicipalitiesScreen extends StatefulWidget {
  const AdminMunicipalitiesScreen({super.key});

  @override
  State<AdminMunicipalitiesScreen> createState() =>
      _AdminMunicipalitiesScreenState();
}

class _AdminMunicipalitiesScreenState
    extends State<AdminMunicipalitiesScreen> {
  static const Color green = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF064E3B);
  static const Color background = Color(0xFFF5F8F7);

  final CollectionReference<Map<String, dynamic>> municipalitiesRef =
  FirebaseFirestore.instance.collection('municipalities');

  Future<void> showMunicipalityDialog({
    String? documentId,
    String? currentName,
    List<String>? currentWards,
  }) async {
    final nameController =
    TextEditingController(text: currentName ?? '');
    final wardsController = TextEditingController(
      text: (currentWards ?? []).join(', '),
    );

    final isEditing = documentId != null;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isEditing ? 'Edit Municipality' : 'Add Municipality',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Municipality name',
                    hintText: 'e.g. Kathmandu Metropolitan City',
                    prefixIcon: Icon(Icons.location_city),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: wardsController,
                  keyboardType: TextInputType.text,
                  decoration: const InputDecoration(
                    labelText: 'Ward numbers',
                    hintText: 'e.g. 1, 2, 3, 4, 5',
                    helperText: 'Separate ward numbers with commas.',
                    prefixIcon: Icon(Icons.home_work_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final name = nameController.text.trim();
                final wardNumbers = wardsController.text
                    .split(',')
                    .map((ward) => ward.trim())
                    .where((ward) => ward.isNotEmpty)
                    .toSet()
                    .toList();

                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a municipality name.'),
                    ),
                  );
                  return;
                }

                if (wardNumbers.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter at least one ward number.'),
                    ),
                  );
                  return;
                }

                if (wardNumbers.any(
                      (ward) => int.tryParse(ward) == null,
                )) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ward numbers must be numeric.'),
                    ),
                  );
                  return;
                }

                wardNumbers.sort(
                      (a, b) => int.parse(a).compareTo(int.parse(b)),
                );

                Navigator.pop(dialogContext, true);
              },
              child: Text(isEditing ? 'Update' : 'Save'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      final name = nameController.text.trim();
      final wardNumbers = wardsController.text
          .split(',')
          .map((ward) => ward.trim())
          .where((ward) => ward.isNotEmpty)
          .toSet()
          .toList();

      wardNumbers.sort(
            (a, b) => int.parse(a).compareTo(int.parse(b)),
      );

      try {
        if (isEditing) {
          await municipalitiesRef.doc(documentId).update({
            'name': name,
            'wards': wardNumbers,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } else {
          await municipalitiesRef.add({
            'name': name,
            'wards': wardNumbers,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Municipality updated successfully.'
                  : 'Municipality added successfully.',
            ),
            backgroundColor: green,
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save municipality: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    nameController.dispose();
    wardsController.dispose();
  }

  Future<void> deleteMunicipality(
      String documentId,
      String name,
      ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Municipality?'),
        content: Text(
          'Are you sure you want to delete "$name"? '
              'This does not automatically update existing officer or project records.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await municipalitiesRef.doc(documentId).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Municipality deleted.'),
          backgroundColor: green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete municipality: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  List<String> readWards(Map<String, dynamic> data) {
    final rawWards = data['wards'];

    if (rawWards is! List) return [];

    return rawWards.map((ward) => ward.toString()).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Manage Municipalities',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showMunicipalityDialog(),
        backgroundColor: green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Municipality'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: municipalitiesRef.orderBy('name').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load municipalities.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: green),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          if (documents.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_city_outlined,
                      size: 60,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 14),
                    Text(
                      'No municipalities added yet.',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Tap "Add Municipality" to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: [
              Text(
                '${documents.length} Municipalities',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 14),
              ...documents.map((document) {
                final data = document.data();
                final name = data['name']?.toString() ?? 'Unnamed';
                final wards = readWards(data);

                return Card(
                  color: Colors.white,
                  elevation: 1,
                  margin: const EdgeInsets.only(bottom: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xFFE1F3EB),
                              child: Icon(
                                Icons.location_city_rounded,
                                color: green,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: darkGreen,
                                ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  showMunicipalityDialog(
                                    documentId: document.id,
                                    currentName: name,
                                    currentWards: wards,
                                  );
                                } else if (value == 'delete') {
                                  deleteMunicipality(
                                    document.id,
                                    name,
                                  );
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit_outlined),
                                      SizedBox(width: 10),
                                      Text('Edit'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      SizedBox(width: 10),
                                      Text('Delete'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Wards (${wards.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 9),
                        if (wards.isEmpty)
                          const Text(
                            'No wards added.',
                            style: TextStyle(color: Colors.grey),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: wards.map((ward) {
                              return Chip(
                                label: Text('Ward $ward'),
                                backgroundColor:
                                const Color(0xFFE1F3EB),
                                side: BorderSide.none,
                                labelStyle: const TextStyle(
                                  color: darkGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
