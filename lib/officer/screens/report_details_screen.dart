
import 'package:flutter/material.dart';

import '../services/app_settings.dart';
import 'package:wardly_app/shared/models/report_model.dart';
import 'package:wardly_app/shared/services/report_service.dart';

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

  final List<String> statusOptions = [
    'Pending',
    'In Progress',
    'Resolved',
  ];

  @override
  void initState() {
    super.initState();
    reportFuture = loadReport();
  }

  Future<ReportModel> loadReport() async {
    final report =
    await reportService.getReportDetails(widget.reportId);

    if (!remarksLoaded) {
      currentStatus = statusOptions.contains(report.status)
          ? report.status
          : 'Pending';

      originalStatus = currentStatus;
      originalRemarks = report.officerRemarks;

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
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            detailText('Report updated successfully'),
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

  void resetChanges() {
    setState(() {
      currentStatus = originalStatus;
      remarksController.text = originalRemarks;
    });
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
                            // REPORT SUMMARY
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
                                borderRadius: BorderRadius.circular(18),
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
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: currentStatus,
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
                                            child: Text(
                                              detailText(status),
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (value) {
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
                                onPressed: resetChanges,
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
                                onPressed: isSaving ? null : saveChanges,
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
