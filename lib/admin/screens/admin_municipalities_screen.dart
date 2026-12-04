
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
  static const Color darkGreen = Color(0xFF102E25);
  static const Color background = Color(0xFFF3F7F5);

  final CollectionReference<Map<String, dynamic>> municipalitiesRef =
  FirebaseFirestore.instance.collection('municipalities');

  Future<void> showMunicipalityDialog({
    String? documentId,
    String? currentName,
    List<String>? currentWards,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return _MunicipalityDialog(
          municipalitiesRef: municipalitiesRef,
          documentId: documentId,
          currentName: currentName,
          currentWards: currentWards,
        );
      },
    );
  }

  Future<void> deleteMunicipality(
      String documentId,
      String name,
      ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Delete Municipality?',
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "$name"? '
              'Existing officer, citizen, project and report records '
              'will not be automatically updated.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Delete'),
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
          content: Text('Municipality deleted successfully.'),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showMunicipalityDialog(),
        backgroundColor: green,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text(
          'Add Municipality',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: municipalitiesRef.orderBy('name').snapshots(),
        builder: (context, snapshot) {
          final documents = snapshot.data?.docs ?? [];

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 190,
                pinned: true,
                backgroundColor: darkGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                title: const Text(
                  'Manage Municipalities',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF102E25),
                          Color(0xFF176B45),
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 75, 22, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const Text(
                              'WARDLY  /  ADMINISTRATION',
                              style: TextStyle(
                                color: Color(0xFFB8E8D0),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 9),
                            const Text(
                              'Municipality Management',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Manage municipalities and their ward information.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.location_city_rounded,
                          title: 'Municipalities',
                          value: snapshot.hasError
                              ? '--'
                              : snapshot.connectionState ==
                              ConnectionState.waiting
                              ? '--'
                              : documents.length.toString(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.account_tree_outlined,
                          title: 'Total Wards',
                          value: snapshot.hasError ||
                              snapshot.connectionState ==
                                  ConnectionState.waiting
                              ? '--'
                              : documents.fold<int>(
                            0,
                                (total, doc) =>
                            total + readWards(doc.data()).length,
                          ).toString(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'All Municipalities',
                          style: TextStyle(
                            color: darkGreen,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (!snapshot.hasError &&
                          snapshot.connectionState != ConnectionState.waiting)
                        Text(
                          '${documents.length} records',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              if (snapshot.hasError)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _MessageState(
                    icon: Icons.error_outline,
                    title: 'Unable to load municipalities',
                    subtitle: '${snapshot.error}',
                  ),
                )
              else if (snapshot.connectionState == ConnectionState.waiting)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: green),
                  ),
                )
              else if (documents.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _MessageState(
                      icon: Icons.location_city_outlined,
                      title: 'No municipalities yet',
                      subtitle:
                      'Tap the Add Municipality button to create your first municipality.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final document = documents[index];
                          final data = document.data();
                          final name =
                              data['name']?.toString() ?? 'Unnamed';
                          final wards = readWards(data);

                          return _MunicipalityCard(
                            name: name,
                            wards: wards,
                            onEdit: () => showMunicipalityDialog(
                              documentId: document.id,
                              currentName: name,
                              currentWards: wards,
                            ),
                            onDelete: () =>
                                deleteMunicipality(document.id, name),
                          );
                        },
                        childCount: documents.length,
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

// ======================================================
// SUMMARY CARD
// ======================================================

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE6EEE9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFFE4F3EB),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF087F5B),
              size: 21,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF102E25),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// MUNICIPALITY CARD
// ======================================================

class _MunicipalityCard extends StatelessWidget {
  final String name;
  final List<String> wards;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MunicipalityCard({
    required this.name,
    required this.wards,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EEE9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F3EB),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.location_city_rounded,
                  color: Color(0xFF087F5B),
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF102E25),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Municipality options',
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.grey,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 19,
                          color: Color(0xFF087F5B),
                        ),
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
                          size: 19,
                          color: Colors.red.shade600,
                        ),
                        const SizedBox(width: 10),
                        const Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 17),
          const Divider(height: 1, color: Color(0xFFEDF1EE)),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.account_tree_outlined,
                size: 17,
                color: Color(0xFF087F5B),
              ),
              const SizedBox(width: 7),
              const Text(
                'Ward Information',
                style: TextStyle(
                  color: Color(0xFF102E25),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F3EB),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${wards.length} wards',
                  style: const TextStyle(
                    color: Color(0xFF087F5B),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          if (wards.isEmpty)
            const Text(
              'No wards added.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: wards.map((ward) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F6F2),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: const Color(0xFFDDEBE2),
                    ),
                  ),
                  child: Text(
                    'Ward $ward',
                    style: const TextStyle(
                      color: Color(0xFF176B45),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

// ======================================================
// EMPTY / ERROR STATE
// ======================================================

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _MessageState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE4F3EB),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(
                icon,
                size: 42,
                color: const Color(0xFF087F5B),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF102E25),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// ADD / EDIT MUNICIPALITY DIALOG
// ======================================================

class _MunicipalityDialog extends StatefulWidget {
  final CollectionReference<Map<String, dynamic>> municipalitiesRef;
  final String? documentId;
  final String? currentName;
  final List<String>? currentWards;

  const _MunicipalityDialog({
    required this.municipalitiesRef,
    this.documentId,
    this.currentName,
    this.currentWards,
  });

  @override
  State<_MunicipalityDialog> createState() =>
      _MunicipalityDialogState();
}

class _MunicipalityDialogState extends State<_MunicipalityDialog> {
  late final TextEditingController nameController;
  late final TextEditingController wardsController;

  bool isSaving = false;

  bool get isEditing => widget.documentId != null;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.currentName ?? '',
    );

    wardsController = TextEditingController(
      text: (widget.currentWards ?? []).join(', '),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    wardsController.dispose();
    super.dispose();
  }

  List<String>? parseWardNumbers() {
    final input = wardsController.text.trim();

    if (input.isEmpty) return null;

    final parts = input.split(',');
    final wardNumbers = <String>{};

    for (final part in parts) {
      final value = part.trim();
      final number = int.tryParse(value);

      if (number == null || number <= 0) {
        return null;
      }

      wardNumbers.add(number.toString());
    }

    final result = wardNumbers.toList()
      ..sort(
            (a, b) => int.parse(a).compareTo(int.parse(b)),
      );

    return result;
  }

  Future<void> saveMunicipality() async {
    final name = nameController.text.trim();
    final wardNumbers = parseWardNumbers();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a municipality name.'),
        ),
      );
      return;
    }

    if (wardNumbers == null || wardNumbers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter valid positive ward numbers separated by commas.',
          ),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final duplicate = await widget.municipalitiesRef
          .where('name', isEqualTo: name)
          .get();

      final hasDuplicate = duplicate.docs.any(
            (doc) => doc.id != widget.documentId,
      );

      if (hasDuplicate) {
        if (!mounted) return;

        setState(() {
          isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This municipality already exists.'),
          ),
        );
        return;
      }

      if (isEditing) {
        await widget.municipalitiesRef
            .doc(widget.documentId)
            .update({
          'name': name,
          'wards': wardNumbers,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await widget.municipalitiesRef.add({
          'name': name,
          'wards': wardNumbers,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Municipality updated successfully.'
                : 'Municipality added successfully.',
          ),
          backgroundColor: const Color(0xFF087F5B),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save municipality: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  InputDecoration fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
    String? helper,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF087F5B),
      ),
      filled: true,
      fillColor: const Color(0xFFF6F9F7),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDCE8E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDCE8E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF087F5B),
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
      contentPadding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE4F3EB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.location_city_rounded,
              color: Color(0xFF087F5B),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isEditing ? 'Edit Municipality' : 'Add Municipality',
              style: const TextStyle(
                color: Color(0xFF102E25),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Municipality Details',
              style: TextStyle(
                color: Color(0xFF087F5B),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: fieldDecoration(
                label: 'Municipality name',
                hint: 'e.g. Kathmandu Metropolitan City',
                icon: Icons.location_city_outlined,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Ward Configuration',
              style: TextStyle(
                color: Color(0xFF087F5B),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: wardsController,
              keyboardType: TextInputType.text,
              decoration: fieldDecoration(
                label: 'Ward numbers',
                hint: 'e.g. 1, 2, 3, 4, 5',
                icon: Icons.account_tree_outlined,
                helper: 'Separate ward numbers with commas.',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving
              ? null
              : () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF087F5B),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          onPressed: isSaving ? null : saveMunicipality,
          child: isSaving
              ? const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
              : Text(isEditing ? 'Update' : 'Save'),
        ),
      ],
    );
  }
}
