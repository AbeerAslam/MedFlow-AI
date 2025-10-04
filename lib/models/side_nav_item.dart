import 'package:flutter/material.dart';

class SideNavItem {
  final String label;
  final IconData? icon;
  final String route;

  const SideNavItem({
    required this.label,
    required this.icon,
    required this.route,
  });
}
