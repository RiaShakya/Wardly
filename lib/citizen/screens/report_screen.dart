
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import '../../shared/constants.dart';
import '../../shared/services/report_service.dart';
import '../../shared/services/cloudinary_service.dart';
import '../../shared/services/location_service.dart';

const Color reportFormGreen = Color(0xFF087F5B);
const Color reportFormDark = Color(0xFF064E3B);
const Color reportFormCream = Color(0xFFF7FAF8);
const Color reportFormMuted = Color(0xFF718078);
const Color reportFormBorder = Color(0xFFE5ECE8);

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  late final Stream<List<MunicipalityOption>> municipalitiesStream;

  List<MunicipalityOption> loadedMunicipalities = [];

  String? selectedCategory;
  String? selectedMunicipalityId;
  String? selectedMunicipality;
  String? selectedWard;

  File? selectedImage;
  bool submitting = false;

  @override
  void initState() {
    super.initState();
    municipalitiesStream = LocationService().getMunicipalities();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    super.dispose();
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final image = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to select image.'),
        ),
      );
    }
  }

  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Wrap(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: Text(
                  'Add a Photograph',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: reportFormDark,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: reportFormGreen,
                ),
                title: const Text('Choose from gallery'),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: reportFormGreen,
                ),
                title: const Text('Take a photo'),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> submitReport() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedMunicipalityId == null ||
        selectedMunicipality == null ||
        selectedWard == null) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in before submitting a report.'),
        ),
      );
      return;
    }

    setState(() => submitting = true);

    try {
      String? imageUrl;

      if (selectedImage != null) {
        imageUrl = await CloudinaryService().uploadImage(selectedImage!);
      }

      await ReportService().createReport(
        citizenId: user.uid,
        title: titleController.text.trim(),
        category: selectedCategory!,
        description: descriptionController.text.trim(),
        location: locationController.text.trim(),
        municipalityId: selectedMunicipalityId!,
        municipality: selectedMunicipality!,
        wardNumber: selectedWard!,
        imageUrl: imageUrl,
      );

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Report submitted successfully!'),
          backgroundColor: reportFormGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit report: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: reportFormCream,
      appBar: AppBar(
        backgroundColor: reportFormCream,
        foregroundColor: reportFormDark,
        elevation: 0,
        title: const Text(
          'New Report',
          style: TextStyle(
            color: reportFormDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(),

                  const SizedBox(height: 22),

                  _sectionHeading(
                    Icons.edit_note,
                    'Issue Information',
                    'Tell us about the problem you noticed.',
                  ),

                  const SizedBox(height: 15),

                  _fieldLabel('Problem Category'),

                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    isExpanded: true,
                    decoration: _inputDecoration(
                      'Select a category',
                      Icons.category_outlined,
                    ),
                    items: WardlyConstants.reportCategories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: submitting
                        ? null
                        : (value) {
                      setState(() {
                        selectedCategory = value;
                      });
                    },
                    validator: (value) {
                      return value == null
                          ? 'Please select a category'
                          : null;
                    },
                  ),

                  const SizedBox(height: 17),

                  _fieldLabel('Problem Title'),

                  TextFormField(
                    controller: titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _inputDecoration(
                      'e.g. Damaged road near the school',
                      Icons.title,
                    ),
                    validator: (value) {
                      return value == null || value.trim().isEmpty
                          ? 'Please enter a problem title'
                          : null;
                    },
                  ),

                  const SizedBox(height: 17),

                  _fieldLabel('Problem Description'),

                  TextFormField(
                    controller: descriptionController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 5,
                    decoration: _inputDecoration(
                      'Describe the issue in detail...',
                      Icons.description_outlined,
                    ).copyWith(
                      alignLabelWithHint: true,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(bottom: 80),
                        child: Icon(Icons.description_outlined),
                      ),
                    ),
                    validator: (value) {
                      return value == null || value.trim().length < 10
                          ? 'Please enter at least 10 characters'
                          : null;
                    },
                  ),

                  const SizedBox(height: 25),

                  _sectionHeading(
                    Icons.location_on_outlined,
                    'Incident Location',
                    'Select the municipality and ward where the problem actually happened.',
                  ),

                  const SizedBox(height: 15),

                  _fieldLabel('Municipality'),

                  _buildMunicipalityDropdown(),

                  const SizedBox(height: 17),

                  _fieldLabel('Ward Number'),

                  _buildWardDropdown(),

                  const SizedBox(height: 17),

                  _fieldLabel('Location / Landmark'),

                  TextFormField(
                    controller: locationController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _inputDecoration(
                      'Enter the issue location',
                      Icons.pin_drop_outlined,
                    ),
                    validator: (value) {
                      return value == null || value.trim().isEmpty
                          ? 'Please enter the problem location'
                          : null;
                    },
                  ),

                  const SizedBox(height: 25),

                  _sectionHeading(
                    Icons.photo_camera_outlined,
                    'Add Photograph',
                    'A photograph can help the ward office understand the issue.',
                  ),

                  const SizedBox(height: 14),

                  _imagePicker(),

                  const SizedBox(height: 25),

                  _submitButton(),

                  const SizedBox(height: 14),

                  const Center(
                    child: Text(
                      'Your report will be shared with the selected ward office.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: reportFormMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMunicipalityDropdown() {
    return StreamBuilder<List<MunicipalityOption>>(
      stream: municipalitiesStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text(
            'Unable to load municipalities. Please try again.',
            style: TextStyle(color: Colors.red),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LinearProgressIndicator(
            color: reportFormGreen,
          );
        }

        loadedMunicipalities = snapshot.data ?? [];

        if (loadedMunicipalities.isEmpty) {
          return const Text(
            'No municipalities are available.',
            style: TextStyle(color: Colors.red),
          );
        }

        final validSelectedId = loadedMunicipalities.any(
              (item) => item.id == selectedMunicipalityId,
        )
            ? selectedMunicipalityId
            : null;

        return DropdownButtonFormField<String>(
          initialValue: validSelectedId,
          isExpanded: true,
          decoration: _inputDecoration(
            'Select municipality',
            Icons.location_city_outlined,
          ),
          items: loadedMunicipalities.map((municipality) {
            return DropdownMenuItem<String>(
              value: municipality.id,
              child: Text(
                municipality.name,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: submitting
              ? null
              : (value) {
            final selected = loadedMunicipalities.firstWhere(
                  (item) => item.id == value,
            );

            setState(() {
              selectedMunicipalityId = value;
              selectedMunicipality = selected.name;
              selectedWard = null;
            });
          },
          validator: (value) {
            return value == null
                ? 'Please select a municipality'
                : null;
          },
        );
      },
    );
  }

  Widget _buildWardDropdown() {
    if (selectedMunicipalityId == null) {
      return DropdownButtonFormField<String>(
        initialValue: null,
        isExpanded: true,
        decoration: _inputDecoration(
          'Select municipality first',
          Icons.numbers,
        ),
        items: const [],
        onChanged: null,
        validator: (value) {
          return selectedWard == null
              ? 'Please select a ward'
              : null;
        },
      );
    }

    final matchingMunicipalities = loadedMunicipalities.where(
          (item) => item.id == selectedMunicipalityId,
    );

    if (matchingMunicipalities.isEmpty) {
      return const Text(
        'Municipality information is unavailable.',
        style: TextStyle(color: Colors.red),
      );
    }

    final municipality = matchingMunicipalities.first;
    final wards = municipality.wards;

    final validSelectedWard =
    wards.contains(selectedWard) ? selectedWard : null;

    return DropdownButtonFormField<String>(
      initialValue: validSelectedWard,
      isExpanded: true,
      decoration: _inputDecoration(
        'Select ward number',
        Icons.numbers,
      ),
      items: wards.map((ward) {
        return DropdownMenuItem<String>(
          value: ward,
          child: Text('Ward $ward'),
        );
      }).toList(),
      onChanged: submitting
          ? null
          : (value) {
        setState(() {
          selectedWard = value;
        });
      },
      validator: (value) {
        return value == null
            ? 'Please select a ward'
            : null;
      },
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            reportFormGreen,
            reportFormDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: reportFormGreen.withValues(alpha: 0.13),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              color: Colors.white,
              size: 27,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Report a Local Issue',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Help make your community better. '
                'Share the details of an issue and let your ward office know.',
            style: TextStyle(
              color: Colors.white,
              height: 1.5,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: reportFormGreen.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: reportFormGreen,
            size: 22,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: reportFormDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: reportFormMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: reportFormDark,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: reportFormMuted,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: reportFormGreen,
        size: 20,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: reportFormBorder,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: reportFormGreen,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
    );
  }

  Widget _imagePicker() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: reportFormBorder,
        ),
      ),
      child: Column(
        children: [
          if (selectedImage != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                selectedImage!,
                height: 190,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: reportFormGreen,
                  size: 18,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Photograph selected',
                    style: TextStyle(
                      color: reportFormGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: submitting ? null : showImageOptions,
                  child: const Text(
                    'Change',
                    style: TextStyle(color: reportFormGreen),
                  ),
                ),
                IconButton(
                  onPressed: submitting
                      ? null
                      : () {
                    setState(() {
                      selectedImage = null;
                    });
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),
          ] else
            InkWell(
              onTap: submitting ? null : showImageOptions,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 25),
                decoration: BoxDecoration(
                  color: reportFormGreen.withValues(alpha: 0.045),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: reportFormGreen.withValues(alpha: 0.25),
                  ),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 34,
                      color: reportFormGreen,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Tap to add a photograph',
                      style: TextStyle(
                        color: reportFormDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Choose from gallery or take a photo',
                      style: TextStyle(
                        color: reportFormMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _submitButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: submitting ? null : submitReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: reportFormGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
          reportFormGreen.withValues(alpha: 0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: submitting
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        )
            : const Icon(Icons.send_rounded),
        label: Text(
          submitting ? 'Submitting...' : 'Submit Report',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
