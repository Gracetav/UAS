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
          const UserAccountsDrawerHeader(
            accountName: Text('Afrizal Dwi Handika'),
            accountEmail: Text('Kelas: XII RPL 2'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text('A', style: TextStyle(fontSize: 40.0)),
            ),
            otherAccountsPictures: [
              Tooltip(
                message: 'Gender: Laki Laki',
                child: Icon(Icons.male, color: Colors.white),
              ),
            ],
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
