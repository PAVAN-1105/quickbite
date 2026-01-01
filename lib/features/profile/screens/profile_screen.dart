// lib/features/profile/screens/profile_screen.dart
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:quickbite/core/services/auth_service.dart';
import 'package:quickbite/core/services/firestore_service.dart';
import 'package:quickbite/features/profile/screens/order_history_screen.dart'; // Add this import
import 'package:quickbite/common/theme/theme_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  // Function to show the edit dialog
  Future<void> _showEditDialog(String field, String currentValue) async {
    final TextEditingController controller = TextEditingController(text: currentValue);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit $field'),
          content: TextFormField(
            controller: controller,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (controller.text.isNotEmpty || field == 'Address') {
                  // Update the data in Firestore
                  await _firestoreService.updateUserData({field.toLowerCase(): controller.text});
                  Navigator.of(context).pop();
                  // Rebuild the screen to show the new data
                  setState(() {});
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: _firestoreService.getCurrentUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Failed to load user data.'));
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;

          return ListView(
            padding: const EdgeInsets.all(8.0),
            children: [
              const SizedBox(height: 20),
              const Icon(Icons.account_circle, size: 100, color: Colors.grey),
              const SizedBox(height: 20),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email'),
                  subtitle: Text(userData['email'] ?? 'Not available'),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Name'),
                  subtitle: Text(userData['name'] ?? 'Not set'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
                    onPressed: () => _showEditDialog('Name', userData['name'] ?? ''),
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.home_outlined),
                  title: const Text('Address'),
                  subtitle: Text(userData['address'] == '' ? 'Not set' : userData['address']),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
                    onPressed: () => _showEditDialog('Address', userData['address'] ?? ''),
                  ),
                ),
              ),

              // --- THIS IS THE NEWLY ADDED SECTION ---
              Card(
                child: SwitchListTile(
                  title: const Text('Dark Mode'),
                  value: Provider.of<ThemeProvider>(context).themeMode == ThemeMode.dark,
                  onChanged: (bool value) {
                    Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
                  },
                  secondary: const Icon(Icons.dark_mode_outlined),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.history_outlined),
                  title: const Text('Order History'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
                    );
                  },
                ),
              ),
              // --- END OF NEW SECTION ---

              const SizedBox(height: 20),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Logout', style: TextStyle(color: Colors.red)),
                  onTap: () {
                    // Pop all screens until the first one before signing out
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    _authService.signOut();
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}