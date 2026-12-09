import 'package:bloc_imp/app_router.dart';
import 'package:bloc_imp/storage/user_storage.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'apps_color.dart';
import 'login/model/login_response_model.dart';

/// Side navigation bar (opens from the left).
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  // Load the saved user once (for the name/email in the header)
  late final Future<LoginResponse?> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = UserStorage.instance.getUser();
  }

  /// Closes the drawer safely using Scaffold API, then runs action.
  void _onItemTap(VoidCallback action) {
    Scaffold.of(context).closeDrawer();
    action();
  }

  Future<void> _logout() async {
    await UserStorage.instance.clear();
    if (mounted) {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // ---------- Header with user info ----------
          FutureBuilder<LoginResponse?>(
            future: _userFuture,
            builder: (context, snapshot) {
              final user = snapshot.data;
              final name = (user?.fullName?.trim().isNotEmpty ?? false)
                  ? user!.fullName!
                  : '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim();
              final email = user?.email ?? '';
              final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

              return UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: AppColors.primary),
                accountName: Text(
                  name.isEmpty ? 'Guest' : name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                accountEmail: Text(email),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 28,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),

          // ---------- Menu items ----------

          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () => _onItemTap(() {
              context.push(AppRoutes.settings);
            }),
          ),

          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Manage Offline Map'),
            onTap: () => _onItemTap(() {}),
          ),

          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help'),
            onTap: () => _onItemTap(() {
              // TODO: open Help screen
            }),
          ),

          const Spacer(), // pushes Logout to the bottom

          // ---------- Logout ----------
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: _logout,
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}
