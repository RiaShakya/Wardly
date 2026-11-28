
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import '../../shared/constants.dart';
import '../../shared/services/report_service.dart';
import '../../shared/services/cloudinary_service.dart';
import '../../shared/theme.dart';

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

  String? selectedCategory;
  File? selectedImage;
  bool submitting = false;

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

      if (image != null) {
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
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> submitReport() async {
    if (!formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => submitting = true);

    try {
      String? imageUrl;

      if (selectedImage != null) {
        imageUrl = await CloudinaryService()
            .uploadImage(selectedImage!);
      }

      await ReportService().createReport(
        citizenId: user.uid,
        title: titleController.text.trim(),
        category: selectedCategory!,
        description: descriptionController.text.trim(),
        location: locationController.text.trim(),
        imageUrl: imageUrl,
      );

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Report submitted successfully!'),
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
      appBar: AppBar(
        title: const Text('Report & Resolve'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Report a Local Issue',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Provide the details of the problem so your ward office can take action.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 22),

                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Problem Category',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: WardlyConstants.reportCategories
                        .map(
                          (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value;
                      });
                    },
                    validator: (value) =>
                    value == null ? 'Select a category' : null,
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Problem Title',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter a problem title'
                        : null,
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Problem Description',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) =>
                    value == null || value.trim().length < 10
                        ? 'Enter at least 10 characters'
                        : null,
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: locationController,
                    decoration: const InputDecoration(
                      labelText: 'Location / Landmark',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter the problem location'
                        : null,
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Upload Photograph (Optional)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (selectedImage != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        selectedImage!,
                        height: 190,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    InkWell(
                      onTap: showImageOptions,
                      child: Container(
                        height: 130,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: kPrimary.withOpacity(0.4),
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              size: 35,
                              color: kPrimary,
                            ),
                            SizedBox(height: 8),
                            Text('Tap to add a photograph'),
                          ],
                        ),
                      ),
                    ),

                  if (selectedImage != null)
                    TextButton(
                      onPressed: showImageOptions,
                      child: const Text('Change photograph'),
                    ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                      submitting ? null : submitReport,
                      child: submitting
                          ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                          : const Text('Submit Report'),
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
}
