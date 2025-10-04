import 'package:flutter/material.dart';
import '../models/side_nav_item.dart';
import 'side_nav_bar.dart';
import 'gradient_background.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final bool extendBodyBehindAppBar;
  final List<SideNavItem>? navItems;
  final String? role;
  final String? contact;
  final String selectedRoute;
  final ValueChanged<String>? onNavItemSelected;
  final VoidCallback? onLogout;

  const AppScaffold({
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.extendBodyBehindAppBar = false,
    this.navItems,
    this.role,
    this.contact,
    this.selectedRoute = '',
    this.onNavItemSelected,
    this.onLogout,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool showSidebar = navItems != null && navItems!.isNotEmpty && role != null;

    return GradientBackground(
      child: SafeArea(
        child: Row(
          children: [
            if (showSidebar)
              SideNavBar(
                role: role,
                contact: contact,
                navItems: navItems!,
                selectedRoute: selectedRoute,
                onItemSelected: onNavItemSelected!,
                onLogout: onLogout ?? () {},
              ),
            Expanded(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                resizeToAvoidBottomInset: true,
                appBar: appBar,
                body: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.0),
                  child: body,
                ),
                floatingActionButton: floatingActionButton,
                extendBodyBehindAppBar: extendBodyBehindAppBar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
