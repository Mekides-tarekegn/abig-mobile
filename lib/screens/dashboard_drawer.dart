import 'package:flutter/material.dart';

import 'dashboard_screen.dart';

class DashboardDrawer extends StatefulWidget {
  final String companyName;

  final VoidCallback onDashboardTap;
  final VoidCallback onSalesReportsTap;
  final VoidCallback onProductionReportsTap;
  final VoidCallback onChangePasswordTap;
  final VoidCallback onLogoutTap;

  const DashboardDrawer({
    super.key,
    required this.companyName,
    required this.onDashboardTap,
    required this.onSalesReportsTap,
    required this.onProductionReportsTap,
    required this.onChangePasswordTap,
    required this.onLogoutTap,
  });

  @override
  State<DashboardDrawer> createState() => _DashboardDrawerState();
}

class _DashboardDrawerState extends State<DashboardDrawer> {
  bool settingsExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      width: 250,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ABIG PARENT COMPANY HEADER
            Container(
              width: double.infinity,
              height: 150,
              color: const Color.fromARGB(255, 109, 110, 109),
              child: Image.asset(
                'assets/logos/abig_logo.png',
                width: double.infinity,
                height: 150,
                fit: BoxFit.fill,
              ),
            ),

            const SizedBox(height: 5),

            // DASHBOARD
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                minLeadingWidth: 0,
                title: const Text(
                  'Dashboard',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                selected: true,
                selectedTileColor: const Color(0xFFEAF1FB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                onTap: widget.onDashboardTap,
              ),
            ),

            const SizedBox(height: 8),

            // COMPANIES SECTION
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'COMPANIES',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),

            // COMPANY NAME
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.grey,
                    size: 20,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 3),

            // COMPANY SUBMENUS
            Padding(
              padding: const EdgeInsets.only(left: 18, right: 8),
              child: Column(
                children: [
                  ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -1),
                    contentPadding: EdgeInsets.zero,
                    minLeadingWidth: 20,
                    horizontalTitleGap: 6,
                    leading: const Icon(
                      Icons.point_of_sale_outlined,
                      size: 19,
                      color: DashboardScreen.primaryColor,
                    ),
                    title: const Text(
                      'Sales Reports',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13),
                    ),
                    onTap: widget.onSalesReportsTap,
                  ),

                  ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -1),
                    contentPadding: EdgeInsets.zero,
                    minLeadingWidth: 20,
                    horizontalTitleGap: 6,
                    leading: const Icon(
                      Icons.factory_outlined,
                      size: 19,
                      color: DashboardScreen.primaryColor,
                    ),
                    title: const Text(
                      'Production Reports',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13),
                    ),
                    onTap: widget.onProductionReportsTap,
                  ),
                ],
              ),
            ),

            const Spacer(),

            // SETTINGS DIVIDER
            const Divider(height: 1),

            // SETTINGS EXPANDABLE MENU
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                leading: const Icon(
                  Icons.settings_outlined,
                  color: DashboardScreen.primaryColor,
                ),
                title: const Text(
                  'Settings',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                trailing: AnimatedRotation(
                  turns: settingsExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.keyboard_arrow_down,
                    size: 20,
                    color: Colors.grey,
                  ),
                ),
                onTap: () {
                  setState(() {
                    settingsExpanded = !settingsExpanded;
                  });
                },
              ),
            ),

            // SETTINGS SUBMENUS
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: settingsExpanded
                  ? Padding(
                      padding: const EdgeInsets.only(left: 30, right: 12),
                      child: Column(
                        children: [
                          // CHANGE PASSWORD
                          ListTile(
                            dense: true,
                            visualDensity: const VisualDensity(vertical: -1),
                            contentPadding: EdgeInsets.zero,
                            minLeadingWidth: 20,
                            horizontalTitleGap: 6,
                            leading: const Icon(
                              Icons.lock_outline,
                              size: 18,
                              color: DashboardScreen.primaryColor,
                            ),
                            title: const Text(
                              'Change Password',
                              maxLines: 1,
                              style: TextStyle(fontSize: 13),
                            ),
                            onTap: widget.onChangePasswordTap,
                          ),

                          // LOGOUT
                          ListTile(
                            dense: true,
                            visualDensity: const VisualDensity(vertical: -1),
                            contentPadding: EdgeInsets.zero,
                            minLeadingWidth: 20,
                            horizontalTitleGap: 6,
                            leading: const Icon(
                              Icons.logout,
                              size: 18,
                              color: Colors.redAccent,
                            ),
                            title: const Text(
                              'Logout',
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            onTap: widget.onLogoutTap,
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
