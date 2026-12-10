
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

  dynamic _readField(
      Map<String, dynamic> data,
      List<String> keys,
      ) {
    for (final key in keys) {
      for (final entry in data.entries) {
        if (entry.key.toLowerCase() == key.toLowerCase()) {
          return entry.value;
        }
      }
    }
    return null;
  }

  String getWorkerName(Map<String, dynamic> data) {
    return (_readField(data, ['fullName', 'name', 'workerName']) ??
        'Unnamed Worker')
        .toString();
  }

  String getWorkerId(Map<String, dynamic> data) {
    return (_readField(data, [
      'workerId',
      'id',
      'FirebaseUID',
    ]) ??
        '')
        .toString();
  }

  bool _isActive(Map<String, dynamic> data) {
    final value = _readField(data, [
      'approved',
      'isActive',
      'active',
    ]);

    if (value is bool) return value;
    if (value is num) return value == 1;

    if (value != null) {
      final text = value.toString().toLowerCase().trim();
      return text == 'true' || text == '1' || text == 'active';
    }

    return true;
  }

  String getWorkerStatus(Map<String, dynamic> data) {
    return _isActive(data) ? 'Active' : 'Inactive';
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

  // =====================================================
  // ADD WORKER
  // =====================================================

  Future<void> _showAddWorkerDialog() async {
    final messenger = ScaffoldMessenger.of(context);

    List<dynamic> municipalities;

    try {
      municipalities = await ApiService.getMunicipalities();
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text('Unable to load municipalities: $e'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!mounted) return;

    final options = municipalities
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    if (options.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('No municipalities are available.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddWorkerDialog(
        municipalities: options,
      ),
    );

    if (!mounted || result != true) return;

    await _refreshWorkers();

    if (!mounted) return;

    messenger.showSnackBar(
      const SnackBar(
        content: Text('Worker account created successfully.'),
        backgroundColor: emerald,
      ),
    );
  }

  // =====================================================
  // ACTIVATE / DEACTIVATE WORKER
  // =====================================================

  Future<void> toggleWorkerStatus(
      String id,
      String name,
      bool currentlyActive,
      ) async {
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            currentlyActive ? 'Deactivate Worker?' : 'Reactivate Worker?',
          ),
          content: Text(
            currentlyActive
                ? 'Are you sure you want to deactivate $name?'
                : 'Are you sure you want to reactivate $name?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: currentlyActive ? Colors.red : emerald,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(currentlyActive ? 'Deactivate' : 'Reactivate'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await ApiService.updateWorkerStatus(
        workerId: id,
        isActive: !currentlyActive,
      );

      if (!mounted) return;

      await _refreshWorkers();

      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            currentlyActive
                ? '$name has been deactivated.'
                : '$name has been reactivated.',
          ),
          backgroundColor: emerald,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text('Unable to update worker status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =====================================================
  // BUILD
  // =====================================================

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
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _refreshWorkers,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Try Again'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final allWorkers = (snapshot.data ?? [])
                      .whereType<Map>()
                      .map((item) => Map<String, dynamic>.from(item))
                      .toList();

                  final activeCount =
                      allWorkers.where(_isActive).length;
                  final inactiveCount =
                      allWorkers.length - activeCount;

                  final filteredWorkers = allWorkers.where((worker) {
                    final name = getWorkerName(worker).toLowerCase();
                    final email = (_readField(worker, ['email']) ?? '')
                        .toString()
                        .toLowerCase();
                    final query = searchQuery.toLowerCase();

                    final matchesSearch =
                        name.contains(query) || email.contains(query);

                    final matchesStatus = selectedStatus == 'All' ||
                        getWorkerStatus(worker) == selectedStatus;

                    return matchesSearch && matchesStatus;
                  }).toList();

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
                            color: darkGreen,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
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
                              allWorkers.length,
                              Icons.groups,
                            ),
                            _summaryCard(
                              'Active',
                              activeCount,
                              Icons.verified_user,
                            ),
                            _summaryCard(
                              'Inactive',
                              inactiveCount,
                              Icons.person_off,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        const Text(
                          'Manage Workers',
                          style: TextStyle(
                            color: darkGreen,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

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

                        Wrap(
                          spacing: 8,
                          children: statuses.map((status) {
                            return ChoiceChip(
                              label: Text(status),
                              selected: selectedStatus == status,
                              selectedColor: emerald,
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                color: selectedStatus == status
                                    ? Colors.white
                                    : darkGreen,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) {
                                setState(() {
                                  selectedStatus = status;
                                });
                              },
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 16),

                        if (filteredWorkers.isEmpty)
                          _emptyState()
                        else
                          ...filteredWorkers.map(
                                (worker) => _workerCard(worker),
                          ),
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

  // =====================================================
  // HEADER
  // =====================================================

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

  // =====================================================
  // SUMMARY CARD
  // =====================================================

  Widget _summaryCard(String title, int count, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE4ECE7)),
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

  // =====================================================
  // WORKER CARD
  // =====================================================

  Widget _workerCard(Map<String, dynamic> data) {
    final id = getWorkerId(data);
    final name = getWorkerName(data);
    final active = _isActive(data);

    final email =
    (_readField(data, ['email']) ?? 'Not provided').toString();
    final phone =
    (_readField(data, ['phone']) ?? 'Not provided').toString();
    final municipality =
    (_readField(data, ['municipality']) ?? 'Not assigned').toString();
    final ward =
    (_readField(data, ['wardNumber']) ?? 'Not assigned').toString();

    final statusColor = active ? emerald : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE4ECE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE2F1E9),
                child: Icon(Icons.person, color: emerald),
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
                  active ? 'Active' : 'Inactive',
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
                  : () => toggleWorkerStatus(id, name, active),
              icon: Icon(
                active
                    ? Icons.person_off_outlined
                    : Icons.person_add_alt_1,
                size: 18,
              ),
              label: Text(
                active ? 'Deactivate Worker' : 'Reactivate Worker',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: active ? Colors.red : emerald,
                side: BorderSide(
                  color: active ? Colors.red : emerald,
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

// =======================================================
// SEPARATE ADD WORKER DIALOG
// =======================================================

class AddWorkerDialog extends StatefulWidget {
  final List<Map<String, dynamic>> municipalities;

  const AddWorkerDialog({
    super.key,
    required this.municipalities,
  });

  @override
  State<AddWorkerDialog> createState() => _AddWorkerDialogState();
}

class _AddWorkerDialogState extends State<AddWorkerDialog> {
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

  List<dynamic> get selectedWards {
    final municipality = widget.municipalities.firstWhere(
          (item) => item['id'].toString() == selectedMunicipalityId,
      orElse: () => <String, dynamic>{},
    );

    final wards = municipality['wards'];

    if (wards is List) return wards;

    return [];
  }

  Map<String, dynamic>? get selectedMunicipality {
    for (final municipality in widget.municipalities) {
      if (municipality['id'].toString() == selectedMunicipalityId) {
        return municipality;
      }
    }
    return null;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> _createWorker() async {
    if (submitting) return;

    if (!formKey.currentState!.validate()) return;

    final municipality = selectedMunicipality;

    if (municipality == null || selectedWard == null) return;

    setState(() {
      submitting = true;
      errorMessage = null;
    });

    try {
      await ApiService.createWorker(
        fullName: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        phone: phoneController.text.trim(),
        municipality: municipality['name'].toString(),
        wardNumber: selectedWard!,
      );

      if (!mounted) return;

      // Return success to the parent screen.
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        submitting = false;
        errorMessage = e
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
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
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Row(
        children: [
          Icon(Icons.person_add_alt_1, color: emerald),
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
                _textField(
                  controller: nameController,
                  label: 'Full Name',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 13),

                _textField(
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

                _textField(
                  controller: passwordController,
                  label: 'Initial Password',
                  icon: Icons.lock_outline,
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
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                const SizedBox(height: 13),

                _textField(
                  controller: phoneController,
                  label: 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 13),

                DropdownButtonFormField<String>(
                  key: ValueKey(
                    'municipality-$selectedMunicipalityId',
                  ),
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
                  items: widget.municipalities.map((item) {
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
                    setState(() {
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

                DropdownButtonFormField<String>(
                  key: ValueKey(
                    'ward-$selectedMunicipalityId-$selectedWard',
                  ),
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
                  items: selectedWards.map((ward) {
                    return DropdownMenuItem<String>(
                      value: ward.toString(),
                      child: Text('Ward ${ward.toString()}'),
                    );
                  }).toList(),
                  onChanged: submitting || selectedWards.isEmpty
                      ? null
                      : (value) {
                    setState(() {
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

                if (selectedMunicipalityId != null &&
                    selectedWards.isEmpty)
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
              : () => Navigator.of(context).pop(false),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        ElevatedButton.icon(
          onPressed: submitting ? null : _createWorker,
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
  }
}
