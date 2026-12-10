
import 'package:flutter/material.dart';

import '../services/app_settings.dart';
import 'package:wardly_app/shared/models/report_model.dart';
import 'package:wardly_app/shared/services/report_service.dart';
import 'package:wardly_app/shared/services/api_service.dart';

const Color detailGreen = Color(0xFF07845B);
const Color detailInk = Color(0xFF19352A);
const Color detailCream = Color(0xFFF7F8F3);
const Color detailMuted = Color(0xFF89968E);

String detailText(String english) {
  if (AppSettings.instance.selectedLanguage != 'Nepali') {
    return english;
  }

  const translations = {
    'Report Details': 'रिपोर्टको विवरण',
    'REPORT INFORMATION': 'रिपोर्टको जानकारी',
    'Report Description': 'रिपोर्टको विवरण',
    'Attached Photo': 'संलग्न फोटो',
    'No report photo attached': 'कुनै रिपोर्टको फोटो संलग्न छैन',
    'Report Location': 'रिपोर्टको स्थान',
    'Update Report Status': 'रिपोर्टको स्थिति अपडेट गर्नुहोस्',
    'Current status': 'हालको स्थिति',
    'Officer Remarks': 'अधिकारीको टिप्पणी',
    'Write your inspection notes or remarks...':
    'आफ्नो निरीक्षण नोट वा टिप्पणी लेख्नुहोस्...',
    'Save Changes': 'परिवर्तनहरू सुरक्षित गर्नुहोस्',
    'Reset Status': 'स्थिति रिसेट गर्नुहोस्',
    'Clear Remarks': 'टिप्पणी हटाउनुहोस्',
    'Remarks cleared': 'टिप्पणी हटाइयो',
    'Pending': 'बाँकी',
    'In Progress': 'प्रगतिमा',
    'Resolved': 'समाधान भएको',
    'Damaged Road': 'क्षतिग्रस्त सडक',
    'Roads & Infrastructure': 'सडक तथा पूर्वाधार',
    'Water Supply Problem': 'खानेपानी समस्या',
    'Water Supply': 'खानेपानी',
    'Garbage Collection Issue': 'फोहोर संकलन समस्या',
    'Waste Management': 'फोहोर व्यवस्थापन',
    'Streetlight Not Working': 'सडक बत्तीले काम नगरेको',
    'Electricity': 'विद्युत्',
    'Ward area': 'वडा क्षेत्र',
    'Loading report details...': 'रिपोर्टको विवरण लोड हुँदैछ...',
    'Unable to load report': 'रिपोर्ट लोड गर्न सकिएन',
    'Try Again': 'फेरि प्रयास गर्नुहोस्',
    'Report updated successfully': 'रिपोर्ट सफलतापूर्वक अपडेट भयो',
    'Assign Worker': 'कामदार नियुक्त गर्नुहोस्',
    'Select a worker': 'कामदार छान्नुहोस्',
    'No workers available in your ward':
    'तपाईंको वडामा कुनै कामदार उपलब्ध छैन',
    'Unable to load workers': 'कामदारहरू लोड गर्न सकिएन',
    'Reload Workers': 'कामदारहरू पुनः लोड गर्नुहोस्',
    'Please select a worker': 'कृपया कामदार छान्नुहोस्',
    'Report and worker updated successfully':
    'रिपोर्ट र कामदार सफलतापूर्वक अपडेट भए',
    'Report is already closed': 'रिपोर्ट पहिले नै बन्द गरिएको छ',
    'Currently Assigned Worker': 'हाल नियुक्त गरिएको कामदार',
    'Worker Completion Review': 'कामदारको कार्य समीक्षा',
    'Completion Notes': 'काम सम्पन्न विवरण',
    'Completion Photo': 'काम सम्पन्न फोटो',
    'Completed On': 'सम्पन्न मिति',
    'No completion notes provided': 'काम सम्पन्न विवरण उपलब्ध छैन',
    'Verify Work': 'काम प्रमाणित गर्नुहोस्',
    'Do Again': 'पुनः काम गर्नुहोस्',
    'Enter reason for rework': 'पुनः काम गर्नुपर्ने कारण लेख्नुहोस्',
    'Submit Rework Request': 'पुनः कामको अनुरोध पठाउनुहोस्',
    'Work verified successfully': 'काम सफलतापूर्वक प्रमाणित भयो',
    'Rework request sent successfully': 'पुनः कामको अनुरोध पठाइयो',
    'Cancel': 'रद्द गर्नुहोस्',
    'Please enter a reason': 'कृपया कारण लेख्नुहोस्',
    'Awaiting Officer Verification': 'अधिकारीको प्रमाणीकरण पर्खँदै',
  };

  return translations[english] ?? english;
}

class ReportDetailsScreen extends StatefulWidget {
  final String reportId;

  const ReportDetailsScreen({
    super.key,
    required this.reportId,
  });

  @override
  State<ReportDetailsScreen> createState() =>
      _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  final ReportService reportService = ReportService();

  final TextEditingController remarksController =
  TextEditingController();

  late Future<ReportModel> reportFuture;

  String currentStatus = 'Pending';
  String originalStatus = 'Pending';
  String originalRemarks = '';

  bool isSaving = false;
  bool remarksLoaded = false;

  List<dynamic> availableWorkers = [];

  String? selectedWorkerId;
  String? originalWorkerId;

  bool isLoadingWorkers = false;
  String? workerLoadError;

  final List<String> statusOptions = [
    'Pending',
    'In Progress',
  ];

  @override
  void initState() {
    super.initState();

    reportFuture = loadReport();
    loadAvailableWorkers();
  }

  Future<ReportModel> loadReport() async {
    final report =
    await reportService.getReportDetails(widget.reportId);

    if (!remarksLoaded) {
      currentStatus = report.status;

      originalStatus = currentStatus;
      originalRemarks = report.officerRemarks;

      originalWorkerId = report.assignedWorkerId;
      selectedWorkerId = report.assignedWorkerId;

      remarksController.text = originalRemarks;

      remarksLoaded = true;
    }

    return report;
  }

  void refreshReport() {
    setState(() {
      remarksLoaded = false;
      reportFuture = loadReport();
    });
  }

  String _workerValue(
      Map<String, dynamic> worker,
      List<String> possibleKeys,
      ) {
    for (final possibleKey in possibleKeys) {
      for (final entry in worker.entries) {
        if (entry.key.toLowerCase() ==
            possibleKey.toLowerCase()) {
          final value = entry.value?.toString().trim() ?? '';

          if (value.isNotEmpty && value != 'null') {
            return value;
          }
        }
      }
    }

    return '';
  }

  String _workerId(Map<String, dynamic> worker) {
    return _workerValue(worker, [
      'WorkerID',
      'workerId',
      'worker_id',
      'FirebaseUID',
      'firebaseUID',
      'uid',
      'id',
    ]);
  }

  String _workerName(Map<String, dynamic> worker) {
    return _workerValue(worker, [
      'FullName',
      'fullName',
      'name',
      'WorkerName',
    ]);
  }

  String _workerEmail(Map<String, dynamic> worker) {
    return _workerValue(worker, [
      'Email',
      'email',
    ]);
  }

  Future<void> loadAvailableWorkers() async {
    if (isLoadingWorkers) return;

    setState(() {
      isLoadingWorkers = true;
      workerLoadError = null;
    });

    try {
      final workers = await ApiService.getAvailableWorkers();

      if (!mounted) return;

      setState(() {
        availableWorkers = workers;
        isLoadingWorkers = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        workerLoadError =
            error.toString().replaceFirst('Exception: ', '');
        isLoadingWorkers = false;
      });
    }
  }

  Future<void> saveChanges() async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    try {
      await reportService.updateReportStatus(
        widget.reportId,
        currentStatus,
        officerRemarks: remarksController.text.trim(),
        workerId: selectedWorkerId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            detailText(
              selectedWorkerId != null
                  ? 'Report and worker updated successfully'
                  : 'Report updated successfully',
            ),
          ),
          backgroundColor: detailGreen,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Future<void> verifyWorkerTask() async {
    if (isSaving) return;

    setState(() => isSaving = true);

    try {
      await ApiService.verifyWorkerTask(
        reportId: int.parse(widget.reportId),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(detailText('Work verified successfully')),
          backgroundColor: detailGreen,
        ),
      );

      refreshReport();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget buildWorkerCompletionReview({
    required ReportModel report,
    required Color cardColor,
    required Color textColor,
    required Color mutedColor,
    required Color borderColor,
    required bool isDark,
  }) {
    final notes = report.completionNotes?.trim() ?? '';
    final imageUrl = report.completionImageUrl?.trim() ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.fact_check_outlined,
                color: detailGreen,
                size: 21,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  detailText('Worker Completion Review'),
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF2DE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.pending_actions,
                  color: Color(0xFFD18A24),
                  size: 17,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    detailText('Awaiting Officer Verification'),
                    style: const TextStyle(
                      color: Color(0xFFD18A24),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Text(
            detailText('Completion Notes'),
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            notes.isNotEmpty
                ? notes
                : detailText('No completion notes provided'),
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
              height: 1.6,
            ),
          ),

          if (report.completedAt != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: detailGreen,
                ),
                const SizedBox(width: 8),
                Text(
                  '${detailText('Completed On')}: '
                      '${formatDate(report.completedAt)}',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],

          if (imageUrl.isNotEmpty) ...[
            const SizedBox(height: 18),

            Text(
              detailText('Completion Photo'),
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 10),

            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                imageUrl,
                width: double.infinity,
                height: 210,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const SizedBox(
                    height: 210,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: detailGreen,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 150,
                    color: isDark
                        ? Colors.black12
                        : const Color(0xFFE9EFEA),
                    child: const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 40,
                        color: detailMuted,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : verifyWorkerTask,
              icon: const Icon(Icons.verified_outlined),
              label: Text(detailText('Verify Work')),
              style: ElevatedButton.styleFrom(
                backgroundColor: detailGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: isSaving ? null : requestWorkerRework,
              icon: const Icon(Icons.replay_rounded),
              label: Text(detailText('Do Again')),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                side: BorderSide(color: Colors.red.shade300),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),

          if (isSaving) ...[
            const SizedBox(height: 12),
            const Center(
              child: CircularProgressIndicator(
                color: detailGreen,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> requestWorkerRework() async {
    final reasonController = TextEditingController();

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(detailText('Do Again')),
          content: TextField(
            controller: reasonController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: detailText('Enter reason for rework'),
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(detailText('Cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: detailGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final value = reasonController.text.trim();

                if (value.isEmpty) return;

                Navigator.pop(dialogContext, value);
              },
              child: Text(detailText('Submit Rework Request')),
            ),
          ],
        );
      },
    );

    reasonController.dispose();

    if (reason == null || reason.trim().isEmpty) return;
    if (!mounted || isSaving) return;

    setState(() => isSaving = true);

    try {
      await ApiService.requestWorkerRework(
        reportId: int.parse(widget.reportId),
        reason: reason.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            detailText('Rework request sent successfully'),
          ),
          backgroundColor: detailGreen,
        ),
      );

      remarksController.text = reason.trim();
      refreshReport();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  void resetChanges() {
    setState(() {
      currentStatus = originalStatus;
      remarksController.text = originalRemarks;
      selectedWorkerId = originalWorkerId;
    });
  }

  @override
  void dispose() {
    remarksController.dispose();
    super.dispose();
  }

  Color get statusColor {
    switch (currentStatus) {
      case 'Resolved':
        return detailGreen;
      case 'In Progress':
        return const Color(0xFF477FC0);
      default:
        return const Color(0xFFD18A24);
    }
  }

  Color get statusLight {
    switch (currentStatus) {
      case 'Resolved':
        return const Color(0xFFE2F3E9);
      case 'In Progress':
        return const Color(0xFFEAF2FC);
      default:
        return const Color(0xFFFFF2DE);
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Widget buildPhoto(
      ReportModel report,
      Color mutedColor,
      Color borderColor,
      bool isDark,
      ColorScheme colors,
      ) {
    final imageUrl = report.imageUrl;

    return Container(
      width: double.infinity,
      height: 190,
      decoration: BoxDecoration(
        color: isDark
            ? colors.surfaceContainerHighest
            : const Color(0xFFE9EFEA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null && imageUrl.trim().isNotEmpty
          ? Image.network(
        imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return const Center(
            child: CircularProgressIndicator(
              color: detailGreen,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return buildPhotoPlaceholder(mutedColor);
        },
      )
          : buildPhotoPlaceholder(mutedColor),
    );
  }

  Widget buildPhotoPlaceholder(Color mutedColor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.image_outlined,
          color: detailGreen,
          size: 43,
        ),
        const SizedBox(height: 10),
        Text(
          detailText('No report photo attached'),
          style: TextStyle(
            color: mutedColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget buildWorkerAssignmentSection({
    required Color cardColor,
    required Color textColor,
    required Color mutedColor,
    required Color borderColor,
    required bool isDark,
    required bool reportClosed,
    required String? assignedWorkerName,
    required String? assignedWorkerEmail,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          title: 'Assign Worker',
          icon: Icons.engineering_outlined,
          textColor: textColor,
        ),

        const SizedBox(height: 12),

        if (assignedWorkerName != null &&
            assignedWorkerName.trim().isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? detailGreen.withValues(alpha: 0.12)
                  : const Color(0xFFE2F3E9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Currently Assigned Worker',
                  style: TextStyle(
                    color: detailGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  assignedWorkerName,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (assignedWorkerEmail != null &&
                    assignedWorkerEmail.trim().isNotEmpty)
                  Text(
                    assignedWorkerEmail,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: reportClosed
              ? Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                color: detailMuted,
                size: 19,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  detailText('Report is already closed'),
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          )
              : isLoadingWorkers
              ? const Center(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(
                color: detailGreen,
              ),
            ),
          )
              : workerLoadError != null
              ? Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                detailText('Unable to load workers'),
                style: TextStyle(
                  color: textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                workerLoadError!,
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 11,
                ),
              ),
              TextButton.icon(
                onPressed: loadAvailableWorkers,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(
                  detailText('Reload Workers'),
                ),
              ),
            ],
          )
              : availableWorkers.isEmpty
              ? Row(
            children: [
              const Icon(
                Icons.people_outline_rounded,
                color: detailMuted,
                size: 21,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  detailText(
                    'No workers available in your ward',
                  ),
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          )
              : Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                detailText('Select a worker'),
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 11),
              DropdownButtonFormField<String>(
                value: availableWorkers.any((worker) {
                  final map =
                  Map<String, dynamic>.from(worker);

                  return _workerId(map) ==
                      selectedWorkerId;
                })
                    ? selectedWorkerId
                    : null,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withValues(
                    alpha: 0.04,
                  )
                      : const Color(0xFFF6F8F6),
                  contentPadding:
                  const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(13),
                    borderSide: BorderSide(
                      color: borderColor,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(13),
                    borderSide: BorderSide(
                      color: borderColor,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(13),
                    borderSide: const BorderSide(
                      color: detailGreen,
                      width: 1.5,
                    ),
                  ),
                ),
                hint: Text(
                  detailText('Select a worker'),
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                  ),
                ),
                items: availableWorkers.map((worker) {
                  final map =
                  Map<String, dynamic>.from(worker);
                  final id = _workerId(map);
                  final name = _workerName(map);

                  return DropdownMenuItem<String>(
                    value: id,
                    enabled: id.isNotEmpty,
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 15,
                          backgroundColor:
                          Color(0xFFE2F3E9),
                          child: Icon(
                            Icons.person_outline_rounded,
                            color: detailGreen,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            name.isEmpty
                                ? 'Worker'
                                : name,
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 12,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: isSaving
                    ? null
                    : (value) {
                  setState(() {
                    selectedWorkerId = value;
                  });
                },
              ),
            ],
          ),
        ),
      ],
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

        final cardColor = colors.surface;
        final textColor = colors.onSurface;
        final mutedColor = colors.onSurfaceVariant;
        final borderColor = colors.outlineVariant;
        final backgroundColor = theme.scaffoldBackgroundColor;

        return Scaffold(
          backgroundColor: backgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 20, 15),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: textColor,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          detailText('Report Details'),
                          style: TextStyle(
                            color: textColor,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: refreshReport,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: detailGreen,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: FutureBuilder<ReportModel>(
                    future: reportFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: detailGreen,
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(25),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 45,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  detailText('Unable to load report'),
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  snapshot.error.toString(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: mutedColor,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                ElevatedButton(
                                  onPressed: refreshReport,
                                  child: Text(
                                    detailText('Try Again'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(
                          child: Text('No report found.'),
                        );
                      }

                      final report = snapshot.data!;

                      final reportClosed =
                          report.status == 'Resolved' ||
                              report.status == 'Rejected';

                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          0,
                          20,
                          25,
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF087B55),
                                    Color(0xFF16A575),
                                  ],
                                ),
                                borderRadius:
                                BorderRadius.circular(23),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    detailText('REPORT INFORMATION'),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 13),
                                  Text(
                                    detailText(report.title),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 23,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    detailText(report.category),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_rounded,
                                        color: Colors.white70,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 7),
                                      Expanded(
                                        child: Text(
                                          formatDate(report.createdAt),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding:
                                        const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.18,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          detailText(currentStatus),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 23),

                            SectionHeading(
                              title: 'Report Description',
                              icon: Icons.description_outlined,
                              textColor: textColor,
                            ),
                            const SizedBox(height: 12),

                            InfoCard(
                              cardColor: cardColor,
                              borderColor: borderColor,
                              child: Text(
                                report.description.isNotEmpty
                                    ? report.description
                                    : 'No description provided.',
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 12,
                                  height: 1.7,
                                ),
                              ),
                            ),

                            const SizedBox(height: 23),

                            SectionHeading(
                              title: 'Attached Photo',
                              icon: Icons.photo_camera_outlined,
                              textColor: textColor,
                            ),
                            const SizedBox(height: 12),

                            buildPhoto(
                              report,
                              mutedColor,
                              borderColor,
                              isDark,
                              colors,
                            ),

                            const SizedBox(height: 23),

                            SectionHeading(
                              title: 'Report Location',
                              icon: Icons.location_on_outlined,
                              textColor: textColor,
                            ),
                            const SizedBox(height: 12),

                            InfoCard(
                              cardColor: cardColor,
                              borderColor: borderColor,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    color: detailGreen,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      report.location,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 23),

                            buildWorkerAssignmentSection(
                              cardColor: cardColor,
                              textColor: textColor,
                              mutedColor: mutedColor,
                              borderColor: borderColor,
                              isDark: isDark,
                              reportClosed: reportClosed,
                              assignedWorkerName: report.assignedWorkerName,
                              assignedWorkerEmail: report.assignedWorkerEmail,
                            ),

                            if (report.taskStatus == 'Completed - Awaiting Verification') ...[
                              const SizedBox(height: 23),

                              buildWorkerCompletionReview(
                                report: report,
                                cardColor: cardColor,
                                textColor: textColor,
                                mutedColor: mutedColor,
                                borderColor: borderColor,
                                isDark: isDark,
                              ),
                            ],

                            const SizedBox(height: 23),

                            SectionHeading(
                              title: 'Update Report Status',
                              icon: Icons.autorenew_rounded,
                              textColor: textColor,
                            ),
                            const SizedBox(height: 12),

                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(17),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius:
                                BorderRadius.circular(18),
                                border: Border.all(color: borderColor),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    detailText('Current status'),
                                    style: TextStyle(
                                      color: mutedColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding:
                                    const EdgeInsets.symmetric(
                                      horizontal: 13,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? statusColor.withValues(
                                        alpha: 0.15,
                                      )
                                          : statusLight,
                                      borderRadius:
                                      BorderRadius.circular(13),
                                      border: Border.all(
                                        color: statusColor.withValues(
                                          alpha: 0.35,
                                        ),
                                      ),
                                    ),
                                    child: reportClosed
                                        ? Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              detailText(currentStatus),
                                              style: TextStyle(
                                                color: statusColor,
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.lock_outline_rounded,
                                            color: statusColor,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    )
                                        : DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: statusOptions.contains(currentStatus)
                                            ? currentStatus
                                            : 'Pending',
                                        isExpanded: true,
                                        dropdownColor: cardColor,
                                        icon: Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: statusColor,
                                        ),
                                        style: TextStyle(
                                          color: statusColor,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        items: statusOptions.map((status) {
                                          return DropdownMenuItem<String>(
                                            value: status,
                                            child: Text(detailText(status)),
                                          );
                                        }).toList(),
                                        onChanged: isSaving
                                            ? null
                                            : (value) {
                                          if (value != null) {
                                            setState(() {
                                              currentStatus = value;
                                            });
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 23),

                            SectionHeading(
                              title: 'Officer Remarks',
                              icon: Icons.edit_note_rounded,
                              textColor: textColor,
                            ),
                            const SizedBox(height: 12),

                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(color: borderColor),
                              ),
                              child: TextField(
                                controller: remarksController,
                                maxLines: 4,
                                enabled: !isSaving && !reportClosed,
                                style: TextStyle(color: textColor),
                                decoration: InputDecoration(
                                  hintText: detailText(
                                    'Write your inspection notes or remarks...',
                                  ),
                                  hintStyle: TextStyle(
                                    color: mutedColor,
                                    fontSize: 12,
                                  ),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: isSaving || reportClosed
                                    ? null
                                    : resetChanges,
                                icon: const Icon(
                                  Icons.refresh,
                                  size: 16,
                                ),
                                label: Text(
                                  detailText('Reset Status'),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                onPressed: isSaving || reportClosed
                                    ? null
                                    : saveChanges,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: detailGreen,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor:
                                  detailGreen.withValues(alpha: 0.5),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(16),
                                  ),
                                ),
                                child: isSaving
                                    ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                                    : Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.save_rounded,
                                      size: 19,
                                    ),
                                    const SizedBox(width: 9),
                                    Text(
                                      detailText('Save Changes'),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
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
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color textColor;

  const SectionHeading({
    super.key,
    required this.title,
    required this.icon,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: detailGreen, size: 20),
        const SizedBox(width: 9),
        Text(
          detailText(title),
          style: TextStyle(
            color: textColor,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class InfoCard extends StatelessWidget {
  final Widget child;
  final Color cardColor;
  final Color borderColor;

  const InfoCard({
    super.key,
    required this.child,
    required this.cardColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}
