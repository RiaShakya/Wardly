
import 'package:flutter/material.dart';

class WardlyConstants {
  static const String appName = 'WARDLY';

  static const List<String> reportCategories = [
    'Road & Transport',
    'Water Supply',
    'Electricity',
    'Waste Management',
    'Drainage & Sanitation',
    'Public Property',
    'Other',
  ];

  static const List<String> reportStatuses = [
    'Pending',
    'In Progress',
    'Resolved',
    'Rejected',
  ];

  static const List<String> userRoles = [
    'citizen',
    'ward_officer',
    'field_worker',
    'admin',
  ];

  static const Color primaryColor = Color(0xFF087A50);
}
