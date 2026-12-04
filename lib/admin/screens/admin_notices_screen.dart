
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const Color emerald = Color(0xFF087F5B);
const Color darkGreen = Color(0xFF102E25);
const Color pageColor = Color(0xFFF3F7F5);

class AdminNoticesScreen extends StatefulWidget {
  const AdminNoticesScreen({super.key});

  @override
  State<AdminNoticesScreen> createState() =>
      _AdminNoticesScreenState();
}

class _AdminNoticesScreenState extends State<AdminNoticesScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String selectedMunicipality = 'all';
  String selectedWard = 'all';
  String searchText = '';

  String formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }

    if (value is DateTime) {
      return '${value.day}/${value.month}/${value.year}';
    }

    return 'Not specified';
  }

  InputDecoration _inputDecoration(
      String label,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: emerald),
      filled: true,
      fillColor: pageColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: emerald,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _textField(
      TextEditingController controller,
      String label,
      IconData icon, {
        int maxLines = 1,
        bool required = true,
      }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: _inputDecoration(label, icon),
      validator: required
          ? (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }
        return null;
      }
          : null,
    );
  }

  Future<void> _showNoticeForm({
    String? documentId,
    Map<String, dynamic>? existingData,
  }) async {
    final bool isEditing = documentId != null;

    final titleController = TextEditingController(
      text: existingData?['title'] ?? '',
    );

    final categoryController = TextEditingController(
      text: existingData?['category'] ?? '',
    );

    final descriptionController = TextEditingController(
      text: existingData?['description'] ?? '',
    );

    final imageController = TextEditingController(
      text: existingData?['imageUrl'] ?? '',
    );

    final documentUrlController = TextEditingController(
      text: existingData?['documentUrl'] ?? '',
    );

    final documentNameController = TextEditingController(
      text: existingData?['documentName'] ?? '',
    );

    String? municipality =
    existingData?['municipality']?.toString();

    String? ward =
    existingData?['wardNumber']?.toString();

    String status =
        existingData?['status']?.toString() ?? 'published';

    final formKey = GlobalKey<FormState>();

    bool isSaving = false;

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  isEditing ? 'Edit Notice' : 'Create Notice',
                  style: const TextStyle(
                    color: darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: SizedBox(
                  width: 480,
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _textField(
                            titleController,
                            'Notice Title',
                            Icons.title,
                          ),
                          const SizedBox(height: 12),

                          _textField(
                            categoryController,
                            'Category',
                            Icons.category_outlined,
                          ),
                          const SizedBox(height: 12),

                          _textField(
                            descriptionController,
                            'Description',
                            Icons.description_outlined,
                            maxLines: 4,
                          ),
                          const SizedBox(height: 12),

                          StreamBuilder<
                              QuerySnapshot<Map<String, dynamic>>>(
                            stream: _firestore
                                .collection('municipalities')
                                .orderBy('name')
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return const Text(
                                  'Unable to load municipalities.',
                                  style: TextStyle(color: Colors.red),
                                );
                              }

                              if (!snapshot.hasData) {
                                return const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: CircularProgressIndicator(),
                                );
                              }

                              final municipalities =
                                  snapshot.data!.docs;

                              final selectedExists =
                              municipalities.any(
                                    (doc) =>
                                doc.data()['name']?.toString() ==
                                    municipality,
                              );

                              if (!selectedExists) {
                                municipality = null;
                                ward = null;
                              }

                              List<String> wards = [];

                              if (municipality != null) {
                                final selectedDoc =
                                municipalities.firstWhere(
                                      (doc) =>
                                  doc.data()['name']?.toString() ==
                                      municipality,
                                );

                                final rawWards =
                                    selectedDoc.data()['wards'] as List? ??
                                        [];

                                wards = rawWards
                                    .map((e) => e.toString())
                                    .toList();
                              }

                              return Column(
                                children: [
                                  DropdownButtonFormField<String>(
                                    key: ValueKey(
                                      'municipality_$municipality',
                                    ),
                                    initialValue: municipality,
                                    isExpanded: true,
                                    decoration: _inputDecoration(
                                      'Municipality',
                                      Icons.location_city,
                                    ),
                                    items: municipalities.map((doc) {
                                      final name = doc
                                          .data()['name']
                                          ?.toString() ??
                                          '';

                                      return DropdownMenuItem<String>(
                                        value: name,
                                        child: Text(name),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setDialogState(() {
                                        municipality = value;
                                        ward = null;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null ||
                                          value.isEmpty) {
                                        return 'Select a municipality';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),

                                  DropdownButtonFormField<String>(
                                    key: ValueKey(
                                      'ward_${municipality}_$ward',
                                    ),
                                    initialValue:
                                    wards.contains(ward) ? ward : null,
                                    isExpanded: true,
                                    decoration: _inputDecoration(
                                      'Ward',
                                      Icons.pin_drop_outlined,
                                    ),
                                    items: wards.map((value) {
                                      return DropdownMenuItem<String>(
                                        value: value,
                                        child: Text('Ward $value'),
                                      );
                                    }).toList(),
                                    onChanged: municipality == null
                                        ? null
                                        : (value) {
                                      setDialogState(() {
                                        ward = value;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null ||
                                          value.isEmpty) {
                                        return 'Select a ward';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 12),

                          _textField(
                            imageController,
                            'Image URL (Optional)',
                            Icons.image_outlined,
                            required: false,
                          ),
                          const SizedBox(height: 12),

                          _textField(
                            documentUrlController,
                            'Document URL (Optional)',
                            Icons.attach_file,
                            required: false,
                          ),
                          const SizedBox(height: 12),

                          _textField(
                            documentNameController,
                            'Document Name (Optional)',
                            Icons.description,
                            required: false,
                          ),
                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            initialValue: status,
                            isExpanded: true,
                            decoration: _inputDecoration(
                              'Publication Status',
                              Icons.visibility_outlined,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'published',
                                child: Text('Published'),
                              ),
                              DropdownMenuItem(
                                value: 'draft',
                                child: Text('Draft'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() {
                                  status = value;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSaving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: emerald,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: isSaving
                        ? null
                        : () async {
                      if (!formKey.currentState!.validate()) {
                        return;
                      }

                      setDialogState(() {
                        isSaving = true;
                      });

                      try {
                        final user =
                            FirebaseAuth.instance.currentUser;

                        if (user == null) {
                          throw Exception(
                            'Admin is not signed in.',
                          );
                        }

                        final now = Timestamp.now();

                        final noticeData =
                        <String, dynamic>{
                          'title': titleController.text.trim(),
                          'category':
                          categoryController.text.trim(),
                          'description':
                          descriptionController.text.trim(),
                          'municipality': municipality,
                          'wardNumber': ward,
                          'status': status,
                          'imageUrl':
                          imageController.text.trim(),
                          'documentUrl':
                          documentUrlController.text.trim(),
                          'documentName':
                          documentNameController.text.trim(),
                          'updatedAt':
                          FieldValue.serverTimestamp(),
                        };

                        if (!isEditing) {
                          noticeData['createdBy'] = user.uid;
                          noticeData['createdAt'] =
                              FieldValue.serverTimestamp();
                        }

                        final wasPublished =
                            existingData?['status'] == 'published';

                        if (!isEditing ||
                            (status == 'published' &&
                                !wasPublished)) {
                          noticeData['publicationDate'] = now;
                        }

                        if (isEditing) {
                          await _firestore
                              .collection('notices')
                              .doc(documentId)
                              .update(noticeData);
                        } else {
                          await _firestore
                              .collection('notices')
                              .add(noticeData);
                        }

                        if (!dialogContext.mounted) return;

                        Navigator.pop(dialogContext);

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isEditing
                                  ? 'Notice updated successfully.'
                                  : 'Notice created successfully.',
                            ),
                            backgroundColor: emerald,
                          ),
                        );
                      } catch (e) {
                        setDialogState(() {
                          isSaving = false;
                        });

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: isSaving
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : Text(
                      isEditing ? 'Update Notice' : 'Create Notice',
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      titleController.dispose();
      categoryController.dispose();
      descriptionController.dispose();
      imageController.dispose();
      documentUrlController.dispose();
      documentNameController.dispose();
    }
  }

  Future<void> _deleteNotice(
      String id,
      String title,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Notice?'),
          content: Text(
            'Are you sure you want to delete "$title"?',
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
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _firestore
          .collection('notices')
          .doc(id)
          .delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notice deleted successfully.'),
          backgroundColor: emerald,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete notice: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _summaryCard(
      String title,
      String count,
      IconData icon,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: emerald, size: 23),
            const SizedBox(height: 10),
            Text(
              count,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(
      IconData icon,
      String value,
      ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: emerald),
        const SizedBox(width: 5),
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _noticeCard(
      String id,
      Map<String, dynamic> data,
      ) {
    final title =
        data['title']?.toString() ?? 'Untitled Notice';

    final category =
        data['category']?.toString() ?? 'General';

    final municipality =
        data['municipality']?.toString() ?? '';

    final ward =
        data['wardNumber']?.toString() ?? '';

    final status =
        data['status']?.toString().toLowerCase() ?? 'published';

    final published = status == 'published';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5EF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.campaign_outlined,
                  color: emerald,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: darkGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _showNoticeForm(
                      documentId: id,
                      existingData: data,
                    );
                  } else if (value == 'delete') {
                    _deleteNotice(id, title);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 19),
                        SizedBox(width: 8),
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
                          size: 19,
                        ),
                        SizedBox(width: 8),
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
            data['description']?.toString() ?? '',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _info(Icons.location_city, municipality),
              _info(Icons.location_on_outlined, 'Ward $ward'),
              _info(
                Icons.calendar_today_outlined,
                formatDate(data['publicationDate']),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: published
                      ? const Color(0xFFE8F5EF)
                      : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  published ? 'Published' : 'Draft',
                  style: TextStyle(
                    color: published
                        ? emerald
                        : Colors.orange.shade800,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showNoticeDetails(data),
                icon: const Icon(
                  Icons.visibility_outlined,
                  size: 17,
                ),
                label: const Text('View Details'),
                style: TextButton.styleFrom(
                  foregroundColor: emerald,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showNoticeDetails(
      Map<String, dynamic> data,
      ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(22),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Notice Details',
                    style: TextStyle(
                      color: darkGreen,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _detail('Title', data['title']),
                  _detail('Category', data['category']),
                  _detail('Description', data['description']),
                  _detail('Municipality', data['municipality']),
                  _detail('Ward', data['wardNumber']),
                  _detail(
                    'Status',
                    data['status'] ?? 'Published',
                  ),
                  _detail(
                    'Publication Date',
                    formatDate(data['publicationDate']),
                  ),
                  _detail('Image URL', data['imageUrl']),
                  _detail('Document Name', data['documentName']),
                  _detail('Document URL', data['documentUrl']),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: emerald,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detail(
      String label,
      dynamic value,
      ) {
    if (value == null || value.toString().trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: emerald,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            value.toString(),
            style: const TextStyle(
              color: darkGreen,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Notice Management',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: emerald,
        foregroundColor: Colors.white,
        onPressed: () => _showNoticeForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Notice'),
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: _firestore.collection('notices').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading notices: ${snapshot.error}',
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: emerald,
              ),
            );
          }

          final allDocs = snapshot.data!.docs;

          final allNotices = allDocs
              .map((doc) => doc.data())
              .toList();

          final publishedCount = allNotices.where((notice) {
            final status =
            notice['status']?.toString().toLowerCase();

            return status == null ||
                status.isEmpty ||
                status == 'published';
          }).length;

          final draftCount = allNotices.where((notice) {
            return notice['status']
                ?.toString()
                .toLowerCase() ==
                'draft';
          }).length;

          final filteredDocs = snapshot.data!.docs.where((doc) {
            final data = doc.data();

            final municipality =
                data['municipality']?.toString() ?? '';

            final ward =
                data['wardNumber']?.toString() ?? '';

            final title =
                data['title']?.toString().toLowerCase() ?? '';

            final category =
                data['category']?.toString().toLowerCase() ?? '';

            final municipalityMatches =
                selectedMunicipality == 'all' ||
                    municipality == selectedMunicipality;

            final wardMatches =
                selectedWard == 'all' || ward == selectedWard;

            final searchMatches =
                title.contains(searchText) ||
                    category.contains(searchText) ||
                    municipality.toLowerCase().contains(searchText);

            return municipalityMatches &&
                wardMatches &&
                searchMatches;
          }).toList();

          filteredDocs.sort((a, b) {
            final dateA = a.data()['publicationDate'];
            final dateB = b.data()['publicationDate'];

            final timeA = dateA is Timestamp
                ? dateA.millisecondsSinceEpoch
                : 0;

            final timeB = dateB is Timestamp
                ? dateB.millisecondsSinceEpoch
                : 0;

            return timeB.compareTo(timeA);
          });

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: darkGreen,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(22),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manage Announcements',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Create and monitor notices across all wards.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _summaryCard(
                          'Total Notices',
                          '${allDocs.length}',
                          Icons.campaign_outlined,
                        ),
                        const SizedBox(width: 10),
                        _summaryCard(
                          'Published',
                          '$publishedCount',
                          Icons.check_circle_outline,
                        ),
                        const SizedBox(width: 10),
                        _summaryCard(
                          'Drafts',
                          '$draftCount',
                          Icons.edit_note,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  8,
                ),
                child: Column(
                  children: [
                    TextField(
                      onChanged: (value) {
                        setState(() {
                          searchText = value.trim().toLowerCase();
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search notices...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: emerald,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    StreamBuilder<
                        QuerySnapshot<Map<String, dynamic>>>(
                      stream: _firestore
                          .collection('municipalities')
                          .orderBy('name')
                          .snapshots(),
                      builder: (context, municipalitySnapshot) {
                        final municipalities =
                            municipalitySnapshot.data?.docs ?? [];

                        final selectedExists = municipalities.any(
                              (doc) =>
                          doc.data()['name']?.toString() ==
                              selectedMunicipality,
                        );

                        if (selectedMunicipality != 'all' &&
                            !selectedExists) {
                          WidgetsBinding.instance
                              .addPostFrameCallback((_) {
                            if (mounted) {
                              setState(() {
                                selectedMunicipality = 'all';
                                selectedWard = 'all';
                              });
                            }
                          });
                        }

                        List<String> wards = [];

                        if (selectedMunicipality != 'all') {
                          for (final doc in municipalities) {
                            if (doc.data()['name']?.toString() ==
                                selectedMunicipality) {
                              wards = (doc.data()['wards'] as List? ?? [])
                                  .map((e) => e.toString())
                                  .toList();
                              break;
                            }
                          }
                        }

                        return Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: selectedMunicipality,
                                isExpanded: true,
                                decoration: _inputDecoration(
                                  'Municipality',
                                  Icons.location_city,
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: 'all',
                                    child: Text('All Municipalities'),
                                  ),
                                  ...municipalities.map((doc) {
                                    final name = doc
                                        .data()['name']
                                        ?.toString() ??
                                        '';

                                    return DropdownMenuItem<String>(
                                      value: name,
                                      child: Text(
                                        name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    selectedMunicipality =
                                        value ?? 'all';
                                    selectedWard = 'all';
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                key: ValueKey(
                                  'filter_ward_$selectedMunicipality',
                                ),
                                initialValue:
                                selectedWard == 'all' ||
                                    wards.contains(selectedWard)
                                    ? selectedWard
                                    : 'all',
                                isExpanded: true,
                                decoration: _inputDecoration(
                                  'Ward',
                                  Icons.pin_drop_outlined,
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: 'all',
                                    child: Text('All Wards'),
                                  ),
                                  ...wards.map((ward) {
                                    return DropdownMenuItem<String>(
                                      value: ward,
                                      child: Text('Ward $ward'),
                                    );
                                  }),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    selectedWard = value ?? 'all';
                                  });
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),

              Expanded(
                child: filteredDocs.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.campaign_outlined,
                        size: 55,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No notices found.',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    90,
                  ),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final doc = filteredDocs[index];

                    return _noticeCard(
                      doc.id,
                      doc.data(),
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
}
