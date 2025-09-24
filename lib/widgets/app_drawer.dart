import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Consumer<AuthProvider>(
            builder: (context, auth, _) {
              final user = auth.user;
              return UserAccountsDrawerHeader(
                accountName: Text(user?.name ?? '-'),
                accountEmail: Text(user != null ? 'Kelas: ${user.kelas}' : '-'),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    user != null && user.name.isNotEmpty ? user.name[0].toUpperCase() : '-',
                    style: const TextStyle(fontSize: 40.0),
                  ),
                ),
                // Gender bisa diatur jika ada field gender di user
                otherAccountsPictures: const [
                  Tooltip(
                    message: 'Profile',
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                ],
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/home');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              await AuthService().logout();
              if (context.mounted) {
                Provider.of<AuthProvider>(context, listen: false).clearUser();
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),
    );
  }
}
