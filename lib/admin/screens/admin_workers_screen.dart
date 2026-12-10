
import 'package:flutter/material.dart';
import 'package:wardly_app/shared/services/api_service.dart';

const Color emerald = Color(0xFF087F5B);
const Color darkGreen = Color(0xFF102E25);
const Color pageColor = Color(0xFFF3F7F5);

class AdminWorkersScreen extends StatefulWidget {
  const AdminWorkersScreen({super.key});

  @override
  State<AdminWorkersScreen> createState() => _AdminWorkersScreenState();
}

class _AdminWorkersScreenState extends State<AdminWorkersScreen> {
  String selectedStatus = 'All';
  String searchQuery = '';

  late Future<List<dynamic>> workersFuture;

  final List<String> statuses = ['All', 'Active', 'Inactive'];

  @override
  void initState() {
    super.initState();
    workersFuture = ApiService.getAdminWorkers();
  }

  // Read SQL/API fields without depending on capitalization.
  dynamic _readField(
      Map<String, dynamic> data,
      List<String> possibleKeys,
      ) {
    for (final key in possibleKeys) {
      if (data.containsKey(key)) return data[key];

      final matchingKey = data.keys.cast<String?>().firstWhere(
            (existingKey) =>
        existingKey != null &&
            existingKey.toLowerCase() == key.toLowerCase(),
        orElse: () => null,
      );

      if (matchingKey != null) return data[matchingKey];
    }

    return null;
  }

  Future<void> _refreshWorkers() async {
    final future = ApiService.getAdminWorkers();

    setState(() {
      workersFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the error.
    }
  }

  String getWorkerName(Map<String, dynamic> data) {
    return (_readField(data, [
      'name',
      'fullName',
      'workerName',
    ]) ??
        'Unnamed Worker')
        .toString();
  }

  String getWorkerId(Map<String, dynamic> data) {
    return (_readField(data, [
      'id',
      'workerId',
      'FirebaseUID',
    ]) ??
        '')
        .toString();
  }

  bool _isActive(Map<String, dynamic> data) {
    final value = _readField(data, [
      'isActive',
      'active',
      'approved',
    ]);

    if (value is bool) return value;
    if (value is num) return value == 1;

    if (value != null) {
      final normalized = value.toString().toLowerCase().trim();

      return normalized == 'true' ||
          normalized == '1' ||
          normalized == 'active';
    }

    final status =
    (_readField(data, ['status']) ?? '').toString().toLowerCase();

    return status != 'inactive';
  }

  String getWorkerStatus(Map<String, dynamic> data) {
    return _isActive(data) ? 'Active' : 'Inactive';
  }

  // ==================================================
  // ADD WORKER
  // ==================================================

  Future<void> _showAddWorkerDialog() async {
    List<dynamic> municipalities = [];

    // Load municipalities before opening the dialog.
    try {
      municipalities = await ApiService.getMunicipalities();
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

    final municipalityOptions = municipalities
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    if (municipalityOptions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No municipalities are available.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final phoneController = TextEditingController();

    String? selectedMunicipalityId;
    String? selectedWard;

    bool obscurePassword = true;
    bool submitting = false;
    String? errorMessage;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              final selectedMunicipality = municipalityOptions.where((item) {
                return item['id'].toString() == selectedMunicipalityId;
              }).toList();

              final List<dynamic> wards =
              selectedMunicipality.isNotEmpty &&
                  selectedMunicipality.first['wards'] is List
                  ? selectedMunicipality.first['wards'] as List<dynamic>
                  : [];

              return AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: const Row(
                  children: [
                    Icon(
                      Icons.person_add_alt_1,
                      color: emerald,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Add New Worker',
                        style: TextStyle(
                          color: darkGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                      ),
                    ),
                  ],
                ),
                content: SizedBox(
                  width: 430,
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _formField(
                            controller: nameController,
                            label: 'Full Name',
                            icon: Icons.person_outline,
                          ),
                          const SizedBox(height: 13),

                          _formField(
                            controller: emailController,
                            label: 'Email Address',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Email is required.';
                              }

                              if (!RegExp(
                                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                              ).hasMatch(value.trim())) {
                                return 'Enter a valid email address.';
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 13),

                          TextFormField(
                            controller: passwordController,
                            obscureText: obscurePassword,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Password is required.';
                              }

                              if (value.length < 6) {
                                return 'Minimum 6 characters required.';
                              }

                              return null;
                            },
                            decoration: InputDecoration(
                              labelText: 'Initial Password',
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                color: emerald,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setDialogState(() {
                                    obscurePassword = !obscurePassword;
                                  });
                                },
                                icon: Icon(
                                  obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 13),

                          _formField(
                            controller: phoneController,
                            label: 'Phone Number',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 13),

                          // MUNICIPALITY DROPDOWN
                          DropdownButtonFormField<String>(
                            key: ValueKey('municipality-$selectedMunicipalityId'),
                            initialValue: selectedMunicipalityId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Municipality',
                              prefixIcon: const Icon(
                                Icons.location_city,
                                color: emerald,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: municipalityOptions.map((item) {
                              return DropdownMenuItem<String>(
                                value: item['id'].toString(),
                                child: Text(
                                  item['name'].toString(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: submitting
                                ? null
                                : (value) {
                              setDialogState(() {
                                selectedMunicipalityId = value;
                                selectedWard = null;
                                errorMessage = null;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Select a municipality.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 13),

                          // WARD DROPDOWN
                          DropdownButtonFormField<String>(
                            key: ValueKey('ward-$selectedMunicipalityId-$selectedWard'),
                            initialValue: selectedWard,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Ward Number',
                              prefixIcon: const Icon(
                                Icons.location_on_outlined,
                                color: emerald,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: wards.map((ward) {
                              return DropdownMenuItem<String>(
                                value: ward.toString(),
                                child: Text('Ward ${ward.toString()}'),
                              );
                            }).toList(),
                            onChanged: submitting || wards.isEmpty
                                ? null
                                : (value) {
                              setDialogState(() {
                                selectedWard = value;
                                errorMessage = null;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Select a ward.';
                              }
                              return null;
                            },
                          ),

                          if (wards.isEmpty &&
                              selectedMunicipalityId != null)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'No wards available for this municipality.',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ),

                          if (errorMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                errorMessage!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: submitting
                        ? null
                        : () {
                      Navigator.of(dialogContext).pop();
                    },
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: submitting
                        ? null
                        : () async {
                      if (!formKey.currentState!.validate()) {
                        return;
                      }

                      if (selectedMunicipality.isEmpty ||
                          selectedWard == null) {
                        return;
                      }

                      setDialogState(() {
                        submitting = true;
                        errorMessage = null;
                      });

                      try {
                        await ApiService.createWorker(
                          fullName: nameController.text.trim(),
                          email: emailController.text.trim(),
                          password: passwordController.text,
                          phone: phoneController.text.trim(),
                          municipality: selectedMunicipality.first[
                          'name']
                              .toString(),
                          wardNumber: selectedWard!,
                        );

                        if (!dialogContext.mounted) return;

                        Navigator.of(dialogContext).pop();

                        if (!mounted) return;

                        await _refreshWorkers();

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Worker account created successfully.',
                            ),
                            backgroundColor: emerald,
                          ),
                        );
                      } catch (e) {
                        if (!dialogContext.mounted) return;

                        setDialogState(() {
                          submitting = false;
                          errorMessage = e
                              .toString()
                              .replaceFirst('Exception: ', '');
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: emerald,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    icon: submitting
                        ? const SizedBox(
                      height: 17,
                      width: 17,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(Icons.person_add_alt_1),
                    label: Text(
                      submitting ? 'Creating...' : 'Create Worker',
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      emailController.dispose();
      passwordController.dispose();
      phoneController.dispose();
    }
  }

  // ==================================================
  // FORM FIELD
  // ==================================================

  Widget _formField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator ??
              (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label is required.';
            }
            return null;
          },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: emerald),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ==================================================
  // ACTIVATE / DEACTIVATE WORKER
  // ==================================================

  Future<void> toggleWorkerStatus(
      String id,
      String name,
      bool currentlyActive,
      ) async {
    final newStatus = !currentlyActive;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            newStatus ? 'Reactivate Worker?' : 'Deactivate Worker?',
            style: const TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            newStatus
                ? 'Are you sure you want to reactivate $name?'
                : 'Are you sure you want to deactivate $name?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: newStatus ? emerald : Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(
                newStatus ? 'Reactivate' : 'Deactivate',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await ApiService.updateWorkerStatus(
        workerId: id,
        isActive: newStatus,
      );

      if (!mounted) return;

      await _refreshWorkers();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? '$name has been reactivated.'
                : '$name has been deactivated.',
          ),
          backgroundColor: newStatus ? emerald : Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update worker status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==================================================
  // MAIN SCREEN
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: workersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: emerald,
                      ),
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
                              color: Colors.red,
                              size: 45,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Unable to load workers',
                              style: TextStyle(
                                color: darkGreen,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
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
                            ElevatedButton.icon(
                              onPressed: _refreshWorkers,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Try Again'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: emerald,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final documents = snapshot.data ?? [];

                  final allWorkers = documents
                      .whereType<Map>()
                      .map(
                        (worker) => Map<String, dynamic>.from(worker),
                  )
                      .toList();

                  final workers = allWorkers.where((data) {
                    final name = getWorkerName(data).toLowerCase();

                    final email = (_readField(data, ['email']) ?? '')
                        .toString()
                        .toLowerCase();

                    final id = getWorkerId(data).toLowerCase();

                    final query = searchQuery.toLowerCase();
                    final status = getWorkerStatus(data);

                    final matchesSearch = name.contains(query) ||
                        email.contains(query) ||
                        id.contains(query);

                    final matchesStatus = selectedStatus == 'All' ||
                        selectedStatus == status;

                    return matchesSearch && matchesStatus;
                  }).toList();

                  final total = allWorkers.length;

                  final active = allWorkers
                      .where((data) => _isActive(data))
                      .length;

                  final inactive = total - active;

                  return RefreshIndicator(
                    color: emerald,
                    onRefresh: _refreshWorkers,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(18),
                      children: [
                        const Text(
                          'Worker Overview',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),
                        const SizedBox(height: 13),

                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.65,
                          children: [
                            _summaryCard(
                              'Total Workers',
                              total,
                              Icons.groups,
                            ),
                            _summaryCard(
                              'Active',
                              active,
                              Icons.verified_user,
                            ),
                            _summaryCard(
                              'Inactive',
                              inactive,
                              Icons.person_off,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        const Text(
                          'Manage Workers',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // ADD WORKER BUTTON
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _showAddWorkerDialog,
                            icon: const Icon(Icons.person_add_alt_1),
                            label: const Text('Add New Worker'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: emerald,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        TextField(
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value.trim();
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Search workers...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: emerald,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFFE4ECE7),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: statuses.map((status) {
                              final selected = selectedStatus == status;

                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(status),
                                  selected: selected,
                                  selectedColor: emerald,
                                  backgroundColor: Colors.white,
                                  labelStyle: TextStyle(
                                    color: selected ? Colors.white : darkGreen,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected: (_) {
                                    setState(() {
                                      selectedStatus = status;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 16),

                        if (workers.isEmpty)
                          _emptyState()
                        else
                          ...workers.map((data) {
                            final id = getWorkerId(data);
                            return _workerCard(id, data);
                          }),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================================================
  // HEADER
  // ==================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 14, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [darkGreen, Color(0xFF176B45)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 5),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WARDLY  /  ADMINISTRATION',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Worker Management',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'View and manage field workers',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.badge_outlined,
            color: Colors.white,
            size: 34,
          ),
        ],
      ),
    );
  }

  // ==================================================
  // SUMMARY CARD
  // ==================================================

  Widget _summaryCard(
      String title,
      int count,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE4ECE7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: emerald, size: 22),
              Text(
                count.toString(),
                style: const TextStyle(
                  color: darkGreen,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF52645B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // WORKER CARD
  // ==================================================

  Widget _workerCard(
      String id,
      Map<String, dynamic> data,
      ) {
    final name = getWorkerName(data);
    final status = getWorkerStatus(data);

    final email =
    (_readField(data, ['email']) ?? 'Not provided').toString();

    final phone =
    (_readField(data, ['phone']) ?? 'Not provided').toString();

    final municipality =
    (_readField(data, ['municipality']) ?? 'Not assigned').toString();

    final ward =
    (_readField(data, ['wardNumber']) ?? 'Not assigned').toString();

    final isActive = status == 'Active';
    final statusColor = isActive ? emerald : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE4ECE7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE2F1E9),
                child: Icon(
                  Icons.person,
                  color: emerald,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: darkGreen,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          _workerInfo(Icons.email_outlined, email),
          const SizedBox(height: 7),
          _workerInfo(Icons.phone_outlined, phone),
          const SizedBox(height: 7),
          _workerInfo(Icons.location_city, municipality),
          const SizedBox(height: 7),
          _workerInfo(Icons.location_on_outlined, 'Ward $ward'),
          const SizedBox(height: 7),
          _workerInfo(Icons.fingerprint, 'ID: $id'),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: id.isEmpty
                  ? null
                  : () {
                toggleWorkerStatus(
                  id,
                  name,
                  isActive,
                );
              },
              icon: Icon(
                isActive
                    ? Icons.person_off_outlined
                    : Icons.person_add_alt_1,
                size: 18,
              ),
              label: Text(
                isActive ? 'Deactivate Worker' : 'Reactivate Worker',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: isActive ? Colors.red : emerald,
                side: BorderSide(
                  color: isActive ? Colors.red : emerald,
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _workerInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: emerald),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF66766D),
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  // ==================================================
  // EMPTY STATE
  // ==================================================

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 48,
            color: Color(0xFF9AAFA3),
          ),
          SizedBox(height: 12),
          Text(
            'No workers found',
            style: TextStyle(
              color: darkGreen,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Worker records will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF7B8B82),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
