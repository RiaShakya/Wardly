
import 'package:flutter/material.dart';
import '../services/app_settings.dart';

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
    'COMPLAINT INFORMATION': 'गुनासोको जानकारी',
    'Complaint Description': 'गुनासोको विवरण',
    'A complaint has been submitted by a citizen regarding this issue. The Ward Officer is requested to review the complaint, inspect the situation and take the necessary action.':
    'यस समस्याका सम्बन्धमा नागरिकबाट गुनासो प्राप्त भएको छ। वडा अधिकारीलाई गुनासो समीक्षा गर्न, अवस्थाको निरीक्षण गर्न र आवश्यक कारबाही गर्न अनुरोध गरिन्छ।',
    'Attached Photo': 'संलग्न फोटो',
    'No complaint photo connected': 'कुनै गुनासोको फोटो संलग्न छैन',
    'Photo preview will appear here': 'फोटो यहाँ देखिनेछ',
    'Complaint Location': 'गुनासोको स्थान',
    'Map location will appear here': 'नक्सामा स्थान यहाँ देखिनेछ',
    'Update Complaint Status': 'गुनासोको स्थिति अपडेट गर्नुहोस्',
    'Current status': 'हालको स्थिति',
    'Officer Remarks': 'अधिकारीको टिप्पणी',
    'Write your inspection notes or remarks...':
    'आफ्नो निरीक्षण नोट वा टिप्पणी लेख्नुहोस्...',
    'Save Changes': 'परिवर्तनहरू सुरक्षित गर्नुहोस्',
    'Reset Status': 'स्थिति रिसेट गर्नुहोस्',
    'Clear Remarks': 'टिप्पणी हटाउनुहोस्',
    'Status reset successfully': 'स्थिति सफलतापूर्वक रिसेट भयो',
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
  };

  return translations[english] ?? english;
}

class ReportDetailsScreen extends StatefulWidget {
  final String title;
  final String category;
  final String location;
  final String status;
  final String date;

  const ReportDetailsScreen({
    super.key,
    required this.title,
    required this.category,
    required this.location,
    required this.status,
    required this.date,
  });

  @override
  State<ReportDetailsScreen> createState() =>
      _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  late String currentStatus;

  final TextEditingController remarksController =
  TextEditingController();

  final List<String> statusOptions = [
    'Pending',
    'In Progress',
    'Resolved',
  ];

  @override
  void initState() {
    super.initState();
    currentStatus = statusOptions.contains(widget.status)
        ? widget.status
        : 'Pending';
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

  void saveChanges() {
    Navigator.pop(context, currentStatus);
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
                // HEADER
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
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_horiz_rounded,
                          color: detailGreen,
                        ),
                        color: cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        onSelected: (value) {
                          if (value == 'reset') {
                            setState(() {
                              currentStatus =
                              statusOptions.contains(widget.status)
                                  ? widget.status
                                  : 'Pending';
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  detailText('Status reset successfully'),
                                ),
                              ),
                            );
                          } else if (value == 'clear') {
                            remarksController.clear();

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  detailText('Remarks cleared'),
                                ),
                              ),
                            );
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'reset',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.refresh,
                                  color: detailGreen,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  detailText('Reset Status'),
                                  style: TextStyle(color: textColor),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'clear',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  detailText('Clear Remarks'),
                                  style: TextStyle(color: textColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // SCROLLABLE CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // COMPLAINT SUMMARY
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
                            borderRadius: BorderRadius.circular(23),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                detailText('COMPLAINT INFORMATION'),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 13),
                              Text(
                                detailText(widget.title),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                detailText(widget.category),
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
                                      widget.date,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.18,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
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

                        // DESCRIPTION
                        SectionHeading(
                          title: 'Complaint Description',
                          icon: Icons.description_outlined,
                          textColor: textColor,
                        ),

                        const SizedBox(height: 12),

                        InfoCard(
                          cardColor: cardColor,
                          borderColor: borderColor,
                          child: Text(
                            detailText(
                              'A complaint has been submitted by a citizen regarding this issue. The Ward Officer is requested to review the complaint, inspect the situation and take the necessary action.',
                            ),
                            style: TextStyle(
                              color: mutedColor,
                              fontSize: 12,
                              height: 1.7,
                            ),
                          ),
                        ),

                        const SizedBox(height: 23),

                        // PHOTO
                        SectionHeading(
                          title: 'Attached Photo',
                          icon: Icons.photo_camera_outlined,
                          textColor: textColor,
                        ),

                        const SizedBox(height: 12),

                        Container(
                          width: double.infinity,
                          height: 170,
                          decoration: BoxDecoration(
                            color: isDark
                                ? colors.surfaceContainerHighest
                                : const Color(0xFFE9EFEA),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.image_outlined,
                                color: detailGreen,
                                size: 43,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                detailText('No complaint photo connected'),
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                detailText('Photo preview will appear here'),
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 23),

                        // LOCATION
                        SectionHeading(
                          title: 'Complaint Location',
                          icon: Icons.location_on_outlined,
                          textColor: textColor,
                        ),

                        const SizedBox(height: 12),

                        InfoCard(
                          cardColor: cardColor,
                          borderColor: borderColor,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    color: detailGreen,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      detailText(widget.location),
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 13),
                              Container(
                                height: 135,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? colors.surfaceContainerHighest
                                      : const Color(0xFFE8EFE8),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.map_outlined,
                                      color: detailGreen,
                                      size: 35,
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      detailText(
                                        'Map location will appear here',
                                      ),
                                      style: TextStyle(
                                        color: mutedColor,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 23),

                        // STATUS UPDATE
                        SectionHeading(
                          title: 'Update Complaint Status',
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
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? statusColor.withValues(alpha: 0.15)
                                      : statusLight,
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: statusColor.withValues(alpha: 0.35),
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
                                        child: Text(detailText(status)),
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

                        // OFFICER REMARKS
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

                        const SizedBox(height: 25),

                        // SAVE BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: saveChanges,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: detailGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.save_rounded, size: 19),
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

                        const SizedBox(height: 15),
                      ],
                    ),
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

// SECTION HEADING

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

// INFORMATION CARD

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
