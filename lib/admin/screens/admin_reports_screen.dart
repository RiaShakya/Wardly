
import 'package:flutter/material.dart';

import 'package:wardly_app/shared/services/api_service.dart';
import 'admin_report_details_screen.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String selectedStatus = 'All';
  String searchQuery = '';
  String selectedMunicipality = 'All';
  String selectedWard = 'All';

  late Future<List<dynamic>> reportsFuture;

  final List<String> statuses = [
    'All',
    'Pending',
    'In Progress',
    'Resolved',
  ];

  static const Color primaryGreen = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF102E25);
  static const Color pageBackground = Color(0xFFF3F7F5);
  static const Color textDark = Color(0xFF20332B);
  static const Color textMuted = Color(0xFF7B8982);

  @override
  void initState() {
    super.initState();
    reportsFuture = ApiService.getAdminReports();
  }

  Future<void> refreshReports() async {
    final future = ApiService.getAdminReports();

    setState(() {
      reportsFuture = future;
    });

    await future;
  }

  // Supports both SQL Server PascalCase and lowercase JSON keys.
  dynamic field(Map<String, dynamic> data, String key) {
    if (data.containsKey(key)) return data[key];

    final lowerKey = key.isEmpty
        ? key
        : '${key[0].toLowerCase()}${key.substring(1)}';

    if (data.containsKey(lowerKey)) return data[lowerKey];

    final upperKey = key.toUpperCase();

    if (data.containsKey(upperKey)) return data[upperKey];

    return null;
  }

  String value(
      Map<String, dynamic> data,
      String key, {
        String fallback = '',
      }) {
    final result = field(data, key);

    if (result == null || result.toString().trim().isEmpty) {
      return fallback;
    }

    return result.toString();
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return const Color(0xFF16865D);
      case 'in progress':
        return const Color(0xFFD58A22);
      case 'pending':
      default:
        return const Color(0xFFD9534F);
    }
  }

  IconData statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Icons.check_circle_outline_rounded;
      case 'in progress':
        return Icons.autorenew_rounded;
      case 'pending':
      default:
        return Icons.schedule_rounded;
    }
  }

  String formatDate(dynamic timestamp) {
    if (timestamp == null) return 'Date unavailable';

    DateTime? date;

    if (timestamp is DateTime) {
      date = timestamp;
    } else {
      date = DateTime.tryParse(timestamp.toString());
    }

    if (date == null) return 'Date unavailable';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void showReportDetails(
      BuildContext context,
      Map<String, dynamic> data,
      String reportId,
      ) {
    // Preserve the original SQL fields and add lowercase aliases
    // for compatibility with the existing details screen.
    final report = Map<String, dynamic>.from(data);

    report['reportId'] = reportId;
    report['title'] = value(data, 'Title', fallback: 'Untitled Report');
    report['category'] = value(data, 'Category');
    report['location'] = value(data, 'Location');
    report['description'] = value(data, 'Description');
    report['status'] = value(data, 'Status', fallback: 'Pending');
    report['imageUrl'] = value(data, 'ImageURL');
    report['municipality'] = value(data, 'Municipality');
    report['wardNumber'] = value(data, 'WardNumber');
    report['createdAt'] = field(data, 'CreatedAt');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminReportDetailsScreen(
          report: report,
          reportId: reportId,
        ),
      ),
    );
  }

  void resetFilters() {
    setState(() {
      selectedStatus = 'All';
      selectedMunicipality = 'All';
      selectedWard = 'All';
      searchQuery = '';
    });
  }

  Widget thumbnailPlaceholder({double size = 94}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFE8F3ED),
        borderRadius: BorderRadius.circular(13),
      ),
      child: const Icon(
        Icons.image_outlined,
        size: 34,
        color: primaryGreen,
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF102E25),
            Color(0xFF18543E),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: darkGreen.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -15,
            child: Icon(
              Icons.assignment_rounded,
              size: 115,
              color: Colors.white.withOpacity(0.07),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'WARDLY  /  ADMINISTRATION',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const SizedBox(height: 17),
              const Text(
                'Report Management',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Monitor and manage public reports across all municipalities.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.76),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 17),
              Row(
                children: [
                  Icon(
                    Icons.public_rounded,
                    size: 15,
                    color: Colors.white.withOpacity(0.85),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'System-wide report overview',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildSectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            color: textMuted,
          ),
        ),
      ],
    );
  }

  Widget buildSearchField() {
    return TextField(
      onChanged: (value) {
        setState(() {
          searchQuery = value.toLowerCase().trim();
        });
      },
      decoration: InputDecoration(
        hintText: 'Search title, category, location or ward...',
        hintStyle: const TextStyle(
          color: Color(0xFF9AA69F),
          fontSize: 12,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: primaryGreen,
          size: 21,
        ),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
          onPressed: () {
            setState(() {
              searchQuery = '';
            });
          },
          icon: const Icon(
            Icons.close_rounded,
            size: 18,
            color: textMuted,
          ),
        )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0xFFE5ECE8),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryGreen,
            width: 1.4,
          ),
        ),
      ),
    );
  }

  InputDecoration filterDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        fontSize: 12,
        color: textMuted,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE5ECE8),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: primaryGreen,
        ),
      ),
    );
  }

  Widget buildMunicipalityFilters(
      List<String> municipalityOptions,
      List<String> wardOptions,
      String municipalityValue,
      String wardValue,
      ) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<String>(
            value: municipalityValue,
            isExpanded: true,
            decoration: filterDecoration('Municipality'),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: primaryGreen,
            ),
            items: [
              const DropdownMenuItem(
                value: 'All',
                child: Text(
                  'All Municipalities',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12),
                ),
              ),
              ...municipalityOptions.map((municipality) {
                return DropdownMenuItem(
                  value: municipality,
                  child: Text(
                    municipality,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              }),
            ],
            onChanged: (value) {
              setState(() {
                selectedMunicipality = value ?? 'All';
                selectedWard = 'All';
              });
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<String>(
            value: wardValue,
            isExpanded: true,
            decoration: filterDecoration('Ward'),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: primaryGreen,
            ),
            items: [
              const DropdownMenuItem(
                value: 'All',
                child: Text(
                  'All Wards',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              ...wardOptions.map((ward) {
                return DropdownMenuItem(
                  value: ward,
                  child: Text(
                    'Ward $ward',
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              }),
            ],
            onChanged: municipalityValue == 'All'
                ? null
                : (value) {
              setState(() {
                selectedWard = value ?? 'All';
              });
            },
          ),
        ),
      ],
    );
  }

  Widget buildStatusFilters() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = statuses[index];
          final isSelected = selectedStatus == status;

          return ChoiceChip(
            label: Text(status),
            selected: isSelected,
            showCheckmark: false,
            selectedColor: primaryGreen,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: isSelected
                  ? primaryGreen
                  : const Color(0xFFE5ECE8),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : textDark,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
            onSelected: (_) {
              setState(() {
                selectedStatus = status;
              });
            },
          );
        },
      ),
    );
  }

  Widget buildReportCard(Map<String, dynamic> data) {
    final reportId = value(
      data,
      'ReportID',
      fallback: value(data, 'Id', fallback: ''),
    );

    final title = value(
      data,
      'Title',
      fallback: 'Untitled Report',
    );

    final category = value(
      data,
      'Category',
      fallback: 'Uncategorized',
    );

    final location = value(
      data,
      'Location',
      fallback: 'Location unavailable',
    );

    final description = value(data, 'Description');

    final status = value(
      data,
      'Status',
      fallback: 'Pending',
    );

    final imageUrl = value(data, 'ImageURL');

    final municipality = value(
      data,
      'Municipality',
      fallback: 'Not specified',
    );

    final ward = value(data, 'WardNumber');

    final color = statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE9EFEB),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173C2E).withOpacity(0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: reportId.isEmpty
              ? null
              : () {
            showReportDetails(
              context,
              data,
              reportId,
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: imageUrl.isNotEmpty
                          ? Image.network(
                        imageUrl,
                        width: 94,
                        height: 104,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            thumbnailPlaceholder(),
                      )
                          : thumbnailPlaceholder(),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.3,
                                    fontWeight: FontWeight.w800,
                                    color: textDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        statusIcon(status),
                                        size: 11,
                                        color: color,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          status,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: color,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF4EE),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              category,
                              style: const TextStyle(
                                color: primaryGreen,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 9),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_city_rounded,
                                size: 14,
                                color: textMuted,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  municipality,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: textMuted,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                ward.isNotEmpty
                                    ? 'Ward $ward'
                                    : 'Ward not specified',
                                style: const TextStyle(
                                  color: textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (location.isNotEmpty || description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(
                    height: 1,
                    color: Color(0xFFEDF1EE),
                  ),
                  const SizedBox(height: 10),
                  if (location.isNotEmpty)
                    Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: primaryGreen,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF68776F),
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 12,
                      color: textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      formatDate(field(data, 'CreatedAt')),
                      style: const TextStyle(
                        color: textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'View details',
                      style: TextStyle(
                        color: primaryGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: primaryGreen,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F3ED),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                size: 42,
                color: primaryGreen,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No reports found',
              style: TextStyle(
                color: textDark,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try changing your search or filters.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.redAccent,
              size: 45,
            ),
            const SizedBox(height: 14),
            const Text(
              'Unable to load reports',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: textDark,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textMuted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  reportsFuture = ApiService.getAdminReports();
                });
              },
              icon: const Icon(Icons.refresh_rounded),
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

  Widget buildReportsContent(List<dynamic> rawReports) {
    final reports = rawReports
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    final pendingCount = reports.where((data) {
      return value(data, 'Status', fallback: 'Pending').toLowerCase() ==
          'pending';
    }).length;

    final inProgressCount = reports.where((data) {
      return value(data, 'Status').toLowerCase() == 'in progress';
    }).length;

    final resolvedCount = reports.where((data) {
      return value(data, 'Status').toLowerCase() == 'resolved';
    }).length;

    // Municipality names are used directly because the reports
    // API does not currently establish a MunicipalityID field.
    final municipalitySet = <String>{};

    for (final data in reports) {
      final municipality = value(data, 'Municipality');

      if (municipality.isNotEmpty) {
        municipalitySet.add(municipality);
      }
    }

    final municipalityOptions = municipalitySet.toList()..sort();

    final municipalityValue =
    selectedMunicipality == 'All' ||
        municipalityOptions.contains(selectedMunicipality)
        ? selectedMunicipality
        : 'All';

    final wardSet = <String>{};

    for (final data in reports) {
      final municipality = value(data, 'Municipality');
      final ward = value(data, 'WardNumber');

      if (municipalityValue != 'All' &&
          municipality == municipalityValue &&
          ward.isNotEmpty) {
        wardSet.add(ward);
      }
    }

    final wardOptions = wardSet.toList()
      ..sort((a, b) {
        final numberA = int.tryParse(a);
        final numberB = int.tryParse(b);

        if (numberA != null && numberB != null) {
          return numberA.compareTo(numberB);
        }

        return a.compareTo(b);
      });

    final wardValue = selectedWard == 'All' ||
        wardOptions.contains(selectedWard)
        ? selectedWard
        : 'All';

    final filteredReports = reports.where((data) {
      final status = value(
        data,
        'Status',
        fallback: 'Pending',
      );

      final title = value(data, 'Title').toLowerCase();
      final category = value(data, 'Category').toLowerCase();
      final location = value(data, 'Location').toLowerCase();
      final municipality = value(data, 'Municipality').toLowerCase();
      final ward = value(data, 'WardNumber');

      final matchesStatus = selectedStatus == 'All' ||
          status.toLowerCase() == selectedStatus.toLowerCase();

      final matchesSearch = title.contains(searchQuery) ||
          category.contains(searchQuery) ||
          location.contains(searchQuery) ||
          municipality.contains(searchQuery) ||
          ward.toLowerCase().contains(searchQuery);

      final matchesMunicipality = municipalityValue == 'All' ||
          value(data, 'Municipality') == municipalityValue;

      final matchesWard =
          wardValue == 'All' || ward == wardValue;

      return matchesStatus &&
          matchesSearch &&
          matchesMunicipality &&
          matchesWard;
    }).toList();

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: primaryGreen,
            onRefresh: refreshReports,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: buildHeader(),
                  ),
                ),

                // Summary section
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: buildSectionHeading(
                      'Report Overview',
                      'Live summary of all submitted reports',
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 13, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        _SummaryCard(
                          title: 'Total',
                          count: reports.length,
                          color: primaryGreen,
                          icon: Icons.description_outlined,
                        ),
                        const SizedBox(width: 8),
                        _SummaryCard(
                          title: 'Pending',
                          count: pendingCount,
                          color: const Color(0xFFD9534F),
                          icon: Icons.schedule_rounded,
                        ),
                        const SizedBox(width: 8),
                        _SummaryCard(
                          title: 'In Progress',
                          count: inProgressCount,
                          color: const Color(0xFFD58A22),
                          icon: Icons.autorenew_rounded,
                        ),
                        const SizedBox(width: 8),
                        _SummaryCard(
                          title: 'Resolved',
                          count: resolvedCount,
                          color: const Color(0xFF16865D),
                          icon: Icons.check_circle_outline_rounded,
                        ),
                      ],
                    ),
                  ),
                ),

                // Search and filters
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 23, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: buildSectionHeading(
                      'Find Reports',
                      'Search and filter reports by status and location',
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 13, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: buildSearchField(),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 11, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: buildMunicipalityFilters(
                      municipalityOptions,
                      wardOptions,
                      municipalityValue,
                      wardValue,
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 13, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: buildStatusFilters(),
                  ),
                ),

                // Report list heading
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 23, 18, 0),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'All Reports',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: textDark,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5F2EA),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${filteredReports.length} found',
                            style: const TextStyle(
                              color: primaryGreen,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Report cards
                if (filteredReports.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: buildEmptyState(),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 13, 16, 25),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          return buildReportCard(
                            filteredReports[index],
                          );
                        },
                        childCount: filteredReports.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Report Management',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset filters',
            onPressed: resetFilters,
            icon: const Icon(Icons.filter_alt_off_rounded),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryGreen,
              ),
            );
          }

          if (snapshot.hasError) {
            return buildErrorState(snapshot.error!);
          }

          return buildReportsContent(snapshot.data ?? []);
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 105),
        padding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 3,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFFE8EFEB),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF173C2E).withOpacity(0.035),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 19,
            ),
            const SizedBox(height: 7),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 9,
                  color: Color(0xFF75847B),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
