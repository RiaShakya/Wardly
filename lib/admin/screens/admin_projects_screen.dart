
import 'package:flutter/material.dart';
import 'package:wardly_app/shared/services/api_service.dart';

const Color emerald = Color(0xFF087F5B);
const Color darkGreen = Color(0xFF102E25);
const Color pageColor = Color(0xFFF3F7F5);

class AdminProjectsScreen extends StatefulWidget {
  const AdminProjectsScreen({super.key});

  @override
  State<AdminProjectsScreen> createState() =>
      _AdminProjectsScreenState();
}

class _AdminProjectsScreenState extends State<AdminProjectsScreen> {
  String selectedMunicipality = 'all';
  String selectedWard = 'all';

  Future<_ProjectsData>? dataFuture;

  @override
  void initState() {
    super.initState();
    dataFuture = _loadData();
  }

  Future<_ProjectsData> _loadData() async {
    final results = await Future.wait([
      ApiService.getAdminMunicipalities(),
      ApiService.getAdminProjects(),
    ]);

    final municipalities = List<dynamic>.from(results[0]);
    final rawProjects = List<dynamic>.from(results[1]);

    final projects = rawProjects.map((item) {
      final project = Map<String, dynamic>.from(item as Map);

      return <String, dynamic>{
        'id': _value(project, ['ProjectID', 'projectId', 'id']),
        'name': _value(project, ['Name', 'name']) ?? 'Untitled Project',
        'description': _value(project, ['Description', 'description']),
        'category': _value(project, ['Category', 'category']),
        'location': _value(project, ['Location', 'location']),
        'municipality': _value(project, ['Municipality', 'municipality']),
        'wardNumber': _value(
          project,
          ['WardNumber', 'wardNumber', 'ward_number'],
        ),
        'budget': _value(project, ['Budget', 'budget']) ?? 0,
        'progress': _value(project, ['Progress', 'progress']) ?? 0,
        'status': _value(project, ['Status', 'status']) ?? 'Planned',
        'startDate': _value(project, ['StartDate', 'startDate']),
        'endDate': _value(project, ['EndDate', 'endDate']),
        'imageURL': _value(project, ['ImageURL', 'imageURL']),
      };
    }).toList();

    return _ProjectsData(
      municipalities: municipalities,
      projects: projects,
    );
  }

  static dynamic _value(
      Map<String, dynamic> map,
      List<String> possibleKeys,
      ) {
    for (final key in possibleKeys) {
      if (map.containsKey(key)) return map[key];
    }

    // SQL/API responses may use different letter casing.
    for (final entry in map.entries) {
      for (final key in possibleKeys) {
        if (entry.key.toLowerCase() == key.toLowerCase()) {
          return entry.value;
        }
      }
    }

    return null;
  }

  String _municipalityName(dynamic municipality) {
    if (municipality is! Map) return '';

    final map = Map<String, dynamic>.from(municipality);

    return _value(map, ['Name', 'name', 'MunicipalityName'])
        ?.toString() ??
        '';
  }

  List<String> _getWards(
      String municipalityName,
      List<dynamic> municipalities,
      List<Map<String, dynamic>> projects,
      ) {
    final selected = municipalities.where((municipality) {
      return _municipalityName(municipality) == municipalityName;
    }).toList();

    if (selected.isNotEmpty && selected.first is Map) {
      final municipality =
      Map<String, dynamic>.from(selected.first as Map);

      final rawWards = _value(
        municipality,
        ['wards', 'Wards', 'WardNumbers', 'wardNumbers'],
      );

      if (rawWards is List && rawWards.isNotEmpty) {
        return rawWards.map((ward) {
          if (ward is Map) {
            final wardMap = Map<String, dynamic>.from(ward);
            return _value(
              wardMap,
              ['WardNumber', 'wardNumber', 'Number', 'number'],
            )?.toString() ??
                '';
          }

          return ward.toString();
        }).where((ward) => ward.isNotEmpty).toSet().toList()
          ..sort(_compareWards);
      }
    }

    // Fallback: derive available wards from projects in this municipality.
    final wards = projects
        .where((project) =>
    project['municipality']?.toString() == municipalityName)
        .map((project) => project['wardNumber']?.toString() ?? '')
        .where((ward) => ward.isNotEmpty)
        .toSet()
        .toList();

    wards.sort(_compareWards);
    return wards;
  }

  int _compareWards(String a, String b) {
    final numberA = int.tryParse(a);
    final numberB = int.tryParse(b);

    if (numberA != null && numberB != null) {
      return numberA.compareTo(numberB);
    }

    return a.compareTo(b);
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Not specified';

    DateTime? date;

    if (value is DateTime) {
      date = value;
    } else {
      date = DateTime.tryParse(value.toString());
    }

    if (date == null) return 'Not specified';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  double _progressValue(dynamic value) {
    final number = value is num
        ? value.toDouble()
        : double.tryParse(value?.toString() ?? '') ?? 0;

    return number.clamp(0.0, 100.0);
  }

  String _money(dynamic value) {
    final number = value is num
        ? value
        : num.tryParse(value?.toString() ?? '') ?? 0;

    return number.toString();
  }

  // ======================================================
  // PROJECT DETAILS
  // ======================================================

  void showProjectDetails(
      BuildContext context,
      Map<String, dynamic> project,
      ) {
    final progress = _progressValue(project['progress']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.88,
          ),
          decoration: const BoxDecoration(
            color: pageColor,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              darkGreen,
                              Color(0xFF176B45),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(19),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.construction_rounded,
                              color: Color(0xFFB8E8D0),
                              size: 30,
                            ),
                            const SizedBox(height: 13),
                            Text(
                              project['name']?.toString() ??
                                  'Untitled Project',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              project['category']?.toString() ??
                                  'Category not specified',
                              style: const TextStyle(
                                color: Color(0xFFD5E7DD),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Project Information',
                        style: TextStyle(
                          color: darkGreen,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _detailRow(
                        Icons.category_outlined,
                        'Category',
                        project['category']?.toString() ?? 'Not specified',
                      ),
                      _detailRow(
                        Icons.location_on_outlined,
                        'Location',
                        project['location']?.toString() ?? 'Not specified',
                      ),
                      _detailRow(
                        Icons.location_city_outlined,
                        'Municipality',
                        project['municipality']?.toString() ??
                            'Not specified',
                      ),
                      _detailRow(
                        Icons.home_work_outlined,
                        'Ward Number',
                        project['wardNumber']?.toString() ??
                            'Not specified',
                      ),
                      _detailRow(
                        Icons.currency_rupee,
                        'Estimated Budget',
                        'NPR ${_money(project['budget'])}',
                      ),
                      _detailRow(
                        Icons.calendar_today_outlined,
                        'Start Date',
                        formatDate(project['startDate']),
                      ),
                      _detailRow(
                        Icons.event_outlined,
                        'Completion Date',
                        formatDate(project['endDate']),
                      ),
                      _detailRow(
                        Icons.flag_outlined,
                        'Status',
                        project['status']?.toString() ?? 'Planned',
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Project Description',
                        style: TextStyle(
                          color: darkGreen,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFE3ECE6),
                          ),
                        ),
                        child: Text(
                          project['description']?.toString() ??
                              'No description available.',
                          style: const TextStyle(
                            color: Color(0xFF52645A),
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFE3ECE6),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Project Progress',
                                  style: TextStyle(
                                    color: darkGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${progress.toInt()}%',
                                  style: const TextStyle(
                                    color: emerald,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value: progress / 100,
                                minHeight: 9,
                                color: emerald,
                                backgroundColor:
                                emerald.withValues(alpha: 0.12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: emerald,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => Navigator.pop(sheetContext),
                          child: const Text('Close Details'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFFE4F3EB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: emerald,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // LOCATION FILTER
  // ======================================================

  bool _matchesLocation(
      Map<String, dynamic> project,
      String municipality,
      String ward,
      ) {
    if (municipality != 'all' &&
        project['municipality']?.toString() != municipality) {
      return false;
    }

    if (ward != 'all' &&
        project['wardNumber']?.toString() != ward) {
      return false;
    }

    return true;
  }

  // ======================================================
  // SUMMARY
  // ======================================================

  Widget _summary(String label, int value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFD5E7DD),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ======================================================
  // STATUS BADGE
  // ======================================================

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF087F5B);
      case 'ongoing':
        return const Color(0xFFD97706);
      case 'planned':
        return const Color(0xFF64748B);
      default:
        return const Color(0xFF64748B);
    }
  }

  // ======================================================
  // PROJECT CARD
  // ======================================================

  Widget _projectCard(
      BuildContext context,
      Map<String, dynamic> project,
      ) {
    final progress = _progressValue(project['progress']);
    final status = project['status']?.toString() ?? 'Planned';
    final statusColor = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE3ECE6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showProjectDetails(context, project),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4F3EB),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.construction_rounded,
                      color: emerald,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project['name']?.toString() ??
                              'Untitled Project',
                          style: const TextStyle(
                            color: darkGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          project['municipality']?.toString() ??
                              'Municipality not specified',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: emerald,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F7F5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.home_work_outlined,
                      color: emerald,
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Ward ${project['wardNumber'] ?? 'N/A'}'
                            ' • ${project['location'] ?? 'Location not specified'}',
                        style: const TextStyle(
                          color: Color(0xFF52645A),
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${progress.toInt()}% completed',
                    style: const TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress / 100,
                  minHeight: 8,
                  backgroundColor: emerald.withValues(alpha: 0.12),
                  color: emerald,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.currency_rupee,
                    size: 16,
                    color: emerald,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'NPR ${_money(project['budget'])}',
                    style: const TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'View Details',
                    style: TextStyle(
                      color: emerald,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ======================================================
  // PROJECT LIST AND SUMMARY
  // ======================================================

  Widget _buildProjects(
      BuildContext context,
      List<Map<String, dynamic>> allProjects,
      ) {
    final projects = allProjects
        .where(
          (project) => _matchesLocation(
        project,
        selectedMunicipality,
        selectedWard,
      ),
    )
        .toList();

    final ongoing = projects.where(
          (p) => p['status'].toString().toLowerCase() == 'ongoing',
    ).length;

    final completed = projects.where(
          (p) => p['status'].toString().toLowerCase() == 'completed',
    ).length;

    final planned = projects.where(
          (p) => p['status'].toString().toLowerCase() == 'planned',
    ).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
      children: [
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                darkGreen,
                Color(0xFF176B45),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.apartment_rounded,
                color: Color(0xFFB8E8D0),
                size: 30,
              ),
              const SizedBox(height: 13),
              const Text(
                'WARD DEVELOPMENT OVERVIEW',
                style: TextStyle(
                  color: Color(0xFFB8E8D0),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Development Projects',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 21),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _summary('Total', projects.length),
                  _summary('Ongoing', ongoing),
                  _summary('Completed', completed),
                  _summary('Planned', planned),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'All Development Projects',
          style: TextStyle(
            color: darkGreen,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Select a project to view its full information.',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 15),
        if (projects.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFE3ECE6),
              ),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.business_center_outlined,
                  size: 48,
                  color: emerald,
                ),
                SizedBox(height: 13),
                Text(
                  'No Projects Found',
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'There are no projects matching the selected '
                      'municipality and ward.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ...projects.map((project) => _projectCard(context, project)),
      ],
    );
  }

  // ======================================================
  // MAIN SCREEN
  // ======================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      body: FutureBuilder<_ProjectsData>(
        future: dataFuture ??= _loadData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: emerald),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 42,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load projects or municipalities.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: darkGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          dataFuture = _loadData();
                        });
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: emerald,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;
          final municipalities = data.municipalities;
          final projects = data.projects;

          final municipalityNames = municipalities
              .map(_municipalityName)
              .where((name) => name.isNotEmpty)
              .toSet()
              .toList()
            ..sort();

          final effectiveMunicipality =
          selectedMunicipality == 'all' ||
              municipalityNames.contains(selectedMunicipality)
              ? selectedMunicipality
              : 'all';

          final wards = effectiveMunicipality == 'all'
              ? <String>[]
              : _getWards(
            effectiveMunicipality,
            municipalities,
            projects,
          );

          final effectiveWard =
          wards.contains(selectedWard) ? selectedWard : 'all';

          return Column(
            children: [
              // HEADER
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  12,
                  MediaQuery.of(context).padding.top + 10,
                  20,
                  22,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      darkGreen,
                      Color(0xFF176B45),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(23),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                      tooltip: 'Back',
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WARDLY  /  ADMINISTRATION',
                            style: TextStyle(
                              color: Color(0xFFB8E8D0),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.4,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Development Projects',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Monitor development activities across municipalities.',
                            style: TextStyle(
                              color: Color(0xFFD5E7DD),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // FILTER SECTION
              Container(
                margin: const EdgeInsets.fromLTRB(16, 17, 16, 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: const Color(0xFFE3ECE6),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.025),
                      blurRadius: 9,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.filter_list_rounded,
                          color: emerald,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Filter Projects',
                          style: TextStyle(
                            color: darkGreen,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: effectiveMunicipality,
                      isExpanded: true,
                      decoration: _filterDecoration(
                        'Municipality',
                        Icons.location_city_outlined,
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: 'all',
                          child: Text('All Municipalities'),
                        ),
                        ...municipalityNames.map(
                              (name) => DropdownMenuItem(
                            value: name,
                            child: Text(
                              name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedMunicipality = value ?? 'all';
                          selectedWard = 'all';
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: effectiveWard,
                      isExpanded: true,
                      decoration: _filterDecoration(
                        'Ward',
                        Icons.home_work_outlined,
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: 'all',
                          child: Text('All Wards'),
                        ),
                        ...wards.map(
                              (ward) => DropdownMenuItem(
                            value: ward,
                            child: Text('Ward $ward'),
                          ),
                        ),
                      ],
                      onChanged: effectiveMunicipality == 'all' ||
                          wards.isEmpty
                          ? null
                          : (value) {
                        setState(() {
                          selectedWard = value ?? 'all';
                        });
                      },
                    ),
                  ],
                ),
              ),

              // PROJECT LIST
              Expanded(
                child: _buildProjects(context, projects),
              ),
            ],
          );
        },
      ),
    );
  }

  InputDecoration _filterDecoration(
      String label,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
        color: emerald,
      ),
      filled: true,
      fillColor: const Color(0xFFF6F9F7),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFDCE8E0),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFDCE8E0),
        ),
      ),
    );
  }
}

class _ProjectsData {
  final List<dynamic> municipalities;
  final List<Map<String, dynamic>> projects;

  const _ProjectsData({
    required this.municipalities,
    required this.projects,
  });
}
