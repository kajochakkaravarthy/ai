import 'package:flutter/material.dart';
import 'app_sidebar.dart';
import 'app_header.dart';

/// AppShell container replicating React Layout.tsx and dashboard_verified.png
class AppShell extends StatefulWidget {
  final Widget child;
  final String currentPath;

  const AppShell({
    super.key,
    required this.child,
    required this.currentPath,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;

        if (isDesktop) {
          // Desktop View: Persistent 260px Left Sidebar + Top Header + Page Content
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: Row(
              children: [
                AppSidebar(currentPath: widget.currentPath),
                Expanded(
                  child: Column(
                    children: [
                      const AppHeader(),
                      Expanded(child: widget.child),
                    ],
                  ),
                ),
              ],
            ),
          );
        } else {
          // Mobile / Tablet: Drawer Sidebar with Hamburger Button
          return Scaffold(
            key: _scaffoldKey,
            backgroundColor: const Color(0xFFF8FAFC),
            drawer: Drawer(
              width: 260,
              backgroundColor: Colors.transparent,
              child: AppSidebar(
                currentPath: widget.currentPath,
                onCloseMobile: () {
                  if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),
            body: Column(
              children: [
                AppHeader(
                  onOpenSidebar: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                Expanded(child: widget.child),
              ],
            ),
          );
        }
      },
    );
  }
}
