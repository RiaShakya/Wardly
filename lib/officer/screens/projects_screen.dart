
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/app_settings.dart';

const Color emerald = Color(0xFF087F5B);
const Color darkGreen = Color(0xFF075B43);
const Color lightGreen = Color(0xFFE8F5EF);
const Color pageColor = Color(0xFFF5F8F6);

String projectText(String english) {
  if (AppSettings.instance.selectedLanguage != 'Nepali') {
    return english;
  }

  const translations = {
    'Development Projects': 'विकास परियोजनाहरू',
    'Add Project': 'परियोजना थप्नुहोस्',
    'Delete Project?': 'परियोजना मेटाउने?',
    'Are you sure you want to delete this project?':
    'के तपाईं यो परियोजना मेटाउन निश्चित हुनुहुन्छ?',
    'Cancel': 'रद्द गर्नुहोस्',
    'Delete': 'मेटाउनुहोस्',
    'Project deleted successfully.': 'परियोजना सफलतापूर्वक मेटियो।',
    'Unable to delete project:': 'परियोजना मेटाउन सकिएन:',
    'Please log in again.': 'कृपया फेरि लगइन गर्नुहोस्।',
    'Approved officer profile not found.':
    'स्वीकृत वडा अधिकारीको प्रोफाइल फेला परेन।',
    'Your ward information is incomplete.':
    'तपाईंको वडा सम्बन्धी जानकारी अपूर्ण छ।',
    'Unable to load projects.': 'परियोजनाहरू लोड गर्न सकिएन।',
    'Ward Development': 'वडा विकास',
    'Building a better community': 'राम्रो समुदाय निर्माण',
    'Total': 'जम्मा',
    'Ongoing': 'सञ्चालनमा',
    'Completed': 'सम्पन्न',
    'Planned': 'योजनाबद्ध',
    'All Projects': 'सबै परियोजनाहरू',
    'No projects yet': 'अहिलेसम्म कुनै परियोजना छैन',
    'Tap Add Project to create your first project.':
    'पहिलो परियोजना बनाउन परियोजना थप्नुहोस् थिच्नुहोस्।',
    'Untitled Project': 'नाम नभएको परियोजना',
    'Location not specified': 'स्थान उल्लेख गरिएको छैन',
    'Edit Project': 'परियोजना सम्पादन गर्नुहोस्',
    'Progress': 'प्रगति',
    'completed': 'सम्पन्न',
    'Create New Project': 'नयाँ परियोजना सिर्जना गर्नुहोस्',
    'New Development Project': 'नयाँ विकास परियोजना',
    'Enter the project information below to manage your ward development activities.':
    'वडाका विकास गतिविधिहरू व्यवस्थापन गर्न तल परियोजनाको जानकारी भर्नुहोस्।',
    'Basic Information': 'आधारभूत जानकारी',
    'Project Name': 'परियोजनाको नाम',
    'e.g. Community Road Improvement': 'जस्तै: सामुदायिक सडक सुधार',
    'Project Category': 'परियोजनाको श्रेणी',
    'Select project category': 'परियोजनाको श्रेणी छान्नुहोस्',
    'No categories available. Please contact the Admin.':
    'कुनै श्रेणी उपलब्ध छैन। कृपया प्रशासकलाई सम्पर्क गर्नुहोस्।',
    'Unable to load categories.': 'श्रेणीहरू लोड गर्न सकिएन।',
    'e.g. Road, Water, Sanitation': 'जस्तै: सडक, खानेपानी, सरसफाइ',
    'Project Location': 'परियोजनाको स्थान',
    'Enter project location': 'परियोजनाको स्थान लेख्नुहोस्',
    'Project Description': 'परियोजनाको विवरण',
    'Describe the project and its objectives':
    'परियोजना र यसका उद्देश्यहरू वर्णन गर्नुहोस्',
    'Budget & Timeline': 'बजेट र समयसीमा',
    'Estimated Budget (NPR)': 'अनुमानित बजेट (नेरु)',
    'Enter estimated budget': 'अनुमानित बजेट लेख्नुहोस्',
    'Start Date': 'सुरु मिति',
    'Completion Date': 'सम्पन्न मिति',
    'Select date': 'मिति छान्नुहोस्',
    'Project Status': 'परियोजनाको स्थिति',
    'Project Progress': 'परियोजनाको प्रगति',
    'Adjust the slider to show the current completion level.':
    'हालको सम्पन्नताको स्तर देखाउन स्लाइडर मिलाउनुहोस्।',
    'Saving Project...': 'परियोजना सुरक्षित हुँदैछ...',
    'Update Project': 'परियोजना अपडेट गर्नुहोस्',
    'Create Project': 'परियोजना सिर्जना गर्नुहोस्',
    'Project updated successfully!': 'परियोजना सफलतापूर्वक अपडेट भयो!',
    'Project created successfully!': 'परियोजना सफलतापूर्वक सिर्जना भयो!',
    'Please select both project dates.':
    'कृपया परियोजनाका दुवै मिति छान्नुहोस्।',
    'Completion date cannot be before start date.':
    'सम्पन्न मिति सुरु मितिभन्दा अगाडिको हुन मिल्दैन।',
    'Please enter': 'कृपया प्रविष्ट गर्नुहोस्',
    'Enter a valid budget greater than zero.':
    'शून्यभन्दा बढीको मान्य बजेट प्रविष्ट गर्नुहोस्।',
    'Unable to save project:': 'परियोजना सुरक्षित गर्न सकिएन:',
    'Project Name is required.': 'परियोजनाको नाम आवश्यक छ।',
    'Project Category is required.': 'परियोजनाको श्रेणी आवश्यक छ।',
    'Project Location is required.': 'परियोजनाको स्थान आवश्यक छ।',
    'Project Description is required.': 'परियोजनाको विवरण आवश्यक छ।',
    'Estimated Budget (NPR) is required.': 'अनुमानित बजेट आवश्यक छ।',
  };

  return translations[english] ?? english;
}

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  Stream<QuerySnapshot<Map<String, dynamic>>>? projectsStream;

  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProjects();
  }

  Future<void> loadProjects() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Please log in again.');
      }

      final officer = await FirebaseFirestore.instance
          .collection('officers')
          .doc(user.uid)
          .get();

      final data = officer.data();

      if (!officer.exists || data?['approved'] != true) {
        throw Exception('Approved officer profile not found.');
      }

      final municipality = data?['municipality'];
      final wardNumber = data?['wardNumber'];

      if (municipality == null || wardNumber == null) {
        throw Exception('Your ward information is incomplete.');
      }

      projectsStream = FirebaseFirestore.instance
          .collection('projects')
          .where('municipality', isEqualTo: municipality)
          .where('wardNumber', isEqualTo: wardNumber)
          .snapshots();

      if (mounted) {
        setState(() => loading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          errorMessage = e.toString();
        });
      }
    }
  }

  Future<void> openProjectForm({
    String? documentId,
    Map<String, dynamic>? project,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProjectFormScreen(
          documentId: documentId,
          project: project,
        ),
      ),
    );
  }

  Future<void> deleteProject(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(projectText('Delete Project?')),
        content: Text(
          projectText('Are you sure you want to delete this project?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(projectText('Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(projectText('Delete')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('projects')
          .doc(id)
          .delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(projectText('Project deleted successfully.')),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${projectText('Unable to delete project:')} $e',
          ),
        ),
      );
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
          backgroundColor: isDark ? colors.surface : pageColor,
          appBar: AppBar(
            backgroundColor: isDark ? colors.surface : emerald,
            foregroundColor:
            isDark ? colors.onSurface : Colors.white,
            elevation: 0,
            title: Text(
              projectText('Development Projects'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: emerald,
            foregroundColor: Colors.white,
            onPressed: () => openProjectForm(),
            icon: const Icon(Icons.add),
            label: Text(projectText('Add Project')),
          ),
          body: loading
              ? const Center(
            child: CircularProgressIndicator(color: emerald),
          )
              : errorMessage != null
              ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                errorMessage!
                    .replaceFirst('Exception: ', '')
                    .split(':')
                    .first
                    .trim(),
                style: TextStyle(color: colors.onSurface),
              ),
            ),
          )
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: projectsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    projectText('Unable to load projects.'),
                    style: TextStyle(color: colors.onSurface),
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

              final projects = snapshot.data!.docs.map((doc) {
                return {
                  ...doc.data(),
                  'id': doc.id,
                };
              }).toList();

              final ongoing = projects
                  .where((p) => p['status'] == 'Ongoing')
                  .length;

              final completed = projects
                  .where((p) => p['status'] == 'Completed')
                  .length;

              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  18, 20, 18, 100,
                ),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [emerald, darkGreen],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.apartment_rounded,
                          color: Colors.white70,
                          size: 32,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          projectText('Ward Development'),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          projectText(
                            'Building a better community',
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _summary('Total', projects.length),
                            const SizedBox(width: 25),
                            _summary('Ongoing', ongoing),
                            const SizedBox(width: 25),
                            _summary('Completed', completed),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    projectText('All Projects'),
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (projects.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.business_center_outlined,
                            size: 50,
                            color: emerald,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            projectText('No projects yet'),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            projectText(
                              'Tap Add Project to create your first project.',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...projects.map(
                          (project) => _projectCard(project),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _summary(String label, int value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          projectText(label),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _projectCard(Map<String, dynamic> project) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = (project['progress'] as num?)?.toDouble() ?? 0;
    final status = project['status']?.toString() ?? 'Planned';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  project['name']?.toString().isNotEmpty == true
                      ? project['name'].toString()
                      : projectText('Untitled Project'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    openProjectForm(
                      documentId: project['id'],
                      project: project,
                    );
                  } else if (value == 'delete') {
                    deleteProject(project['id']);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(projectText('Edit Project')),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(projectText('Delete')),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            project['category']?.toString() ?? '',
            style: const TextStyle(
              color: emerald,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: emerald,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  project['location']?.toString().isNotEmpty == true
                      ? project['location'].toString()
                      : projectText('Location not specified'),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                projectText(status),
                style: TextStyle(
                  color: status == 'Completed'
                      ? emerald
                      : colors.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              Text(
                '${progress.toInt()}% ${projectText('completed')}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (progress / 100).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: emerald.withValues(
                alpha: isDark ? 0.18 : 0.12,
              ),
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
                'NPR ${project['budget'] ?? 0}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: colors.onSurface,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_forward_ios,
                size: 13,
                color: emerald,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProjectFormScreen extends StatefulWidget {
  final String? documentId;
  final Map<String, dynamic>? project;

  const ProjectFormScreen({
    super.key,
    this.documentId,
    this.project,
  });

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final locationController = TextEditingController();
  final descriptionController = TextEditingController();
  final budgetController = TextEditingController();

  String? selectedCategory;

  String status = 'Planned';
  double progress = 0;
  DateTime? startDate;
  DateTime? endDate;
  bool saving = false;

  bool get editing => widget.documentId != null;

  Stream<QuerySnapshot<Map<String, dynamic>>> get categoriesStream {
    return FirebaseFirestore.instance
        .collection('project_categories')
        .orderBy('name')
        .snapshots();
  }

  @override
  void initState() {
    super.initState();

    final p = widget.project;

    if (p != null) {
      nameController.text = p['name']?.toString() ?? '';

      selectedCategory = p['category']?.toString();
      categoryController.text = selectedCategory ?? '';

      locationController.text = p['location']?.toString() ?? '';
      descriptionController.text = p['description']?.toString() ?? '';
      budgetController.text = (p['budget'] ?? '').toString();

      status = p['status']?.toString() ?? 'Planned';
      progress = (p['progress'] as num?)?.toDouble() ?? 0;

      startDate = _readDate(p['startDate']);
      endDate = _readDate(p['endDate']);
    }
  }

  DateTime? _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    locationController.dispose();
    descriptionController.dispose();
    budgetController.dispose();
    super.dispose();
  }

  String dateText(DateTime? date) {
    if (date == null) return projectText('Select date');

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> chooseDate(bool isStart) async {
    final theme = Theme.of(context);

    final selected = await showDatePicker(
      context: context,
      initialDate: (isStart ? startDate : endDate) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(primary: emerald),
          ),
          child: child!,
        );
      },
    );

    if (selected != null && mounted) {
      setState(() {
        if (isStart) {
          startDate = selected;
        } else {
          endDate = selected;
        }
      });
    }
  }

  Future<void> saveProject() async {
    if (!formKey.currentState!.validate()) return;

    if (startDate == null || endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(projectText('Please select both project dates.')),
        ),
      );
      return;
    }

    if (endDate!.isBefore(startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            projectText('Completion date cannot be before start date.'),
          ),
        ),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Please log in again.');
      }

      final officer = await FirebaseFirestore.instance
          .collection('officers')
          .doc(user.uid)
          .get();

      final officerData = officer.data();

      if (!officer.exists || officerData?['approved'] != true) {
        throw Exception('Approved officer profile not found.');
      }

      final projectData = <String, dynamic>{
        'name': nameController.text.trim(),
        'category': categoryController.text.trim(),
        'location': locationController.text.trim(),
        'description': descriptionController.text.trim(),
        'budget': double.parse(budgetController.text.trim()),
        'progress': progress,
        'status': status,
        'startDate': Timestamp.fromDate(startDate!),
        'endDate': Timestamp.fromDate(endDate!),
        'municipality': officerData!['municipality'],
        'wardNumber': officerData['wardNumber'],
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final collection =
      FirebaseFirestore.instance.collection('projects');

      if (editing) {
        await collection.doc(widget.documentId).update(projectData);
      } else {
        projectData['createdBy'] = user.uid;
        projectData['createdAt'] = FieldValue.serverTimestamp();
        await collection.add(projectData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            projectText(
              editing
                  ? 'Project updated successfully!'
                  : 'Project created successfully!',
            ),
          ),
          backgroundColor: emerald,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${projectText('Unable to save project:')} $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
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
          backgroundColor: isDark ? colors.surface : pageColor,
          appBar: AppBar(
            backgroundColor: isDark ? colors.surface : emerald,
            foregroundColor:
            isDark ? colors.onSurface : Colors.white,
            elevation: 0,
            title: Text(
              projectText(
                editing ? 'Edit Project' : 'Create New Project',
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [emerald, darkGreen],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.add_business_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        projectText('New Development Project'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        projectText(
                          'Enter the project information below to manage your ward development activities.',
                        ),
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                _sectionTitle('Basic Information', Icons.info_outline),
                const SizedBox(height: 14),
                _field(
                  'Project Name',
                  nameController,
                  'e.g. Community Road Improvement',
                  Icons.business_outlined,
                ),

                // Category dropdown populated from Admin categories.
                _categoryDropdown(),

                _field(
                  'Project Location',
                  locationController,
                  'Enter project location',
                  Icons.location_on_outlined,
                ),
                _field(
                  'Project Description',
                  descriptionController,
                  'Describe the project and its objectives',
                  Icons.description_outlined,
                  maxLines: 4,
                ),
                const SizedBox(height: 12),
                _sectionTitle('Budget & Timeline', Icons.calendar_month),
                const SizedBox(height: 14),
                _field(
                  'Estimated Budget (NPR)',
                  budgetController,
                  'Enter estimated budget',
                  Icons.currency_rupee,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  isBudget: true,
                ),
                Row(
                  children: [
                    Expanded(
                      child: _dateField(
                        'Start Date',
                        startDate,
                            () => chooseDate(true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _dateField(
                        'Completion Date',
                        endDate,
                            () => chooseDate(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                _sectionTitle('Project Status', Icons.track_changes),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: ['Planned', 'Ongoing', 'Completed'].map((item) {
                    final selected = status == item;

                    return ChoiceChip(
                      label: Text(projectText(item)),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          status = item;
                          if (item == 'Completed') progress = 100;
                          if (item == 'Planned') progress = 0;
                        });
                      },
                      selectedColor: emerald.withValues(
                        alpha: isDark ? 0.28 : 0.16,
                      ),
                      backgroundColor: colors.surface,
                      labelStyle: TextStyle(
                        color: selected ? emerald : colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: selected ? emerald : colors.outlineVariant,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 23),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            projectText('Project Progress'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: colors.onSurface,
                            ),
                          ),
                          Text(
                            '${progress.toInt()}%',
                            style: const TextStyle(
                              color: emerald,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Slider(
                        value: progress.clamp(0.0, 100.0),
                        min: 0,
                        max: 100,
                        divisions: 20,
                        activeColor: emerald,
                        inactiveColor: emerald.withValues(
                          alpha: isDark ? 0.20 : 0.12,
                        ),
                        onChanged: (value) {
                          setState(() {
                            progress = value;

                            if (progress == 100) {
                              status = 'Completed';
                            } else if (progress > 0 && status == 'Planned') {
                              status = 'Ongoing';
                            }
                          });
                        },
                      ),
                      Text(
                        projectText(
                          'Adjust the slider to show the current completion level.',
                        ),
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 55,
                  child: FilledButton.icon(
                    onPressed: saving ? null : saveProject,
                    style: FilledButton.styleFrom(
                      backgroundColor: emerald,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    icon: saving
                        ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      projectText(
                        saving
                            ? 'Saving Project...'
                            : editing
                            ? 'Update Project'
                            : 'Create Project',
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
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

  Widget _categoryDropdown() {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            projectText('Project Category'),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: categoriesStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text(
                  projectText('Unable to load categories.'),
                  style: const TextStyle(color: Colors.red),
                );
              }

              if (!snapshot.hasData) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(
                      alpha: 0.35,
                    ),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: const Row(
                    children: [
                      SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: emerald,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text('Loading categories...'),
                    ],
                  ),
                );
              }

              final categoryNames = snapshot.data!.docs
                  .map((doc) => doc.data()['name']?.toString().trim() ?? '')
                  .where((name) => name.isNotEmpty)
                  .toSet()
                  .toList()
                ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

              // Keep an old category visible when editing a project,
              // even if that category has since been removed by Admin.
              if (selectedCategory != null &&
                  selectedCategory!.isNotEmpty &&
                  !categoryNames.contains(selectedCategory)) {
                categoryNames.add(selectedCategory!);
              }

              final validValue =
              categoryNames.contains(selectedCategory)
                  ? selectedCategory
                  : null;

              return DropdownButtonFormField<String>(
                value: validValue,
                isExpanded: true,
                decoration: InputDecoration(
                  hintText: projectText('Select project category'),
                  hintStyle: TextStyle(color: colors.onSurfaceVariant),
                  prefixIcon: const Icon(
                    Icons.category_outlined,
                    color: emerald,
                    size: 21,
                  ),
                  filled: true,
                  fillColor: colors.surfaceContainerHighest.withValues(
                    alpha: 0.35,
                  ),
                  contentPadding: const EdgeInsets.all(16),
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
                      color: emerald,
                      width: 1.5,
                    ),
                  ),
                ),
                items: categoryNames.map((name) {
                  return DropdownMenuItem<String>(
                    value: name,
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.onSurface),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value;
                    categoryController.text = value ?? '';
                  });
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return projectText('Project Category is required.');
                  }
                  return null;
                },
              );
            },
          ),
          if (snapshotHasNoCategoriesMessage())
            const SizedBox.shrink(),
        ],
      ),
    );
  }

  bool snapshotHasNoCategoriesMessage() {
    return false;
  }

  Widget _sectionTitle(String title, IconData icon) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, color: emerald, size: 21),
        const SizedBox(width: 9),
        Text(
          projectText(title),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? colors.onSurface
                : const Color(0xFF183D30),
          ),
        ),
      ],
    );
  }

  Widget _field(
      String label,
      TextEditingController controller,
      String hint,
      IconData icon, {
        int maxLines = 1,
        TextInputType keyboardType = TextInputType.text,
        bool isBudget = false,
      }) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            projectText(label),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: TextStyle(color: colors.onSurface),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                if (label == 'Project Name' ||
                    label == 'Project Location' ||
                    label == 'Project Description' ||
                    label == 'Estimated Budget (NPR)') {
                  return projectText('$label is required.');
                }

                return '${projectText('Please enter')} '
                    '${projectText(label).toLowerCase()}.';
              }

              if (isBudget) {
                final amount = double.tryParse(value.trim());

                if (amount == null || amount <= 0) {
                  return projectText(
                    'Enter a valid budget greater than zero.',
                  );
                }
              }

              return null;
            },
            decoration: InputDecoration(
              hintText: projectText(hint),
              hintStyle: TextStyle(color: colors.onSurfaceVariant),
              prefixIcon: Icon(icon, color: emerald, size: 21),
              filled: true,
              fillColor: colors.surfaceContainerHighest.withValues(
                alpha: 0.35,
              ),
              contentPadding: const EdgeInsets.all(16),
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
                  color: emerald,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateField(
      String label,
      DateTime? date,
      VoidCallback onTap,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          projectText(label),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 17,
                  color: emerald,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    dateText(date),
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurface,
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
}
