import 'package:flutter/material.dart';
import '../models/side_nav_item.dart';

class SideNavBar extends StatefulWidget {
  final List<SideNavItem> navItems;
  final ValueChanged<String> onItemSelected;
  final String selectedRoute;
  final String? role;
  final String? contact;
  final VoidCallback onLogout;


  const SideNavBar({
    required this.navItems,
    required this.onItemSelected,
    required this.selectedRoute,
    required this.role,
    required this.contact,
    required this.onLogout,
    super.key,
  });

  @override
  State<SideNavBar> createState() => _SideNavBarState();
}

class _SideNavBarState extends State<SideNavBar> {
  bool _collapsed = true;

  void _toggle() => setState(() => _collapsed = !_collapsed);

  @override
  Widget build(BuildContext context) {
    return Material(
      color:  Color.fromARGB(199, 3, 21, 44), // richer middle blue
      child: SafeArea(
        child: AnimatedContainer(
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(color: Colors.grey, width: _collapsed ? 0.6 : 0.4),
            ),
          ),
          duration: const Duration(milliseconds: 200),
          width: _collapsed ? 50 : 240,
          child: Column(
            children: [
              // Header
              if (_collapsed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.space_dashboard_outlined, color: Colors.white),
                      onPressed: _toggle,
                      tooltip: 'Expand',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.only(left: 8, right: 4),
                    leading: const Icon(Icons.health_and_safety, size: 28, color: Colors.tealAccent),
                    title: const Text(
                      'MedFlow AI',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold,fontSize: 20),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.space_dashboard, color: Colors.white),
                      onPressed: _toggle,
                      tooltip: 'Collapse',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                ),


              // Navigation items
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: widget.navItems.map((item) {
                    final selected = widget.selectedRoute == item.route;

                    return _collapsed
                        ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: IconButton(
                        icon: Icon(item.icon,
                            color: selected ? Colors.tealAccent : Colors.white),
                        tooltip: item.label,
                        onPressed: () => widget.onItemSelected(item.route),
                      ),
                    )
                        : ListTile(
                      leading: Icon(item.icon,
                          color: selected ? Colors.tealAccent : Colors.white),
                      title: Text(item.label,
                          style: const TextStyle(color: Colors.white),overflow: TextOverflow.ellipsis),
                      selected: selected,
                      selectedTileColor: Colors.teal.withOpacity(0.2),
                      onTap: () => widget.onItemSelected(item.route),
                    );
                  }).toList(),
                ),
              ),
              Divider(color: Colors.grey, height: 1,thickness: _collapsed ? 0.7 : 0.8,),

// Profile block
            if(!_collapsed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: _collapsed
                    ? const CircleAvatar(
    radius: 15,
    backgroundColor: Colors.tealAccent,
    child: Icon(Icons.person_outlined, color: Colors.white, size: 25),
    )
                    : Container(
                  decoration: BoxDecoration(
                    color: const Color(0x54133E8E),
                    borderRadius: BorderRadius.circular(8),
                  ),child: ListTile(
                  subtitle: Text(
                    widget.role ?? '',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  leading: const CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.tealAccent,
                    child: Icon(Icons.person_outlined, color:  Color(0xE4040303), size: 20),
                  ),
                  title: Text(
                    widget.contact ?? '',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: widget.onLogout,
                ),
              ),),


              // Logout
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _collapsed
                    ? IconButton(
                  icon: const Icon(Icons.logout, color: Colors.redAccent),
                  onPressed: widget.onLogout,
                  tooltip: 'Logout',
                )
                    : ListTile(
                  leading: const Icon(Icons.logout, color: Colors.redAccent),
                  title: const Text('Logout',
                      style: TextStyle(color: Colors.redAccent),overflow: TextOverflow.ellipsis,),
                  onTap: widget.onLogout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
