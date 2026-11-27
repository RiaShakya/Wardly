
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

import '../services/app_settings.dart';

const Color wardGreen = Color(0xFF07834B);
const Color wardDarkGreen = Color(0xFF075B38);
const Color wardBackground = Color(0xFFF5F8F6);

const String cloudinaryCloudName = 'fud26zrq';
const String cloudinaryUploadPreset = 'vshsxynx';

const List<String> noticeCategories = [
  'Emergency',
  'Public Announcement',
  'Meeting',
  'Health',
  'Water Supply',
  'Road & Infrastructure',
  'Other',
];

// Translates visible text without changing the English values
// stored in Firestore.
String noticeText(BuildContext context, String english) {
  if (AppSettings.instance.selectedLanguage != 'Nepali') {
    return english;
  }

  const translations = {
    'Notice Management': 'सूचना व्यवस्थापन',
    'Create and manage ward announcements': 'वडाका सूचनाहरू सिर्जना र व्यवस्थापन गर्नुहोस्',
    'Create Notice': 'सूचना सिर्जना गर्नुहोस्',
    'Published Notices': 'प्रकाशित सूचनाहरू',
    'notices': 'सूचनाहरू',
    'Total Notices': 'कुल सूचनाहरू',
    'No notices yet': 'अहिलेसम्म कुनै सूचना छैन',
    'Tap Create Notice to publish your first ward announcement.':
    'पहिलो वडा सूचना प्रकाशित गर्न सूचना सिर्जना गर्नुहोस् थिच्नुहोस्।',
    'Delete Notice?': 'सूचना मेटाउने?',
    'Are you sure you want to delete': 'के तपाईं यो सूचना मेटाउन निश्चित हुनुहुन्छ?',
    'Cancel': 'रद्द गर्नुहोस्',
    'Delete': 'मेटाउनुहोस्',
    'Edit': 'सम्पादन गर्नुहोस्',
    'Notice deleted successfully.': 'सूचना सफलतापूर्वक मेटाइयो।',
    'Could not delete notice:': 'सूचना मेटाउन सकिएन:',
    'Could not load officer details.': 'वडा अधिकारीको विवरण लोड गर्न सकिएन।',
    'Your officer account is not approved.': 'तपाईंको वडा अधिकारी खाता स्वीकृत भएको छैन।',
    'Municipality or ward details are missing.': 'नगरपालिका वा वडा विवरण उपलब्ध छैन।',
    'Could not load notices.': 'सूचनाहरू लोड गर्न सकिएन।',
    'Untitled Notice': 'शीर्षक नभएको सूचना',
    'Image unavailable': 'तस्बिर उपलब्ध छैन',
    'Description': 'विवरण',
    'Publication date': 'प्रकाशन मिति',
    'Municipality': 'नगरपालिका',
    'Ward': 'वडा',
    'Not specified': 'उल्लेख गरिएको छैन',
    'Document opening will be added next.': 'कागजात खोल्ने सुविधा पछि थपिनेछ।',
    'Attached document': 'संलग्न कागजात',
    'View Details': 'विवरण हेर्नुहोस्',
    'Edit Notice': 'सूचना सम्पादन गर्नुहोस्',
    'Create New Notice': 'नयाँ सूचना सिर्जना गर्नुहोस्',
    'Notice Information': 'सूचनाको विवरण',
    'Notice Title': 'सूचनाको शीर्षक',
    'Enter notice title': 'सूचनाको शीर्षक लेख्नुहोस्',
    'Please enter a notice title': 'कृपया सूचनाको शीर्षक लेख्नुहोस्',
    'Write the complete notice details...': 'सूचनाको पूरा विवरण लेख्नुहोस्...',
    'Please enter a description': 'कृपया विवरण लेख्नुहोस्',
    'Category': 'वर्ग',
    'Select category': 'वर्ग छान्नुहोस्',
    'Publication Date': 'प्रकाशन मिति',
    'Officer municipality': 'वडा अधिकारीको नगरपालिका',
    'Officer ward number': 'वडा अधिकारीको वडा नम्बर',
    'Attachments': 'संलग्न सामग्री',
    'Add an optional image or document to your notice.':
    'सूचनामा वैकल्पिक तस्बिर वा कागजात थप्नुहोस्।',
    'Choose Image': 'तस्बिर छान्नुहोस्',
    'Remove selected image': 'छानिएको तस्बिर हटाउनुहोस्',
    'Existing image unavailable': 'पहिलेको तस्बिर उपलब्ध छैन',
    'Choose Document (PDF/DOC/DOCX)': 'कागजात छान्नुहोस् (PDF/DOC/DOCX)',
    'Existing file:': 'पहिलेको फाइल:',
    'Save Changes': 'परिवर्तनहरू सुरक्षित गर्नुहोस्',
    'Publish Notice': 'सूचना प्रकाशित गर्नुहोस्',
    'Date not set': 'मिति तोकिएको छैन',
    'Emergency': 'आपत्कालीन',
    'Public Announcement': 'सार्वजनिक सूचना',
    'Meeting': 'बैठक',
    'Health': 'स्वास्थ्य',
    'Water Supply': 'खानेपानी',
    'Road & Infrastructure': 'सडक तथा पूर्वाधार',
    'Other': 'अन्य',
  };

  return translations[english] ?? english;
}

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  final CollectionReference<Map<String, dynamic>> noticesCollection =
  FirebaseFirestore.instance.collection('notices');

  late Future<DocumentSnapshot<Map<String, dynamic>>> _officerFuture;

  String t(String value) => noticeText(context, value);

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    _officerFuture = user == null
        ? Future.error('No officer is logged in.')
        : FirebaseFirestore.instance
        .collection('officers')
        .doc(user.uid)
        .get();
  }

  Future<void> openNoticeForm({
    String? documentId,
    Map<String, dynamic>? notice,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NoticeFormScreen(
          documentId: documentId,
          notice: notice,
        ),
      ),
    );
  }

  Future<void> deleteNotice(String documentId, String title) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('Delete Notice?')),
        content: Text(
          '${t('Are you sure you want to delete')} "$title"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t('Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(t('Delete')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await noticesCollection.doc(documentId).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('Notice deleted successfully.'))),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${t('Could not delete notice:')} $e')),
      );
    }
  }

  void showNoticeDetails(
      BuildContext context,
      Map<String, dynamic> notice,
      ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final imageUrl = notice['imageUrl'] as String?;
    final documentUrl = notice['documentUrl'] as String?;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(22),
          children: [
            Center(
              child: Container(
                height: 5,
                width: 45,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              notice['title'] ?? t('Untitled Notice'),
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: theme.brightness == Brightness.dark
                    ? wardGreen
                    : wardDarkGreen,
              ),
            ),
            const SizedBox(height: 12),
            _categoryBadge(notice['category'] ?? 'Other', context),
            const SizedBox(height: 18),
            if (imageUrl != null && imageUrl.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  imageUrl,
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => SizedBox(
                    height: 100,
                    child: Center(child: Text(t('Image unavailable'))),
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
            Text(
              t('Description'),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              notice['description'] ?? '',
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            _detailRow(
              Icons.calendar_month_outlined,
              t('Publication date'),
              _formatDate(notice['publicationDate'], context),
              context,
            ),
            _detailRow(
              Icons.location_city_outlined,
              t('Municipality'),
              notice['municipality'] ?? t('Not specified'),
              context,
            ),
            _detailRow(
              Icons.location_on_outlined,
              t('Ward'),
              notice['wardNumber']?.toString() ?? t('Not specified'),
              context,
            ),
            if (documentUrl != null && documentUrl.isNotEmpty) ...[
              const SizedBox(height: 15),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        t('Document opening will be added next.'),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.description_outlined),
                label: Text(
                  notice['documentName'] ?? t('Attached document'),
                ),
              ),
            ],
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        return Scaffold(
          backgroundColor: isDark ? colors.surface : wardBackground,
          appBar: AppBar(
            backgroundColor: colors.surface,
            foregroundColor: isDark ? colors.onSurface : wardDarkGreen,
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('Notice Management'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                  ),
                ),
                Text(
                  t('Create and manage ward announcements'),
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: wardGreen,
            foregroundColor: Colors.white,
            onPressed: () => openNoticeForm(),
            icon: const Icon(Icons.add),
            label: Text(t('Create Notice')),
          ),
          body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            future: _officerFuture,
            builder: (context, officerSnapshot) {
              if (officerSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: wardGreen),
                );
              }

              if (officerSnapshot.hasError || !officerSnapshot.hasData) {
                return Center(
                  child: Text(t('Could not load officer details.')),
                );
              }

              final officer = officerSnapshot.data!.data();

              if (officer == null || officer['approved'] != true) {
                return Center(
                  child: Text(t('Your officer account is not approved.')),
                );
              }

              final municipality = officer['municipality'];
              final wardNumber = officer['wardNumber'];

              if (municipality == null || wardNumber == null) {
                return Center(
                  child: Text(
                    t('Municipality or ward details are missing.'),
                  ),
                );
              }

              return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: noticesCollection
                    .where('municipality', isEqualTo: municipality)
                    .where('wardNumber', isEqualTo: wardNumber)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          '${t('Could not load notices.')}\n${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: wardGreen),
                    );
                  }

                  final documents = snapshot.data?.docs ?? [];

                  documents.sort((a, b) {
                    final aDate = a.data()['publicationDate'];
                    final bDate = b.data()['publicationDate'];

                    final aTime = aDate is Timestamp
                        ? aDate.toDate()
                        : DateTime(2000);
                    final bTime = bDate is Timestamp
                        ? bDate.toDate()
                        : DateTime(2000);

                    return bTime.compareTo(aTime);
                  });

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
                    children: [
                      _buildSummaryCard(documents.length),
                      const SizedBox(height: 23),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            t('Published Notices'),
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                          Text(
                            '${documents.length} ${t('notices')}',
                            style: const TextStyle(
                              color: wardGreen,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (documents.isEmpty)
                        _emptyState(context)
                      else
                        ...documents.map((document) {
                          return _noticeCard(
                            documentId: document.id,
                            notice: document.data(),
                          );
                        }),
                    ],
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(int count) {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [wardGreen, wardDarkGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: wardGreen.withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 55,
            width: 55,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('Total Notices'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 30,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.notifications_active_outlined,
            color: Colors.white70,
            size: 30,
          ),
        ],
      ),
    );
  }

  Widget _noticeCard({
    required String documentId,
    required Map<String, dynamic> notice,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = notice['title'] ?? t('Untitled Notice');
    final category = notice['category'] ?? 'Other';
    final imageUrl = notice['imageUrl'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.12 : 0.035,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl != null && imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(19),
              ),
              child: Image.network(
                imageUrl,
                height: 155,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 12, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _categoryBadge(category, context),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          openNoticeForm(
                            documentId: documentId,
                            notice: notice,
                          );
                        } else if (value == 'delete') {
                          deleteNotice(documentId, title);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              const Icon(Icons.edit_outlined, size: 19),
                              const SizedBox(width: 9),
                              Text(t('Edit')),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 19,
                              ),
                              const SizedBox(width: 9),
                              Text(t('Delete')),
                            ],
                          ),
                        ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.all(7),
                        child: Icon(
                          Icons.more_vert,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  notice['description'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _formatDate(notice['publicationDate'], context),
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => showNoticeDetails(context, notice),
                      child: Text(
                        t('View Details'),
                        style: const TextStyle(
                          color: wardGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.campaign_outlined,
            size: 58,
            color: Color(0xFF9BC9AD),
          ),
          const SizedBox(height: 14),
          Text(
            t('No notices yet'),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            t('Tap Create Notice to publish your first ward announcement.'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class NoticeFormScreen extends StatefulWidget {
  final String? documentId;
  final Map<String, dynamic>? notice;

  const NoticeFormScreen({
    super.key,
    this.documentId,
    this.notice,
  });

  @override
  State<NoticeFormScreen> createState() => _NoticeFormScreenState();
}

class _NoticeFormScreenState extends State<NoticeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _municipalityController = TextEditingController();
  final _wardController = TextEditingController();

  String selectedCategory = 'Public Announcement';
  DateTime selectedDate = DateTime.now();

  File? selectedImage;
  String? existingImageUrl;

  PlatformFile? selectedDocument;
  String? existingDocumentUrl;
  String? existingDocumentName;

  bool isSaving = false;
  bool isLoadingOfficer = true;

  String? officerMunicipality;
  String? officerWardNumber;

  bool get isEditing => widget.documentId != null;

  String t(String value) => noticeText(context, value);

  @override
  void initState() {
    super.initState();
    loadOfficerDetails();
  }

  Future<void> loadOfficerDetails() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('No officer is logged in.');
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('officers')
          .doc(user.uid)
          .get();

      final officer = snapshot.data();

      if (officer == null || officer['approved'] != true) {
        throw Exception('Officer account is not approved.');
      }

      officerMunicipality = officer['municipality']?.toString();
      officerWardNumber = officer['wardNumber']?.toString();

      if (officerMunicipality == null || officerWardNumber == null) {
        throw Exception('Officer municipality or ward is missing.');
      }

      _municipalityController.text = officerMunicipality!;
      _wardController.text = officerWardNumber!;

      final notice = widget.notice;

      if (notice != null) {
        _titleController.text = notice['title'] ?? '';
        _descriptionController.text = notice['description'] ?? '';

        if (noticeCategories.contains(notice['category'])) {
          selectedCategory = notice['category'];
        }

        final date = notice['publicationDate'];
        if (date is Timestamp) {
          selectedDate = date.toDate();
        }

        existingImageUrl = notice['imageUrl'];
        existingDocumentUrl = notice['documentUrl'];
        existingDocumentName = notice['documentName'];
      }
    } catch (e) {
      if (mounted) {
        showMessage('${t('Could not load officer details:')} $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingOfficer = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _municipalityController.dispose();
    _wardController.dispose();
    super.dispose();
  }

  Future<String> uploadToCloudinary({
    required String filePath,
    required bool isImage,
  }) async {
    final resourceType = isImage ? 'image' : 'raw';

    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/'
          '$cloudinaryCloudName/$resourceType/upload',
    );

    final request = http.MultipartRequest('POST', url);
    request.fields['upload_preset'] = cloudinaryUploadPreset;

    request.files.add(
      await http.MultipartFile.fromPath('file', filePath),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final responseData =
    jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        responseData['error']?['message'] ?? 'Cloudinary upload failed.',
      );
    }

    final secureUrl = responseData['secure_url'];

    if (secureUrl == null) {
      throw Exception('Cloudinary did not return a file URL.');
    }

    return secureUrl.toString();
  }

  Future<void> chooseImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (picked != null && mounted) {
        setState(() {
          selectedImage = File(picked.path);
        });
      }
    } catch (e) {
      showMessage('${t('Could not select image:')} $e');
    }
  }

  Future<void> chooseDocument() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (file != null && mounted) {
        setState(() {
          selectedDocument = file;
        });
      }
    } catch (e) {
      showMessage('${t('Could not select document:')} $e');
    }
  }

  Future<void> chooseDate() async {
    final theme = Theme.of(context);

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: wardGreen,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> saveNotice() async {
    if (isLoadingOfficer) return;

    if (officerMunicipality == null || officerWardNumber == null) {
      showMessage(t('Officer details are not available.'));
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    try {
      String? imageUrl = existingImageUrl;
      String? documentUrl = existingDocumentUrl;
      String? documentName = existingDocumentName;

      if (selectedImage != null) {
        imageUrl = await uploadToCloudinary(
          filePath: selectedImage!.path,
          isImage: true,
        );
      }

      if (selectedDocument != null) {
        final path = selectedDocument!.path;

        if (path == null) {
          throw Exception('Could not read the selected document.');
        }

        documentUrl = await uploadToCloudinary(
          filePath: path,
          isImage: false,
        );

        documentName = selectedDocument!.name;
      }

      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        throw Exception('Please log in again.');
      }

      final noticeData = <String, dynamic>{
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': selectedCategory,
        'publicationDate': Timestamp.fromDate(selectedDate),
        'municipality': officerMunicipality,
        'wardNumber': officerWardNumber,
        'imageUrl': imageUrl,
        'documentUrl': documentUrl,
        'documentName': documentName,
        'status': 'published',
        'createdBy': currentUser.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final collection = FirebaseFirestore.instance.collection('notices');

      if (isEditing) {
        await collection.doc(widget.documentId).update(noticeData);
      } else {
        noticeData['createdAt'] = FieldValue.serverTimestamp();
        await collection.add(noticeData);
      }

      if (!mounted) return;

      showMessage(
        isEditing
            ? t('Notice updated successfully!')
            : t('Notice published successfully!'),
      );

      Navigator.pop(context);
    } catch (e) {
      showMessage('${t('Could not save notice:')} $e');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        return Scaffold(
          backgroundColor: isDark ? colors.surface : wardBackground,
          appBar: AppBar(
            backgroundColor: colors.surface,
            foregroundColor: isDark ? colors.onSurface : wardDarkGreen,
            elevation: 0,
            title: Text(
              isEditing ? t('Edit Notice') : t('Create New Notice'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: isLoadingOfficer
              ? const Center(
            child: CircularProgressIndicator(color: wardGreen),
          )
              : Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(19),
              children: [
                _formCard(
                  context,
                  children: [
                    _sectionTitle('Notice Information', context),
                    const SizedBox(height: 20),
                    _fieldLabel('Notice Title', context),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _titleController,
                      decoration: _inputDecoration(
                        context,
                        'Enter notice title',
                        Icons.title_rounded,
                      ),
                      validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? t('Please enter a notice title')
                          : null,
                    ),
                    const SizedBox(height: 18),
                    _fieldLabel('Description', context),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 5,
                      decoration: _inputDecoration(
                        context,
                        'Write the complete notice details...',
                        Icons.description_outlined,
                      ),
                      validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? t('Please enter a description')
                          : null,
                    ),
                    const SizedBox(height: 18),
                    _fieldLabel('Category', context),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        context,
                        'Select category',
                        Icons.category_outlined,
                      ),
                      items: noticeCategories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(t(category)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedCategory = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    _fieldLabel('Publication Date', context),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: chooseDate,
                      borderRadius: BorderRadius.circular(13),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: colors.outlineVariant,
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_outlined,
                              color: wardGreen,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _formatDate(selectedDate, context),
                                style: TextStyle(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _fieldLabel('Municipality', context),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _municipalityController,
                      readOnly: true,
                      decoration: _inputDecoration(
                        context,
                        'Officer municipality',
                        Icons.location_city_outlined,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _fieldLabel('Ward Number', context),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _wardController,
                      readOnly: true,
                      decoration: _inputDecoration(
                        context,
                        'Officer ward number',
                        Icons.location_on_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                _formCard(
                  context,
                  children: [
                    _sectionTitle('Attachments', context),
                    const SizedBox(height: 6),
                    Text(
                      t('Add an optional image or document to your notice.'),
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: chooseImage,
                      icon: const Icon(Icons.image_outlined),
                      label: Text(t('Choose Image')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: wardGreen,
                        minimumSize: const Size(double.infinity, 48),
                        side: const BorderSide(color: wardGreen),
                      ),
                    ),
                    if (selectedImage != null) ...[
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.file(
                          selectedImage!,
                          height: 170,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            selectedImage = null;
                          });
                        },
                        icon: const Icon(
                          Icons.close,
                          color: Colors.red,
                        ),
                        label: Text(
                          t('Remove selected image'),
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ] else if (existingImageUrl != null &&
                        existingImageUrl!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.network(
                          existingImageUrl!,
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Text(
                            t('Existing image unavailable'),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: chooseDocument,
                      icon: const Icon(Icons.attach_file_rounded),
                      label: Text(
                        t('Choose Document (PDF/DOC/DOCX)'),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: wardGreen,
                        minimumSize: const Size(double.infinity, 48),
                        side: const BorderSide(color: wardGreen),
                      ),
                    ),
                    if (selectedDocument != null) ...[
                      const SizedBox(height: 12),
                      _selectedFileRow(
                        selectedDocument!.name,
                            () {
                          setState(() {
                            selectedDocument = null;
                          });
                        },
                        context,
                      ),
                    ] else if (existingDocumentName != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        '${t('Existing file:')} $existingDocumentName',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : saveNotice,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: wardGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: isSaving
                        ? const SizedBox(
                      height: 23,
                      width: 23,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.publish_rounded),
                        const SizedBox(width: 9),
                        Text(
                          isEditing
                              ? t('Save Changes')
                              : t('Publish Notice'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _formCard(
      BuildContext context, {
        required List<Widget> children,
      }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context)
              .colorScheme
              .outlineVariant
              .withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _sectionTitle(String text, BuildContext context) {
    return Text(
      t(text),
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).brightness == Brightness.dark
            ? wardGreen
            : wardDarkGreen,
      ),
    );
  }

  Widget _fieldLabel(String text, BuildContext context) {
    return Text(
      t(text),
      style: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }

  InputDecoration _inputDecoration(
      BuildContext context,
      String hint,
      IconData icon,
      ) {
    final colors = Theme.of(context).colorScheme;

    return InputDecoration(
      hintText: t(hint),
      prefixIcon: Icon(icon, color: colors.onSurfaceVariant),
      filled: true,
      fillColor: colors.surfaceContainerHighest.withValues(alpha: 0.35),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: wardGreen,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _selectedFileRow(
      String name,
      VoidCallback onRemove,
      BuildContext context,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: wardGreen.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.description_outlined,
            color: wardGreen,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: colors.onSurface,
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(
              Icons.close,
              color: Colors.red,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _categoryBadge(String category, BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 6,
    ),
    decoration: BoxDecoration(
      color: wardGreen.withValues(alpha: isDark ? 0.18 : 0.10),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      noticeText(context, category),
      style: const TextStyle(
        color: wardGreen,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

Widget _detailRow(
    IconData icon,
    String title,
    String value,
    BuildContext context,
    ) {
  final colors = Theme.of(context).colorScheme;

  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Icon(icon, size: 18, color: wardGreen),
        const SizedBox(width: 10),
        Text(
          '$title: ',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: colors.onSurface,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}

String _formatDate(dynamic value, BuildContext context) {
  DateTime? date;

  if (value is Timestamp) {
    date = value.toDate();
  } else if (value is DateTime) {
    date = value;
  }

  if (date == null) return noticeText(context, 'Date not set');

  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');

  return '$day/$month/${date.year}';
}
