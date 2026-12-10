
import 'package:flutter/material.dart';
import 'package:wardly_app/shared/services/api_service.dart';

const Color emerald = Color(0xFF087F5B);
const Color darkGreen = Color(0xFF102E25);
const Color pageColor = Color(0xFFF3F7F5);

class AdminNoticesScreen extends StatefulWidget {
  const AdminNoticesScreen({super.key});

  @override
  State<AdminNoticesScreen> createState() => _AdminNoticesScreenState();
}

class _NoticePageData {
  final List<dynamic> notices;
  final List<dynamic> municipalities;

  const _NoticePageData({
    required this.notices,
    required this.municipalities,
  });
}

class _AdminNoticesScreenState extends State<AdminNoticesScreen> {
  Future<_NoticePageData>? dataFuture;

  String selectedMunicipality = 'all';
  String selectedWard = 'all';
  String searchText = '';

  @override
  void initState() {
    super.initState();
    dataFuture = _loadData();
  }

  Future<_NoticePageData> _loadData() async {
    final results = await Future.wait([
      ApiService.getAdminNotices(),
      ApiService.getAdminMunicipalities(),
    ]);

    return _NoticePageData(
      notices: results[0] as List<dynamic>,
      municipalities: results[1] as List<dynamic>,
    );
  }

  void _refreshData() {
    setState(() {
      dataFuture = _loadData();
    });
  }

  List<String> _readWards(dynamic municipality) {
    if (municipality is! Map) return [];

    final rawWards = municipality['wards'];

    if (rawWards is! List) return [];

    return rawWards.map((ward) => ward.toString()).toList();
  }

  String _dateValue(dynamic value) {
    if (value == null) return 'Not specified';

    try {
      final date = value is DateTime
          ? value
          : DateTime.parse(value.toString()).toLocal();

      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return 'Not specified';
    }
  }

  String _text(dynamic value, [String fallback = '']) {
    if (value == null) return fallback;
    return value.toString();
  }

  bool _isPublished(Map<String, dynamic> data) {
    final value = data['Published'];

    return value == true ||
        value == 1 ||
        value.toString().toLowerCase() == 'true';
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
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
      }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: _inputDecoration(label, icon),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }
        return null;
      },
    );
  }


  Future<void> _showNoticeForm({
    int? noticeId,
    Map<String, dynamic>? existingData,
  }) async {
    final bool isEditing = noticeId != null;

    List<dynamic> municipalities;

    try {
      municipalities = await ApiService.getAdminMunicipalities();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load municipalities: $e'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!mounted) return;

    final titleController = TextEditingController(
      text: _text(existingData?['Title']),
    );

    final messageController = TextEditingController(
      text: _text(existingData?['Message']),
    );

    String? municipality = existingData?['Municipality']?.toString();
    String? ward = existingData?['WardNumber']?.toString();

    bool published =
    existingData == null ? true : _isPublished(existingData);

    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    final municipalityExists = municipalities.any(
          (item) =>
      item is Map &&
          item['name']?.toString() == municipality,
    );

    if (!municipalityExists) {
      municipality = null;
      ward = null;
    }

    bool? saved;

    try {
      saved = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              final selectedMunicipalityData =
              municipalities.where((item) {
                return item is Map &&
                    item['name']?.toString() == municipality;
              }).toList();

              final wards = selectedMunicipalityData.isNotEmpty
                  ? _readWards(selectedMunicipalityData.first)
                  : <String>[];

              if (ward != null && !wards.contains(ward)) {
                ward = null;
              }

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
                            messageController,
                            'Notice Message',
                            Icons.description_outlined,
                            maxLines: 5,
                          ),
                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            initialValue: municipality,
                            isExpanded: true,
                            decoration: _inputDecoration(
                              'Municipality',
                              Icons.location_city,
                            ),
                            items: municipalities.map((item) {
                              final name =
                                  item['name']?.toString() ?? '';

                              return DropdownMenuItem<String>(
                                value: name,
                                child: Text(
                                  name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                municipality = value;
                                ward = null;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Select a municipality';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            initialValue: ward ?? 'all',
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
                              ...wards.map((value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text('Ward $value'),
                                );
                              }),
                            ],
                            onChanged: municipality == null
                                ? null
                                : (value) {
                              setDialogState(() {
                                ward = value == 'all' ? null : value;
                              });
                            },
                          ),
                          const SizedBox(height: 12),

                          DropdownButtonFormField<bool>(
                            initialValue: published,
                            isExpanded: true,
                            decoration: _inputDecoration(
                              'Publication Status',
                              Icons.visibility_outlined,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: true,
                                child: Text('Published'),
                              ),
                              DropdownMenuItem(
                                value: false,
                                child: Text('Draft'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() {
                                  published = value;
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
                        : () => Navigator.pop(dialogContext, false),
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
                        if (isEditing) {
                          await ApiService.updateAdminNotice(
                            noticeId: noticeId!,
                            title: titleController.text.trim(),
                            message: messageController.text.trim(),
                            municipality: municipality!,
                            wardNumber: ward,
                            published: published,
                          );
                        } else {
                          await ApiService.createAdminNotice(
                            title: titleController.text.trim(),
                            message: messageController.text.trim(),
                            municipality: municipality!,
                            wardNumber: ward,
                            published: published,
                          );
                        }

                        if (!dialogContext.mounted) return;

                        Navigator.pop(dialogContext, true);
                      } catch (e) {
                        if (!dialogContext.mounted) return;

                        setDialogState(() {
                          isSaving = false;
                        });

                        ScaffoldMessenger.of(dialogContext).showSnackBar(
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
      messageController.dispose();
    }

    // Refresh only after the dialog has completely closed.
    if (saved == true && mounted) {
      _refreshData();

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
    }
  }


  Future<void> _deleteNotice(int id, String title) async {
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
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await ApiService.deleteAdminNotice(id);

      if (!mounted) return;

      _refreshData();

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

  Widget _info(IconData icon, String value) {
    if (value.isEmpty) return const SizedBox.shrink();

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
      Map<String, dynamic> data,
      ) {
    final id = int.tryParse(data['NoticeID'].toString()) ?? 0;

    final title = _text(data['Title'], 'Untitled Notice');
    final municipality = _text(data['Municipality']);
    final ward = _text(data['WardNumber']);
    final message = _text(data['Message']);

    final published = _isPublished(data);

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
                      municipality,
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
                      noticeId: id,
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
            message,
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
              _info(
                Icons.location_on_outlined,
                ward.isEmpty ? 'All Wards' : 'Ward $ward',
              ),
              _info(
                Icons.calendar_today_outlined,
                _dateValue(data['CreatedAt']),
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

  void _showNoticeDetails(Map<String, dynamic> data) {
    final published = _isPublished(data);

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
                  _detail('Notice ID', data['NoticeID']),
                  _detail('Title', data['Title']),
                  _detail('Message', data['Message']),
                  _detail('Municipality', data['Municipality']),
                  _detail(
                    'Ward',
                    data['WardNumber'] == null
                        ? 'All Wards'
                        : 'Ward ${data['WardNumber']}',
                  ),
                  _detail(
                    'Status',
                    published ? 'Published' : 'Draft',
                  ),
                  _detail(
                    'Created By',
                    data['CreatedBy'],
                  ),
                  _detail(
                    'Created Date',
                    _dateValue(data['CreatedAt']),
                  ),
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

  Widget _detail(String label, dynamic value) {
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
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: emerald,
        foregroundColor: Colors.white,
        onPressed: () => _showNoticeForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Notice'),
      ),
      body: FutureBuilder<_NoticePageData>(
        future: dataFuture ??= _loadData(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Error loading notices:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _refreshData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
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

          final allNotices = snapshot.data!.notices;
          final municipalities = snapshot.data!.municipalities;

          final publishedCount = allNotices.where((notice) {
            return _isPublished(
              Map<String, dynamic>.from(notice),
            );
          }).length;

          final draftCount = allNotices.length - publishedCount;

          final selectedMunicipalityExists =
              selectedMunicipality == 'all' ||
                  municipalities.any(
                        (item) =>
                    item['name']?.toString() == selectedMunicipality,
                  );

          if (!selectedMunicipalityExists) {
            selectedMunicipality = 'all';
            selectedWard = 'all';
          }

          List<String> filterWards = [];

          if (selectedMunicipality != 'all') {
            final selected = municipalities.where(
                  (item) =>
              item['name']?.toString() == selectedMunicipality,
            ).toList();

            if (selected.isNotEmpty) {
              filterWards = _readWards(selected.first);
            }
          }

          if (selectedWard != 'all' &&
              !filterWards.contains(selectedWard)) {
            selectedWard = 'all';
          }

          final filteredNotices = allNotices.where((notice) {
            final data = Map<String, dynamic>.from(notice);

            final municipality = _text(data['Municipality']);
            final ward = _text(data['WardNumber']);
            final title = _text(data['Title']).toLowerCase();
            final message = _text(data['Message']).toLowerCase();

            final municipalityMatches =
                selectedMunicipality == 'all' ||
                    municipality == selectedMunicipality;

            final wardMatches =
                selectedWard == 'all' || ward == selectedWard;

            final searchMatches =
                title.contains(searchText) ||
                    message.contains(searchText) ||
                    municipality.toLowerCase().contains(searchText);

            return municipalityMatches &&
                wardMatches &&
                searchMatches;
          }).toList();

          filteredNotices.sort((a, b) {
            final dateA = DateTime.tryParse(
              _text(a['CreatedAt']),
            ) ??
                DateTime(2000);

            final dateB = DateTime.tryParse(
              _text(b['CreatedAt']),
            ) ??
                DateTime(2000);

            return dateB.compareTo(dateA);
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
                          '${allNotices.length}',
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
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            key: ValueKey(
                              'filter_municipality_$selectedMunicipality',
                            ),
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
                              ...municipalities.map((item) {
                                final name =
                                    item['name']?.toString() ?? '';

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
                                selectedMunicipality = value ?? 'all';
                                selectedWard = 'all';
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            key: ValueKey(
                              'filter_ward_${selectedMunicipality}_$selectedWard',
                            ),
                            initialValue: selectedWard,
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
                              ...filterWards.map((ward) {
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
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filteredNotices.isEmpty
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
                  itemCount: filteredNotices.length,
                  itemBuilder: (context, index) {
                    final data = Map<String, dynamic>.from(
                      filteredNotices[index],
                    );

                    return _noticeCard(data);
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
