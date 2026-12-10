
import 'package:flutter/material.dart';
import '../../shared/services/api_service.dart';

const Color wardGreen = Color(0xFF087F5B);
const Color wardDarkGreen = Color(0xFF102E25);
const Color wardBackground = Color(0xFFF3F7F5);
const Color wardBorder = Color(0xFFE5ECE8);

class NoticesScreen extends StatefulWidget {
  final VoidCallback? onBackPressed;

  const NoticesScreen({
    super.key,
    this.onBackPressed,
  });

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  late Future<List<dynamic>> _noticesFuture;

  String selectedMunicipality = 'all';
  String selectedWard = 'all';
  String searchText = '';

  @override
  void initState() {
    super.initState();
    _loadNotices();
  }

  void _loadNotices() {
    _noticesFuture = ApiService.getCitizenNotices();
  }

  Future<void> _refreshNotices() async {
    setState(() {
      _loadNotices();
    });

    await _noticesFuture;
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  String _text(dynamic value, [String fallback = '']) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    if (value is DateTime) return value.toLocal();

    return DateTime.tryParse(value.toString())?.toLocal();
  }

  String _formatDate(dynamic value) {
    final date = _parseDate(value);

    if (date == null) return 'Date not available';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  List<String> _getMunicipalities(List<dynamic> notices) {
    final values = notices
        .map((notice) => _text(_asMap(notice)['Municipality']))
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    values.sort();

    return values;
  }

  List<String> _getWards(
      List<dynamic> notices,
      String municipality,
      ) {
    final values = notices
        .where((notice) {
      final data = _asMap(notice);

      return municipality == 'all' ||
          _text(data['Municipality']) == municipality;
    })
        .map((notice) => _text(_asMap(notice)['WardNumber']))
        .where((ward) => ward.isNotEmpty)
        .toSet()
        .toList();

    values.sort((a, b) {
      final numberA = int.tryParse(a);
      final numberB = int.tryParse(b);

      if (numberA != null && numberB != null) {
        return numberA.compareTo(numberB);
      }

      return a.compareTo(b);
    });

    return values;
  }

  bool _isPublished(Map<String, dynamic> data) {
    final value = data['Published'];

    return value == true ||
        value == 1 ||
        value.toString().toLowerCase() == 'true';
  }

  InputDecoration _inputDecoration(
      String label,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: wardDarkGreen,
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        color: wardGreen,
        size: 20,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: wardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: wardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: wardGreen,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: wardBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: wardDarkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Ward Notices',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBackPressed ??
                  () {
                Navigator.maybePop(context);
              },
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refreshNotices,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _noticesFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _errorState(snapshot.error.toString());
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: wardGreen,
              ),
            );
          }

          final notices = snapshot.data ?? [];

          final publishedNotices = notices.where((notice) {
            return _isPublished(_asMap(notice));
          }).toList();

          final municipalities = _getMunicipalities(publishedNotices);

          final effectiveMunicipality =
          selectedMunicipality == 'all' ||
              municipalities.contains(selectedMunicipality)
              ? selectedMunicipality
              : 'all';

          final wards = _getWards(
            publishedNotices,
            effectiveMunicipality,
          );

          final effectiveWard =
          selectedWard == 'all' || wards.contains(selectedWard)
              ? selectedWard
              : 'all';

          final filteredNotices = publishedNotices.where((notice) {
            final data = _asMap(notice);

            final title = _text(data['Title']).toLowerCase();
            final message = _text(data['Message']).toLowerCase();
            final municipality = _text(data['Municipality']);
            final ward = _text(data['WardNumber']);

            final matchesMunicipality =
                effectiveMunicipality == 'all' ||
                    municipality == effectiveMunicipality;

            final matchesWard =
                effectiveWard == 'all' || ward == effectiveWard;

            final matchesSearch =
                title.contains(searchText) ||
                    message.contains(searchText) ||
                    municipality.toLowerCase().contains(searchText) ||
                    ward.toLowerCase().contains(searchText);

            return matchesMunicipality &&
                matchesWard &&
                matchesSearch;
          }).toList();

          filteredNotices.sort((a, b) {
            final dateA = _parseDate(_asMap(a)['CreatedAt']) ??
                DateTime(2000);

            final dateB = _parseDate(_asMap(b)['CreatedAt']) ??
                DateTime(2000);

            return dateB.compareTo(dateA);
          });

          final municipalityCount = municipalities.length;

          return RefreshIndicator(
            color: wardGreen,
            onRefresh: _refreshNotices,
            child: Column(
              children: [
                // ADMIN-STYLE HEADER AND SUMMARY CARDS
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
                  decoration: const BoxDecoration(
                    color: wardDarkGreen,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(22),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Stay Updated',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Important announcements from your ward office.',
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
                            '${publishedNotices.length}',
                            Icons.campaign_outlined,
                          ),
                          const SizedBox(width: 10),
                          _summaryCard(
                            'Published',
                            '${publishedNotices.length}',
                            Icons.check_circle_outline,
                          ),
                          const SizedBox(width: 10),
                          _summaryCard(
                            'Municipalities',
                            '$municipalityCount',
                            Icons.location_city_outlined,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // SEARCH AND FILTER WIDGETS
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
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
                          hintStyle: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: wardGreen,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(
                              color: wardBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(
                              color: wardGreen,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: effectiveMunicipality,
                              isExpanded: true,
                              decoration: _inputDecoration(
                                'Municipality',
                                Icons.location_city,
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: 'all',
                                  child: Text(
                                    'All Municipalities',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ...municipalities.map((name) {
                                  return DropdownMenuItem(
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
                                'ward_$effectiveMunicipality',
                              ),
                              initialValue: effectiveWard,
                              isExpanded: true,
                              decoration: _inputDecoration(
                                'Ward',
                                Icons.pin_drop_outlined,
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: 'all',
                                  child: Text('All Wards'),
                                ),
                                ...wards.map((ward) {
                                  return DropdownMenuItem(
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

                // PUBLISHED NOTICE LIST
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 5, 18, 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Published Notices',
                              style: TextStyle(
                                color: wardDarkGreen,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${filteredNotices.length} notices',
                              style: const TextStyle(
                                color: wardGreen,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: filteredNotices.isEmpty
                            ? _emptyState(
                          hasFilters: searchText.isNotEmpty ||
                              effectiveMunicipality != 'all' ||
                              effectiveWard != 'all',
                        )
                            : ListView.builder(
                          physics:
                          const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            25,
                          ),
                          itemCount: filteredNotices.length,
                          itemBuilder: (context, index) {
                            final data = _asMap(
                              filteredNotices[index],
                            );

                            return _noticeCard(data);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ADMIN-STYLE SUMMARY CARD
  Widget _summaryCard(
      String title,
      String count,
      IconData icon,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: wardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: wardGreen,
              size: 22,
            ),
            const SizedBox(height: 9),
            Text(
              count,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: wardDarkGreen,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // NOTICE CARD
  Widget _noticeCard(Map<String, dynamic> data) {
    final title = _text(data['Title'], 'Untitled Notice');
    final message = _text(data['Message']);
    final municipality = _text(data['Municipality']);
    final ward = _text(data['WardNumber']);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: wardBorder),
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5EF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.campaign_outlined,
                  color: wardGreen,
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
                        color: wardDarkGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      municipality,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            message,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.black54,
              height: 1.5,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 13),

          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _info(
                Icons.location_city,
                municipality,
              ),
              _info(
                Icons.location_on_outlined,
                ward.isEmpty ? 'All Wards' : 'Ward $ward',
              ),
              _info(
                Icons.calendar_today_outlined,
                _formatDate(data['CreatedAt']),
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
                  color: const Color(0xFFE8F5EF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Published',
                  style: TextStyle(
                    color: wardGreen,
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
                  foregroundColor: wardGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String value) {
    if (value.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: wardGreen,
        ),
        const SizedBox(width: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  // NOTICE DETAILS BOTTOM SHEET
  void _showNoticeDetails(Map<String, dynamic> notice) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.70,
          maxChildSize: 0.95,
          builder: (context, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.all(22),
                children: [
                  Center(
                    child: Container(
                      height: 5,
                      width: 45,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Notice Details',
                    style: TextStyle(
                      color: wardDarkGreen,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    _text(notice['Title'], 'Untitled Notice'),
                    style: const TextStyle(
                      color: wardDarkGreen,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5EF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Official Announcement',
                        style: TextStyle(
                          color: wardGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Notice Message',
                    style: TextStyle(
                      color: wardDarkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    _text(notice['Message']),
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                      height: 1.7,
                    ),
                  ),

                  const SizedBox(height: 24),

                  _detailRow(
                    Icons.calendar_month_outlined,
                    'Publication date',
                    _formatDate(notice['CreatedAt']),
                  ),

                  _detailRow(
                    Icons.location_city_outlined,
                    'Municipality',
                    _text(notice['Municipality'], 'Not specified'),
                  ),

                  _detailRow(
                    Icons.location_on_outlined,
                    'Ward',
                    notice['WardNumber'] == null ||
                        notice['WardNumber'].toString().isEmpty
                        ? 'All wards'
                        : 'Ward ${notice['WardNumber']}',
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: wardGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: wardGreen,
            size: 19,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 115,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: wardDarkGreen,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY STATE
  Widget _emptyState({required bool hasFilters}) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.all(18),
          padding: const EdgeInsets.symmetric(
            vertical: 38,
            horizontal: 20,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: wardBorder),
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
                hasFilters ? 'No matching notices' : 'No notices yet',
                style: const TextStyle(
                  color: wardDarkGreen,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                hasFilters
                    ? 'Try changing your search or filters.'
                    : 'New announcements from your ward office will appear here.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              if (hasFilters) ...[
                const SizedBox(height: 15),
                TextButton(
                  onPressed: () {
                    setState(() {
                      searchText = '';
                      selectedMunicipality = 'all';
                      selectedWard = 'all';
                    });
                  },
                  child: const Text(
                    'Clear Filters',
                    style: TextStyle(
                      color: wardGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ERROR STATE
  Widget _errorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 45,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load notices',
              style: TextStyle(
                color: wardDarkGreen,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _loadNotices();
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: wardGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
