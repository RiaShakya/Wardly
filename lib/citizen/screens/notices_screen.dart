
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const Color wardGreen = Color(0xFF07834B);
const Color wardDarkGreen = Color(0xFF075B38);
const Color wardBackground = Color(0xFFF5F8F6);

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  late Future<Map<String, dynamic>> _citizenFuture;

  @override
  void initState() {
    super.initState();
    _citizenFuture = _loadCitizenDetails();
  }

  Future<Map<String, dynamic>> _loadCitizenDetails() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please log in again.');
    }

    debugPrint('========== CITIZEN NOTICE DEBUG ==========');
    debugPrint('CITIZEN UID: ${user.uid}');

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final citizen = snapshot.data();

    debugPrint('PROFILE DOCUMENT EXISTS: ${snapshot.exists}');
    debugPrint('PROFILE DOCUMENT ID: ${snapshot.id}');
    debugPrint('PROFILE FIELD NAMES: ${citizen?.keys.toList()}');

    if (citizen == null) {
      throw Exception('Citizen profile was not found.');
    }

    final municipality = citizen['municipality']?.toString();
    final wardNumber = citizen['wardNumber']?.toString();

    debugPrint('CITIZEN MUNICIPALITY: $municipality');
    debugPrint('CITIZEN WARD NUMBER: $wardNumber');

    if (municipality == null ||
        municipality.isEmpty ||
        wardNumber == null ||
        wardNumber.isEmpty) {
      throw Exception(
        'Municipality or ward number is missing from your citizen profile.',
      );
    }

    debugPrint('CITIZEN PROFILE LOADED SUCCESSFULLY');
    debugPrint('=========================================');

    return {
      'municipality': municipality,
      'wardNumber': wardNumber,
    };
  }

  String _formatDate(dynamic value) {
    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    }

    if (date == null) return 'Date not set';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? colors.surface : wardBackground,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: isDark ? colors.onSurface : wardDarkGreen,
        elevation: 0,
        title: const Text(
          'Ward Notices',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _citizenFuture,
        builder: (context, citizenSnapshot) {
          if (citizenSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: wardGreen),
            );
          }

          if (citizenSnapshot.hasError || !citizenSnapshot.hasData) {
            debugPrint(
              'CITIZEN PROFILE ERROR: ${citizenSnapshot.error}',
            );

            return _errorState(
              citizenSnapshot.error?.toString() ??
                  'Could not load citizen details.',
            );
          }

          final municipality =
          citizenSnapshot.data!['municipality'] as String;
          final wardNumber =
          citizenSnapshot.data!['wardNumber'] as String;

          debugPrint('========== NOTICE QUERY DEBUG ==========');
          debugPrint('QUERY MUNICIPALITY: $municipality');
          debugPrint('QUERY WARD NUMBER: $wardNumber');

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('notices')
                .where('municipality', isEqualTo: municipality)
                .where('wardNumber', isEqualTo: wardNumber)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                debugPrint('NOTICE QUERY ERROR: ${snapshot.error}');
                debugPrint('========================================');

                return _errorState(
                  'Unable to load notices.\n${snapshot.error}',
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: wardGreen),
                );
              }

              final documents = (snapshot.data?.docs ?? []).where((doc) {
                final status =
                doc.data()['status']?.toString().toLowerCase();

                return status == null || status == 'published';
              }).toList();

              debugPrint('TOTAL MATCHING NOTICES: ${documents.length}');

              for (final document in documents) {
                debugPrint(
                  'NOTICE: ${document.data()['title']}',
                );
              }

              debugPrint('========================================');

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
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
                children: [
                  _buildSummaryCard(documents.length),
                  const SizedBox(height: 23),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Published Notices',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        '${documents.length} notices',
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
                    ...documents.map(
                          (document) => _noticeCard(
                        document.data(),
                        context,
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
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
                const Text(
                  'Total Notices',
                  style: TextStyle(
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

  Widget _noticeCard(
      Map<String, dynamic> notice,
      BuildContext context,
      ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = notice['title']?.toString() ?? 'Untitled Notice';
    final category = notice['category']?.toString() ?? 'Other';
    final imageUrl = notice['imageUrl']?.toString();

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
                _categoryBadge(category, context),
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
                  notice['description']?.toString() ?? '',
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
                        _formatDate(notice['publicationDate']),
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _showNoticeDetails(notice),
                      child: const Text(
                        'View Details',
                        style: TextStyle(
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

  void _showNoticeDetails(Map<String, dynamic> notice) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final imageUrl = notice['imageUrl']?.toString();
    final documentUrl = notice['documentUrl']?.toString();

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
              notice['title']?.toString() ?? 'Untitled Notice',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: theme.brightness == Brightness.dark
                    ? wardGreen
                    : wardDarkGreen,
              ),
            ),
            const SizedBox(height: 12),
            _categoryBadge(
              notice['category']?.toString() ?? 'Other',
              context,
            ),
            const SizedBox(height: 18),
            if (imageUrl != null && imageUrl.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  imageUrl,
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 100,
                    child: Center(child: Text('Image unavailable')),
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
            Text(
              'Description',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              notice['description']?.toString() ?? '',
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            _detailRow(
              Icons.calendar_month_outlined,
              'Publication date',
              _formatDate(notice['publicationDate']),
              context,
            ),
            _detailRow(
              Icons.location_city_outlined,
              'Municipality',
              notice['municipality']?.toString() ?? 'Not specified',
              context,
            ),
            _detailRow(
              Icons.location_on_outlined,
              'Ward',
              notice['wardNumber']?.toString() ?? 'Not specified',
              context,
            ),
            if (documentUrl != null && documentUrl.isNotEmpty)
              _detailRow(
                Icons.description_outlined,
                'Attached document',
                notice['documentName']?.toString() ?? 'Document attached',
                context,
              ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 45,
        horizontal: 20,
      ),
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
            'No notices yet',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'New announcements will appear here.',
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

  Widget _errorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red),
        ),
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
      category,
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
